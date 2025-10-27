import { Prisma, User, UserRole } from '@prisma/client';
import prisma from '../../core/config/db.config';

// Find a user by their username
export const findUserByUsername = async (username: string): Promise<User | null> => {
  return prisma.user.findUnique({ where: { username } });
};

// Find a user by their ID
export const findUserById = async (userId: string): Promise<User | null> => {
  return prisma.user.findUnique({ where: { id: userId } });
};

// Find a user by their email
export const findUserByEmail = async (email: string): Promise<User | null> => {
  return prisma.user.findFirst({ where: { email } });
};

// Find a user by a valid password reset token
export const findUserByValidResetToken = async (resetPasswordToken: string): Promise<User | null> => {
  return prisma.user.findFirst({
    where: {
      resetPasswordToken,
      resetPasswordExpires: { gt: new Date() },
    },
  });
};

// Create a new user
export const createUser = async (data: Prisma.UserCreateInput): Promise<User> => {
  return prisma.user.create({ data });
};

// Update a user's data
export const updateUser = async (userId: string, data: Prisma.UserUpdateInput): Promise<User> => {
  return prisma.user.update({
    where: { id: userId },
    data,
  });
};
