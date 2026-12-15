import { z } from 'zod';
import { UserRole } from '@prisma/client';

const passthroughObject = z.object({}).passthrough();

const toLowerCase = (value: string): string => value.toLowerCase();

const usernameSchema = z
  .string()
  .trim()
  .min(4, 'Tên đăng nhập phải có ít nhất 4 ký tự')
  .max(32, 'Tên đăng nhập không được vượt quá 32 ký tự');

const basePasswordSchema = z
  .string()
  .min(8, 'Mật khẩu phải có ít nhất 8 ký tự')
  .max(128, 'Mật khẩu không được vượt quá 128 ký tự');

const strongPasswordSchema = basePasswordSchema.regex(
  /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[\W_]).+$/,
  'Mật khẩu phải bao gồm chữ hoa, chữ thường, một chữ số và một ký tự đặc biệt',
);

const emailSchema = z
  .string()
  .trim()
  .email('Email không hợp lệ')
  .max(100, 'Email không được vượt quá 100 ký tự')
  .transform(toLowerCase);

const optionalEmailSchema = emailSchema.optional();

const phoneSchema = z
  .string()
  .trim()
  .regex(/^0\d{9}$/, 'Số điện thoại phải gồm đúng 10 chữ số và bắt đầu bằng 0 (theo định dạng VN)')
  .optional();

const requestSchema = <T extends z.ZodTypeAny>(body: T) =>
  z.object({
    body,
    query: passthroughObject,
    params: passthroughObject,
  });

const registerBodySchema = z
  .object({
    username: usernameSchema,
    password: strongPasswordSchema,
    confirmPassword: z.string().min(1, 'Vui lòng xác nhận mật khẩu'),
    email: optionalEmailSchema,
    phone: phoneSchema,
    role: z.nativeEnum(UserRole).optional(),
    isActive: z.boolean().optional(),
  })
  .superRefine((data, ctx) => {
    if (data.password !== data.confirmPassword) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        message: 'Mật khẩu không khớp',
        path: ['confirmPassword'],
      });
    }
  })
  .transform(({ confirmPassword, ...rest }) => rest);

const loginBodySchema = z
  .object({
    username: usernameSchema.optional(),
    email: emailSchema.optional(),
    password: basePasswordSchema,
    rememberMe: z.boolean().optional().default(false),
  })
  .refine((data) => Boolean(data.username || data.email), {
    message: 'Vui lòng cung cấp tên đăng nhập hoặc email để đăng nhập',
    path: ['username'],
  });

const refreshTokenBodySchema = z.object({
  refreshToken: z.string().min(10, 'Refresh token không hợp lệ'),
});

const forgotPasswordBodySchema = z
  .object({
    email: optionalEmailSchema,
    username: usernameSchema.optional(),
  })
  .refine((data) => Boolean(data.email || data.username), {
    message: 'Vui lòng cung cấp email hoặc tên đăng nhập',
    path: ['email'],
  });

const resetPasswordBodySchema = z
  .object({
    token: z.string().min(10, 'Mã đặt lại mật khẩu không hợp lệ'),
    newPassword: strongPasswordSchema,
    confirmPassword: z.string().min(1, 'Vui lòng xác nhận mật khẩu'),
  })
  .superRefine((data, ctx) => {
    if (data.newPassword !== data.confirmPassword) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        message: 'Mật khẩu không khớp',
        path: ['confirmPassword'],
      });
    }
  })
  .transform(({ confirmPassword, ...rest }) => rest);

const changePasswordBodySchema = z
  .object({
    currentPassword: basePasswordSchema,
    newPassword: strongPasswordSchema,
    confirmPassword: z.string().min(1, 'Vui lòng xác nhận mật khẩu mới'),
  })
  .superRefine((data, ctx) => {
    if (data.newPassword === data.currentPassword) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        message: 'Mật khẩu mới phải khác mật khẩu hiện tại',
        path: ['newPassword'],
      });
    }

    if (data.newPassword !== data.confirmPassword) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        message: 'Mật khẩu không khớp',
        path: ['confirmPassword'],
      });
    }
  })
  .transform(({ confirmPassword, ...rest }) => rest);

export const registerSchema = requestSchema(registerBodySchema);
export const loginSchema = requestSchema(loginBodySchema);
export const refreshTokenSchema = requestSchema(refreshTokenBodySchema);
export const forgotPasswordSchema = requestSchema(forgotPasswordBodySchema);
export const resetPasswordSchema = requestSchema(resetPasswordBodySchema);
export const changePasswordSchema = requestSchema(changePasswordBodySchema);

export type RegisterBody = z.infer<typeof registerBodySchema>;
export type LoginBody = z.infer<typeof loginBodySchema>;
export type RefreshTokenBody = z.infer<typeof refreshTokenBodySchema>;
export type ForgotPasswordBody = z.infer<typeof forgotPasswordBodySchema>;
export type ResetPasswordBody = z.infer<typeof resetPasswordBodySchema>;
export type ChangePasswordBody = z.infer<typeof changePasswordBodySchema>;
