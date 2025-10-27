import { Prisma, UserRole } from '@prisma/client';
import * as AuthRepository from './auth.repository';
import { hashPassword, comparePassword } from '../../core/utils/hash.util';
import { generateToken, generateRefreshToken, verifyRefreshToken } from '../../core/utils/jwt.util';
import crypto from 'crypto';

const transformPrismaError = (error: unknown): Error => {
  if (error instanceof Prisma.PrismaClientInitializationError) {
    const dbError = new Error(
      'Database connection failed. Please ensure the database server is running.',
    );
    (dbError as any).status = 503;
    return dbError;
  }
  return error instanceof Error ? error : new Error(String(error));
};

export const registerUser = async (data: {
  username: string;
  password: string;
  email: string;
  phone: string;
  role: UserRole;
}) => {
  try {
    const existingUser = await AuthRepository.findUserByUsername(data.username);
    if (existingUser) throw new Error('Username already exists');

    const passwordHash = await hashPassword(data.password);
    const user = await AuthRepository.createUser({
      username: data.username,
      passwordHash,
      email: data.email,
      phone: data.phone,
      role: data.role,
      isActive: true,
    });

    return { userId: user.id, username: user.username, role: user.role };
  } catch (error) {
    throw transformPrismaError(error);
  }
};

export const loginUser = async (username: string, password: string) => {
  try {
    const user = await AuthRepository.findUserByUsername(username);
    if (!user || !user.isActive) throw new Error('Invalid credentials or account inactive');

    const isMatch = await comparePassword(password, user.passwordHash);
    if (!isMatch) throw new Error('Invalid credentials');

    const token = generateToken({ userId: user.id, role: user.role });
    const refreshToken = generateRefreshToken({ userId: user.id, role: user.role });

    await AuthRepository.updateUser(user.id, { lastLogin: new Date(), refreshToken });

    return {
      token,
      refreshToken,
      user: { userId: user.id, username: user.username, email: user.email, role: user.role },
    };
  } catch (error) {
    throw transformPrismaError(error);
  }
};

export const logoutUser = async (userId: string) => {
  try {
    await AuthRepository.updateUser(userId, { refreshToken: null });
  } catch (error) {
    throw transformPrismaError(error);
  }
};

export const refreshToken = async (token: string) => {
  try {
    const decoded = verifyRefreshToken(token);
    // We still need to check the refresh token from the user data
    const user = await AuthRepository.findUserById(decoded.userId);

    if (!user || user.refreshToken !== token) {
      throw new Error('Invalid refresh token');
    }

    const newAccessToken = generateToken({ userId: user.id, role: user.role });

    return { token: newAccessToken };
  } catch (error) {
    throw transformPrismaError(error);
  }
};

export const getCurrentUser = async (userId: string) => {
  try {
    const user = await AuthRepository.findUserById(userId);
    if (!user) throw new Error('User not found');
    const { passwordHash, refreshToken, resetPasswordToken, resetPasswordExpires, ...userWithoutSensitiveData } = user;
    return userWithoutSensitiveData;
  } catch (error) {
    throw transformPrismaError(error);
  }
};

export const changePassword = async (userId: string, oldPass: string, newPass: string) => {
  try {
    const user = await AuthRepository.findUserById(userId);
    if (!user) throw new Error('User not found');

    const isMatch = await comparePassword(oldPass, user.passwordHash);
    if (!isMatch) throw new Error('Incorrect old password');

    const passwordHash = await hashPassword(newPass);
    await AuthRepository.updateUser(userId, { passwordHash });
  } catch (error) {
    throw transformPrismaError(error);
  }
};

export const updateProfile = async (userId: string, data: { email?: string; phone?: string }) => {
  try {
    const user = await AuthRepository.updateUser(userId, data);
    const { passwordHash, refreshToken, resetPasswordToken, resetPasswordExpires, ...userWithoutSensitiveData } = user;
    return userWithoutSensitiveData;
  } catch (error) {
    throw transformPrismaError(error);
  }
};

export const forgotPassword = async (email: string) => {
  try {
    const user = await AuthRepository.findUserByEmail(email);
    if (!user) throw new Error('User with that email does not exist');

    const resetToken = crypto.randomBytes(32).toString('hex');
    const passwordResetToken = crypto.createHash('sha256').update(resetToken).digest('hex');
    const passwordResetExpires = new Date(Date.now() + 10 * 60 * 1000); // 10 minutes

    await AuthRepository.updateUser(user.id, {
      resetPasswordToken: passwordResetToken,
      resetPasswordExpires: passwordResetExpires,
    });

    // In a real app, you would send an email with the resetToken
    console.log(`Password reset token for ${email}: ${resetToken}`);
    return { message: 'Password reset token sent to email' };

  } catch (error) {
    throw transformPrismaError(error);
  }
};

export const resetPassword = async (token: string, newPass: string) => {
  try {
    const resetPasswordToken = crypto.createHash('sha256').update(token).digest('hex');

    const user = await AuthRepository.findUserByValidResetToken(resetPasswordToken);

    if (!user) throw new Error('Password reset token is invalid or has expired');

    const passwordHash = await hashPassword(newPass);

    await AuthRepository.updateUser(user.id, {
      passwordHash,
      resetPasswordToken: null,
      resetPasswordExpires: null,
      refreshToken: null, // For security, log out from all devices
    });
  } catch (error) {
    throw transformPrismaError(error);
  }
};