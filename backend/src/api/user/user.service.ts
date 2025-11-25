import { createAuthRepository } from '../auth/auth.repository.revised';
import { UpdateUserBody, CreateUserBody, GetUserQuery } from './user.validation';
import { hashPassword } from '../../core/utils/hash.util';
import { UserRole } from '@prisma/client';
import AppError from '../../core/errors/AppError';

export const getProfile = async (userId: string) => {
  const repo = createAuthRepository();
  const user = await repo.findUserById(userId);
  if (!user) throw new Error('User not found');
  // Return safe user (exclude sensitive fields)
  const { passwordHash, resetPasswordToken, resetPasswordExpires, refreshToken, ...safeUser } =
    user;
  return safeUser;
};

export const updateProfile = async (userId: string, payload: UpdateUserBody) => {
  const repo = createAuthRepository();
  const user = await repo.findUserById(userId);
  if (!user) throw new Error('User not found');

  // Update user fields
  const updatedUser = await repo.updateUser(userId, payload);
  // Return safe user
  const { passwordHash, resetPasswordToken, resetPasswordExpires, refreshToken, ...safeUser } =
    updatedUser;
  return safeUser;
};

export const getAllUsers = async (query: GetUserQuery) => {
  const repo = createAuthRepository();
  const users = await repo.findAllUsers(query);
  return users; // Repository already selects safe fields
};

export const createUser = async (payload: CreateUserBody) => {
  const { username, password, email, phone, role, isActive } = payload;
  const repo = createAuthRepository();

  // Check unique
  const exists = await repo.existsUserByUsernameEmailOrPhone(
    username,
    email ?? null,
    phone ?? null,
  );
  if (exists) {
    throw new AppError('Tên đăng nhập / email / số điện thoại đã tồn tại', 409);
  }

  const passwordHash = await hashPassword(password);
  const newUser = await repo.createUser({
    username,
    passwordHash,
    email: email ?? null,
    phone: phone ?? null,
    role: role ?? UserRole.fisherman,
    isActive: isActive ?? true,
  });

  const {
    passwordHash: _,
    resetPasswordToken,
    resetPasswordExpires,
    refreshToken,
    ...safeUser
  } = newUser;
  return safeUser;
};
