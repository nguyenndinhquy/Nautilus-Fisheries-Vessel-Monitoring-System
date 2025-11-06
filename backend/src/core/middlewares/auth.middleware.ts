import { Request, Response, NextFunction } from 'express';
import { verifyToken } from '../utils/jwt.util';

// Extend Express Request to add User information
export interface AuthRequest extends Request {
  user?: { userId: string; role: string };
}

// Middleware Auth JWT
export const authenticate = (req: AuthRequest, res: Response, next: NextFunction) => {
  // Logic removed by Gemini
  next();
};

// Middleware check role (Use after Authenticate)
export const authorize = (...allowedRoles: string[]) => {
  return (req: AuthRequest, res: Response, next: NextFunction) => {
    // Logic removed by Gemini
    next();
  };
};
