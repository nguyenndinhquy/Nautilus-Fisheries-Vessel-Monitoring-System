import jwt from 'jsonwebtoken';
import { config } from '../config';
import AppError  from '../errors/AppError';

export interface JwtPayload {
    userId: string;
    role: string;
}

const JWT_EXPIRES_IN = '1h';
const JWT_REFRESH_EXPIRES_IN = '7d';

export const generateToken = (payload: JwtPayload): string => {
    return jwt.sign(payload, config.JWT_SECRET, { expiresIn: JWT_EXPIRES_IN });
};

export const generateRefreshToken = (payload: JwtPayload): string => {
    return jwt.sign(payload, config.JWT_REFRESH_SECRET, { expiresIn: JWT_REFRESH_EXPIRES_IN });
};

export const verifyToken = (token: string): JwtPayload => {
    try {
        return jwt.verify(token, config.JWT_SECRET) as JwtPayload;
    } catch (error) {
        if (error instanceof jwt.TokenExpiredError) {
            throw new AppError('Token đã hết hạn', 401);
        }
        if (error instanceof jwt.JsonWebTokenError) {
            throw new AppError('Token không hợp lệ', 401);
        }
        throw new AppError('Lỗi xác thực token', 401);
    }
};

export const verifyRefreshToken = (token: string): JwtPayload => {
    try {
        return jwt.verify(token, config.JWT_REFRESH_SECRET) as JwtPayload;
    } catch (error) {
        if (error instanceof jwt.TokenExpiredError) {
            throw new AppError('Refresh token đã hết hạn', 401);
        }
        if (error instanceof jwt.JsonWebTokenError) {
            throw new AppError('Refresh token không hợp lệ', 401);
        }
        throw new AppError('Lỗi xác thực refresh token', 401);
    }
};
