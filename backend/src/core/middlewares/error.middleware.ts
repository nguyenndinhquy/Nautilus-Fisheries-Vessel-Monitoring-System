import { Request, Response, NextFunction } from 'express';
import AppError from '../errors/AppError';
import CrewConflictError from '../errors/CrewConflictError';
import { ZodError } from 'zod';
import { logError } from '../utils/logger.util';

const isZodError = (e: unknown): e is ZodError => {
	return e instanceof ZodError;
};

const isAppError = (e: unknown): e is AppError => {
	return e instanceof AppError;
};

const isCrewConflictError = (e: unknown): e is CrewConflictError => {
	return e instanceof CrewConflictError;
};

// Middleware xử lý lỗi chung
export const errorMiddleware = (err: unknown, req: Request, res: Response, next: NextFunction) => {
	// Bảo vệ khi err không phải Error
	const errMessage = err instanceof Error ? err.message : String(err);
	logError(errMessage, err as any);

	if (isZodError(err)) {
		const statusCode = 400;
		const message = 'Dữ liệu không hợp lệ';

		// Details Error Zod
		const errors = err.issues.map((error) => ({
			field: error.path.join('.'),
			message: error.message,
		}));

		// return Response and Close
		return res.status(statusCode).json({
			status: 'fail',
			message,
			errors,
		});
	}

	// Handle CrewConflictError with structured conflict data
	if (isCrewConflictError(err)) {
		return res.status(err.statusCode).json({
			status: 'error',
			code: err.statusCode,
			message: err.message,
			conflicts: err.conflicts,
		});
	}

	if (isAppError(err)) {
		// return res and close
		return res.status(err.statusCode).json({
			status: err.status,
			message: err.message,
		});
	}

	// Xử lý các lỗi còn lại (lỗi 500 - Internal Server Error)
	if (process.env.NODE_ENV !== 'production') {
		const statusCode = (err as any)?.statusCode || 500;
		const status = (err as any)?.status || 'error';
		const message = err instanceof Error ? err.message : String(err);
		const stack = err instanceof Error ? err.stack : undefined;

		return res.status(statusCode).json({
			status,
			message,
			stack,
		});
	}

	// Trong môi trường production
	return res.status(500).json({
		status: 'error',
		message: 'Đã có lỗi xảy ra phía máy chủ!',
	});
};
