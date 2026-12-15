import dotenv from 'dotenv';
import { z } from 'zod';

dotenv.config();

const envSchema = z.object({
  JWT_SECRET: z.string().min(32, 'JWT_SECRET phải có ít nhất 32 ký tự'),
  JWT_REFRESH_SECRET: z.string().min(32, 'JWT_REFRESH_SECRET phải có ít nhất 32 ký tự'),
  DATABASE_URL: z.string().url(),
  SHADOW_DATABASE_URL: z.string().url().optional(),
  NODE_ENV: z.enum(['development', 'production']).default('development'),
  PORT: z.coerce.number().int().min(1).max(65535).default(4000),
  // Cho phép cấu hình thêm
  SALT_ROUNDS: z.coerce.number().int().min(10).max(14).default(10),
  JWT_EXPIRES_IN: z.string().default('1h'),
  JWT_REFRESH_EXPIRES_IN: z.string().default('7d'),
});

export const config = envSchema.parse(process.env);

export const {
  DATABASE_URL,
  JWT_SECRET,
  JWT_REFRESH_SECRET,
  NODE_ENV,
  PORT,
  SALT_ROUNDS,
  JWT_EXPIRES_IN,
  JWT_REFRESH_EXPIRES_IN,
} = config;