import { z } from 'zod';
import { UserRole } from '@prisma/client';

const passthroughObject = z.object({}).passthrough();

const toLowerCase = (value: string): string => value.toLowerCase();

const usernameSchema = z
	.string({ required_error: 'Username is required' })
	.trim()
	.min(4, 'Username must be at least 4 characters long')
	.max(32, 'Username must not exceed 32 characters')
	.regex(/^[a-zA-Z0-9._-]+$/, 'Username may only contain letters, numbers, dot, underscore, and hyphen');

const basePasswordSchema = z
	.string({ required_error: 'Password is required' })
	.min(8, 'Password must be at least 8 characters long')
	.max(128, 'Password must not exceed 128 characters');

const strongPasswordSchema = basePasswordSchema.regex(
	/^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[\W_]).+$/,
	'Password must include upper and lower case letters, a number, and a special character'
);

const emailSchema = z
	.string({ required_error: 'Email is required' })
	.trim()
	.email('Email is not valid')
	.max(100, 'Email must not exceed 100 characters')
	.transform(toLowerCase);

const optionalEmailSchema = emailSchema.optional();

const phoneSchema = z
	.string()
	.trim()
	.regex(/^[+]?\d{9,15}$/u, 'Phone number must contain 9 to 15 digits and may start with +')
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
		confirmPassword: z.string({ required_error: 'Please confirm your password' }),
		email: optionalEmailSchema,
		phone: phoneSchema,
		role: z.nativeEnum(UserRole, { errorMap: () => ({ message: 'Role is not valid' }) }).optional(),
		isActive: z.boolean().optional(),
	})
	.superRefine((data, ctx) => {
		if (data.password !== data.confirmPassword) {
			ctx.addIssue({
				code: z.ZodIssueCode.custom,
				message: 'Passwords do not match',
				path: ['confirmPassword'],
			});
		}
	})
	.transform(({ confirmPassword, ...rest }) => rest);

const loginBodySchema = z.discriminatedUnion('username', [
    z.object({
        username: usernameSchema,
        email: z.undefined().optional(),
        password: basePasswordSchema,
        rememberMe: z.boolean().optional().default(false),
    }),
    z.object({
        username: z.undefined().optional(), 
        email: emailSchema,
        password: basePasswordSchema,
        rememberMe: z.boolean().optional().default(false),
    })
]);

const refreshTokenBodySchema = z.object({
	refreshToken: z.string({ required_error: 'Refresh token is required' }).min(10, 'Refresh token is not valid'),
});

const forgotPasswordBodySchema = z
	.object({
		email: optionalEmailSchema,
		username: usernameSchema.optional(),
	})
	.refine((data) => Boolean(data.email || data.username), {
		message: 'Provide either email or username',
		path: ['email'],
	});

const resetPasswordBodySchema = z
	.object({
		token: z.string({ required_error: 'Reset token is required' }).min(10, 'Reset token is not valid'),
		newPassword: strongPasswordSchema,
		confirmPassword: z.string({ required_error: 'Please confirm your password' }),
	})
	.superRefine((data, ctx) => {
		if (data.newPassword !== data.confirmPassword) {
			ctx.addIssue({
				code: z.ZodIssueCode.custom,
				message: 'Passwords do not match',
				path: ['confirmPassword'],
			});
		}
	})
	.transform(({ confirmPassword, ...rest }) => rest);

const changePasswordBodySchema = z
	.object({
		currentPassword: basePasswordSchema,
		newPassword: strongPasswordSchema,
		confirmPassword: z.string({ required_error: 'Please confirm your password' }),
	})
	.superRefine((data, ctx) => {
		if (data.newPassword === data.currentPassword) {
			ctx.addIssue({
				code: z.ZodIssueCode.custom,
				message: 'New password must be different from current password',
				path: ['newPassword'],
			});
		}

		if (data.newPassword !== data.confirmPassword) {
			ctx.addIssue({
				code: z.ZodIssueCode.custom,
				message: 'Passwords do not match',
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
