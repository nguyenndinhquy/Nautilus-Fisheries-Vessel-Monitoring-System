import { Request, Response, NextFunction } from 'express';
import { verifyToken, JwtPayload } from '../utils/jwt.util';
import AppError from '../errors/AppError';
import { logError } from '../utils/logger.util';

// Extend Express Request to add User information
export interface AuthRequest extends Request {
	// Tái sử dụng JwtPayload để đảm bảo tính nhất quán
	user?: JwtPayload;
}

// Middleware Auth JWT
export const authenticate = (req: AuthRequest, _res: Response, next: NextFunction) => {
	try {
		// 1. Lấy token từ header Authorization
		const authHeader = req.headers.authorization;
		if (!authHeader || !authHeader.startsWith('Bearer ')) {
			throw new AppError('Không có token xác thực hoặc định dạng không hợp lệ.', 401);
		}

		const token = authHeader.split(' ')[1];

		// 2. Xác thực token
		// verifyToken sẽ ném lỗi nếu token không hợp lệ, được bắt bởi khối catch.
		// Nếu thành công, nó sẽ trả về payload đã được xác thực.
		const decoded = verifyToken(token);

		// 3. Gắn payload đã giải mã vào req.user
		req.user = decoded;
		next();
	} catch (error) {
		// Log lỗi xác thực và chuyển cho middleware xử lý lỗi chung
		logError('Authentication failed', error);
		next(error);
	}
};

// Middleware check role (Use after Authenticate)
export const authorize = (...allowedRoles: string[]) => {
	return (req: AuthRequest, _res: Response, next: NextFunction) => {
		try {
			// 1. Đảm bảo authenticate đã chạy và req.user tồn tại
			if (!req.user || !req.user.role) {
				throw new AppError('Không có thông tin người dùng để phân quyền. Hãy đảm bảo authenticate middleware đã chạy trước.', 403);
			}

			// 2. Kiểm tra xem vai trò của người dùng có nằm trong danh sách cho phép không
			if (!allowedRoles.includes(req.user.role)) {
				throw new AppError('Bạn không có quyền truy cập tài nguyên này.', 403);
			}

			// 3. Nếu có quyền, chuyển sang middleware/controller tiếp theo
			next();
		} catch (error) {
			// Log lỗi phân quyền và chuyển cho middleware xử lý lỗi chung
			logError('Authorization failed', error);
			next(error);
		}
	};
};
