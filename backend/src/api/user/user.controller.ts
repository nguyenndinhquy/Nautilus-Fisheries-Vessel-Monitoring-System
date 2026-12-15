import { Request, Response, NextFunction } from 'express';
import { UpdateUserBody, CreateUserBody, GetUserQuery } from './user.validation';
import * as userService from './user.service';

export const getProfile = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const userId = req.user?.userId as string;
    const user = await userService.getProfile(userId);
    return res.json({ status: 'success', data: user });
  } catch (err) {
    next(err);
  }
};

export const updateProfile = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const userId = req.user?.userId as string;
    const payload = req.body;
    const user = await userService.updateProfile(userId, payload);
    return res.json({ status: 'success', data: user });
  } catch (err) {
    next(err);
  }
};

export const getUsers = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const query = req.query as unknown as GetUserQuery;
    const users = await userService.getAllUsers(query);
    return res.json({ status: 'success', data: users });
  } catch (err) {
    next(err);
  }
};

export const createUser = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const payload = req.body as CreateUserBody;
    const user = await userService.createUser(payload);
    return res.status(201).json({ status: 'success', data: user });
  } catch (err) {
    next(err);
  }
};
