import crypto from 'crypto';
import { Prisma, UserRole } from '@prisma/client';
import prisma from '../../core/config/db.config';
import AppError from '../../core/errors/AppError';
import { hashPassword, comparePassword } from '../../core/utils/hash.util';
import { generateTokenPair, verifyRefreshToken as verifyRefresh } from '../../core/utils/jwt.util';
import { createAuthRepository } from './auth.repository.revised';
import { sendPasswordResetEmail } from '../../core/services/notification.service';
import {
  RegisterBody,
  LoginBody,
  RefreshTokenBody,
  ForgotPasswordBody,
  ResetPasswordBody,
  ChangePasswordBody,
} from './auth.validation';

type TokenPair = { accessToken: string; refreshToken: string };

/*Helpers*/
function safeUser(user: any) {
  if (!user) return null;
  const { passwordHash, resetPasswordToken, resetPasswordExpires, refreshToken, ...rest } = user;
  return rest;
}

/*Register*/
export const register = async (payload: RegisterBody) => {
  const { username, password, email, phone, role, isActive } = payload;

  // Pre-check unique
  const repo = createAuthRepository();
  const exists = await repo.existsUserByUsernameEmailOrPhone(
    username,
    email ?? null,
    phone ?? null,
  );
  if (exists) {
    throw new AppError('Tên đăng nhập / email / số điện thoại đã tồn tại', 409);
  }

  const passwordHash = await hashPassword(password);

  let user, tokens: TokenPair;
  try {
    const result = await prisma.$transaction(async (tx) => {
      const r = createAuthRepository(tx);

      const created = await r.createUser({
        username,
        passwordHash,
        email: email ?? null,
        phone: phone ?? null,
        role: role ?? UserRole.fisherman,
        isActive: isActive ?? true,
      });

      const tokenPair = generateTokenPair({ userId: created.id, role: created.role });
      await r.updateRefreshToken(created.id, tokenPair.refreshToken);

      return { user: created, tokens: tokenPair };
    });
    user = result.user;
    tokens = result.tokens;
  } catch (err: any) {
    if (err instanceof Prisma.PrismaClientKnownRequestError && err.code === 'P2002') {
      // Unique constraint failed (race condition with pre-check)
      throw new AppError('Tên đăng nhập / email / số điện thoại đã tồn tại', 409);
    }
    throw err;
  }

  console.info(`[AUTH] Đăng ký thành công: userId=${user.id} username=${user.username}`);

  return {
    user: safeUser(user),
    accessToken: tokens.accessToken,
    refreshToken: tokens.refreshToken,
  };
};

/*Login*/
export const login = async (payload: LoginBody) => {
  const { username, email, password } = payload;

  const repo = createAuthRepository();
  const user = await repo.findUserByUsernameOrEmail(username, email);
  if (!user) throw new AppError('Tên đăng nhập hoặc email không tồn tại', 401);

  const match = await comparePassword(password, user.passwordHash as string);
  if (!match) throw new AppError('Mật khẩu không đúng', 401);

  const { tokens } = await prisma.$transaction(async (tx) => {
    const r = createAuthRepository(tx);
    const tokenPair = generateTokenPair({ userId: user.id, role: user.role });
    await r.updateRefreshToken(user.id, tokenPair.refreshToken);
    await r.updateLastLogin(user.id, new Date());
    return { tokens: tokenPair };
  });

  console.info(`[AUTH] Đăng nhập thành công: userId=${user.id} username=${user.username}`);

  return {
    user: safeUser(user),
    accessToken: tokens.accessToken,
    refreshToken: tokens.refreshToken,
  };
};

/*Refresh token*/
export const refreshToken = async (body: RefreshTokenBody) => {
  const { refreshToken: token } = body;
  try {
    const payload = verifyRefresh(token);
    const userId = payload.userId as string;

    const repo = createAuthRepository();
    const user = await repo.findUserById(userId);
    if (!user || user.refreshToken !== token) throw new AppError('Refresh token không hợp lệ', 401);

    const { accessToken, refreshToken: newRefresh } = generateTokenPair({
      userId,
      role: user.role,
    });

    await prisma.$transaction(async (tx) => {
      const r = createAuthRepository(tx);
      await r.updateRefreshToken(userId, newRefresh);
    });

    return { accessToken, refreshToken: newRefresh };
  } catch (err) {
    if (err instanceof AppError) throw err;
    throw new AppError('Refresh token không hợp lệ hoặc đã hết hạn', 401);
  }
};

/*Forgot password*/
export const forgotPassword = async (payload: ForgotPasswordBody) => {
  const { email, username } = payload;
  const repo = createAuthRepository();
  const user = await repo.findUserByUsernameOrEmail(username, email);
  if (!user) {
    // Tránh lộ thông tin người dùng tồn tại hay không
    console.warn(`[AUTH] Yêu cầu reset pass cho user không tồn tại: ${username}/${email}`);
    return;
  }
  const resetToken = crypto.randomBytes(32).toString('hex');
  const expiresAt = new Date(Date.now() + 1000 * 60 * 60); // 1 giờ
  await repo.setResetPasswordToken(user.id, resetToken, expiresAt);
  // Tại đây có thể gửi email nếu đã cấu hình NotificationService; hiện tại chỉ log.
  console.info(`[AUTH] Tạo reset token cho userId=${user.id}`);
  // BƯỚC CẦN THÊM:
  if (user.email) {
    try {
      await sendPasswordResetEmail(user.email, user.username, resetToken);
      console.info(`[AUTH] Đã gửi email reset token cho userId=${user.id}`);
    } catch (emailError) {
      // Ghi log lỗi gửi email nhưng không làm hỏng request
      console.error(`[AUTH] Lỗi gửi email reset cho userId=${user.id}:`, emailError);
    }
  } else {
    console.warn(`[AUTH] User ${user.id} yêu cầu reset pass nhưng không có email.`);
  }
  return;
};

/*Reset password*/
export const resetPassword = async (payload: ResetPasswordBody) => {
  const { token, newPassword } = payload;

  const repo = createAuthRepository();
  const user = await repo.findUserByResetToken(token);
  if (!user) throw new AppError('Mã đặt lại mật khẩu không hợp lệ hoặc đã hết hạn', 400);

  const passwordHash = await hashPassword(newPassword);
  // Đổi mật khẩu và hủy mọi phiên refresh token hiện tại (bắt đăng nhập lại)
  await prisma.$transaction(async (tx) => {
    const r = createAuthRepository(tx);
    await r.updatePassword(user.id, passwordHash);
    await r.updateRefreshToken(user.id, null);
  });

  return;
};

/*Change password (user must be authenticated)*/
export const changePassword = async (userId: string, payload: ChangePasswordBody) => {
  const { currentPassword, newPassword } = payload;

  const repo = createAuthRepository();
  const user = await repo.findUserById(userId);
  if (!user) throw new AppError('Người dùng không tồn tại', 404);

  const match = await comparePassword(currentPassword, user.passwordHash as string);
  if (!match) throw new AppError('Mật khẩu hiện tại không đúng', 401);

  const passwordHash = await hashPassword(newPassword);
  // Cập nhật mật khẩu và hủy refresh token để buộc đăng nhập lại
  await prisma.$transaction(async (tx) => {
    const r = createAuthRepository(tx);
    await r.updatePassword(userId, passwordHash);
    await r.updateRefreshToken(userId, null);
  });

  return;
};

/*Logout*/
export const logout = async (userId: string) => {
  const repo = createAuthRepository();
  await repo.updateRefreshToken(userId, null);
  return;
};

/*Get profile*/
export const getProfile = async (userId: string) => {
  const repo = createAuthRepository();
  const user = await repo.findUserById(userId);
  return safeUser(user);
};
