import { Request, Response, NextFunction } from 'express';
import { verifyToken, JwtPayload } from '../utils/jwt.util';
import  AppError  from '../errors/AppError';
import { logWarn } from '../utils/logger.util';

declare global {
    namespace Express {
        interface Request {
            user?: JwtPayload;
            captainAssignment?: any; // Captain assignment data when requireCaptainOfVessel middleware is used
        }
    }
}

export const authenticate = (req: Request, res: Response, next: NextFunction): void => {
    try {
        const authHeader = req.headers.authorization;
        
        if (!authHeader) {
            throw new AppError('Token không được cung cấp', 401);
        }

        if (!authHeader.startsWith('Bearer ')) {
            throw new AppError('Token phải có định dạng Bearer', 401);
        }

        const token = authHeader.substring(7);
        
        if (!token) {
            throw new AppError('Token không được cung cấp', 401);
        }

        const decoded = verifyToken(token);
        req.user = decoded;
        next();
    } catch (error) {
        logWarn('Authentication failed', { 
            ip: req.ip, 
            userAgent: req.get('User-Agent'),
            path: req.path 
        });
        next(error);
    }
};

export const authorize = (roles: string[]) => {
    return (req: Request, res: Response, next: NextFunction): void => {
        if (!req.user) {
            throw new AppError('Chưa xác thực', 401);
        }

        if (!roles.includes(req.user.role)) {
            logWarn('Authorization failed', { 
                userId: req.user.userId,
                requiredRoles: roles,
                userRole: req.user.role,
                path: req.path
            });
            throw new AppError('Không có quyền truy cập', 403);
        }

        next();
    };
};
