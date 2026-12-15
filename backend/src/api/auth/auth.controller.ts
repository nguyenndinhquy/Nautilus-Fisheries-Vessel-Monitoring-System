import { Request, Response, NextFunction } from 'express';
import { RegisterBody, LoginBody, RefreshTokenBody, ForgotPasswordBody, ResetPasswordBody, ChangePasswordBody } from './auth.validation';
import * as authService from './auth.service';

export const register = async (req: Request<{}, {}, RegisterBody>, res: Response, next: NextFunction) => {
  try {
    const payload = req.body;
    const result = await authService.register(payload);
    return res.status(201).json({ status: 'success', data: result });
  } catch (err) {
    next(err);
  }
};

export const login = async (req: Request<{}, {}, LoginBody>, res: Response, next: NextFunction) => {
  try {
    const payload = req.body;
    const result = await authService.login(payload);
    return res.status(200).json({ status: 'success', data: result });
  } catch (err) {
    next(err);
  }
};

export const refreshToken = async (req: Request<{}, {}, RefreshTokenBody>, res: Response, next: NextFunction) => {
  try {
    const { refreshToken } = req.body;
    const tokens = await authService.refreshToken({ refreshToken });
    return res.json({ status: 'success', data: tokens });
  } catch (err) {
    next(err);
  }
};

export const forgotPassword = async (req: Request<{}, {}, ForgotPasswordBody>, res: Response, next: NextFunction) => {
  try {
    const payload = req.body;
    await authService.forgotPassword(payload);
    return res.json({ status: 'success', message: 'Yêu cầu đặt lại mật khẩu đã được xử lý' });
  } catch (err) {
    next(err);
  }
};

export const resetPassword = async (req: Request<{}, {}, ResetPasswordBody>, res: Response, next: NextFunction) => {
  try {
    const payload = req.body;
    await authService.resetPassword(payload);
    return res.json({ status: 'success', message: 'Mật khẩu đã được đặt lại' });
  } catch (err) {
    next(err);
  }
};

export const changePassword = async (req: Request<{}, {}, ChangePasswordBody>, res: Response, next: NextFunction) => {
  try {
    const userId = req.user?.userId as string;
    const payload = req.body;
    await authService.changePassword(userId, payload);
    return res.json({ status: 'success', message: 'Đổi mật khẩu thành công' });
  } catch (err) {
    next(err);
  }
};

export const logout = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const userId = req.user?.userId as string;
    await authService.logout(userId);
    return res.json({ status: 'success', message: 'Đã đăng xuất' });
  } catch (err) {
    next(err);
  }
};

export const me = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const userId = req.user?.userId as string;
    const user = await authService.getProfile(userId);
    return res.json({ status: 'success', data: user });
  } catch (err) {
    next(err);
  }
};