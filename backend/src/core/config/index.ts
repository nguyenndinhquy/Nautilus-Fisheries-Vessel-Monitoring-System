import dotenv from 'dotenv';
import { z } from 'zod';

dotenv.config();

const envSchema = z.object({
    JWT_SECRET: z.string().min(32, 'JWT_SECRET phải có ít nhất 32 ký tự'),
    JWT_REFRESH_SECRET: z.string().min(32, 'JWT_REFRESH_SECRET phải có ít nhất 32 ký tự'),
    DATABASE_URL: z.string().url(),
    NODE_ENV: z.enum(['development', 'production']).default('development'),
    PORT: z.string().transform(Number).optional(), 
});

export const config = envSchema.parse(process.env);

export const DATABASE_URL = config.DATABASE_URL;
export const JWT_SECRET = config.JWT_SECRET;
export const JWT_REFRESH_SECRET = config.JWT_REFRESH_SECRET;
export const PORT = config.PORT || 4000;