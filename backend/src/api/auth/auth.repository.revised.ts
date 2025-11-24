import prisma from '../../core/config/db.config';
import { Prisma, PrismaClient, UserRole } from '@prisma/client';

type Tx = Prisma.TransactionClient | PrismaClient;

const client = (tx?: Tx) => tx ?? prisma;

export interface CreateUserInput {
  username: string;
  passwordHash: string;
  email: string | null;
  phone: string | null;
  role: UserRole;
  isActive: boolean;
}

export function createAuthRepository(tx?: Tx) {
  const db = client(tx);

  return {
    // Create
    createUser(input: CreateUserInput) {
      return db.user.create({ data: input });
    },

    // Read
    findUserById(id: string) {
      return db.user.findUnique({ where: { id } });
    },

    findUserByUsername(username: string) {
      return db.user.findUnique({ where: { username } });
    },

    findUserByEmail(email: string) {
      return db.user.findFirst({ where: { email } });
    },

    findUserByPhone(phone: string) {
      return db.user.findFirst({ where: { phone } });
    },

    findUserByUsernameOrEmail(username?: string, email?: string) {
      if (!username && !email) return Promise.resolve(null);
      const orConditions: Prisma.UserWhereInput[] = [];
      if (username) orConditions.push({ username });
      if (email) orConditions.push({ email });
      return db.user.findFirst({
        where: { OR: orConditions },
      });
    },

    existsUserByUsernameEmailOrPhone(
      username: string,
      email?: string | null,
      phone?: string | null,
    ) {
      const orConditions: Prisma.UserWhereInput[] = [{ username }];
      if (email) orConditions.push({ email });
      if (phone) orConditions.push({ phone });
      return db.user
        .count({
          where: { OR: orConditions },
        })
        .then((c) => c > 0);
    },

    findUserByRefreshToken(token: string) {
      return db.user.findFirst({ where: { refreshToken: token } });
    },

    // Update
    updateRefreshToken(userId: string, token: string | null) {
      return db.user.update({
        where: { id: userId },
        data: { refreshToken: token },
      });
    },

    updateLastLogin(userId: string, date = new Date()) {
      return db.user.update({
        where: { id: userId },
        data: { lastLogin: date },
      });
    },

    setResetPasswordToken(userId: string, token: string, expires: Date) {
      return db.user.update({
        where: { id: userId },
        data: { resetPasswordToken: token, resetPasswordExpires: expires },
      });
    },

    findUserByResetToken(token: string) {
      return db.user.findFirst({
        where: {
          resetPasswordToken: token,
          resetPasswordExpires: { gt: new Date() },
        },
      });
    },

    updatePassword(userId: string, passwordHash: string) {
      return db.user.update({
        where: { id: userId },
        data: {
          passwordHash,
          resetPasswordToken: null,
          resetPasswordExpires: null,
        },
      });
    },

    updateUser(userId: string, data: Partial<{ email: string; phone: string; username: string }>) {
      return db.user.update({
        where: { id: userId },
        data,
      });
    },

    // Management
    findAllUsers(filter?: { keyword?: string; role?: UserRole; limit?: number; offset?: number }) {
      const where: Prisma.UserWhereInput = {};
      if (filter?.keyword) {
        where.OR = [
          { username: { contains: filter.keyword, mode: 'insensitive' } },
          { email: { contains: filter.keyword, mode: 'insensitive' } },
          { phone: { contains: filter.keyword, mode: 'insensitive' } },
        ];
      }
      if (filter?.role) {
        where.role = filter.role;
      }

      return db.user.findMany({
        where,
        take: filter?.limit || 20,
        skip: filter?.offset || 0,
        orderBy: { createdAt: 'desc' },
        select: {
          id: true,
          username: true,
          email: true,
          phone: true,
          role: true,
          isActive: true,
          createdAt: true,
          lastLogin: true,
        },
      });
    },
  };
}
