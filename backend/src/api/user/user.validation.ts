import { z } from 'zod';
import { requestSchema, passthroughObject } from '../../core/middlewares/validation.middleware';

const emailSchema = z
  .string()
  .trim()
  .email('Email không hợp lệ')
  .max(100, 'Email không được vượt quá 100 ký tự')
  .transform((value) => value.toLowerCase());

const optionalEmailSchema = emailSchema.optional();

const phoneSchema = z
  .string()
  .trim()
  .regex(/^0\d{9}$/, 'Số điện thoại phải gồm đúng 10 chữ số và bắt đầu bằng 0 (theo định dạng VN)')
  .optional();

const usernameSchema = z
  .string()
  .trim()
  .min(4, 'Tên đăng nhập phải có ít nhất 4 ký tự')
  .max(32, 'Tên đăng nhập không được vượt quá 32 ký tự')
  .optional();

const updateUserBodySchema = z.object({
  username: usernameSchema,
  email: optionalEmailSchema,
  phone: phoneSchema,
});

export const updateUserSchema = requestSchema(updateUserBodySchema);

export type UpdateUserBody = z.infer<typeof updateUserBodySchema>;

const createUserBodySchema = z.object({
  username: z
    .string()
    .trim()
    .min(4, 'Tên đăng nhập phải có ít nhất 4 ký tự')
    .max(32, 'Tên đăng nhập không được vượt quá 32 ký tự'),
  password: z.string().min(6, 'Mật khẩu phải có ít nhất 6 ký tự'),
  email: optionalEmailSchema,
  phone: phoneSchema,
  role: z.enum(['admin', 'government', 'fleet_owner', 'fisherman', 'captain']).optional(),
  isActive: z.boolean().optional(),
});

const getUserQuerySchema = z.object({
  keyword: z.string().optional(),
  role: z.enum(['admin', 'government', 'fleet_owner', 'fisherman', 'captain']).optional(),
  limit: z.coerce.number().min(1).max(100).optional().default(20),
  offset: z.coerce.number().min(0).optional().default(0),
});

export const createUserSchema = requestSchema(createUserBodySchema);
export const getUsersSchema = z.object({
  query: getUserQuerySchema,
  params: passthroughObject,
  body: passthroughObject,
});

export type CreateUserBody = z.infer<typeof createUserBodySchema>;
export type GetUserQuery = z.infer<typeof getUserQuerySchema>;
