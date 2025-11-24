import { Request, Response, NextFunction } from 'express';
import { z, ZodObject } from 'zod';

export const validate = (schema: ZodObject<any>) => {
	return (req: Request, _res: Response, next: NextFunction) => {
		// Sử dụng safeParse để không ném lỗi, thay vào đó trả về một đối tượng kết quả.
		const result = schema.safeParse({
			body: req.body,
			query: req.query,
			params: req.params,
		});

		// Nếu validation thất bại, chuyển lỗi Zod cho middleware xử lý lỗi toàn cục.
		if (!result.success) {
			return next(result.error);
		}

		if (result.data) {
			req.body = result.data.body;
			req.query = result.data.query as any;
			req.params = result.data.params as any;
		}
		next();
	};
};

export const passthroughObject = z.object({}).passthrough();

export const requestSchema = <T extends z.ZodTypeAny>(body: T) =>
  z.object({
    body,
    query: passthroughObject,
    params: passthroughObject,
  });
