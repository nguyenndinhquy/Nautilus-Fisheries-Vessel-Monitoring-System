import { Request, Response, NextFunction } from 'express';
import { logError } from '../utils/logger.util';

// Middleware xử lý lỗi chung
export const errorMiddleware = (err: any, req: Request, res: Response, next: NextFunction) => {
  // Logic removed by Gemini
  next(err);
};
