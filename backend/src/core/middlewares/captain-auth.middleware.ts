import { Request, Response, NextFunction } from 'express';
import { createCaptainRepository } from '../../api/vessels/captain/captain.repository';
import AppError from '../errors/AppError';

/**
 * Middleware to verify that the authenticated user is the active captain of a vessel
 * Use this middleware on routes that should only be accessible by the vessel's captain
 * 
 * Usage: router.post('/vessels/:vesselId/trips', authenticate, requireCaptainOfVessel, ...)
 */
export const requireCaptainOfVessel = async (
  req: Request,
  res: Response,
  next: NextFunction,
) => {
  try {
    const userId = req.user?.userId;
    const vesselId = req.params.vesselId;

    if (!userId) {
      throw new AppError('Chưa đăng nhập', 401);
    }

    if (!vesselId) {
      throw new AppError('Thiếu ID tàu', 400);
    }

    const repo = createCaptainRepository();
    const activeCaptain = await repo.findActiveCaptain(vesselId);

    if (!activeCaptain || activeCaptain.captainId !== userId) {
      throw new AppError('Bạn không phải thuyền trưởng của tàu này', 403);
    }

    // Store assignment info in request for later use
    req.captainAssignment = activeCaptain;

    next();
  } catch (err) {
    next(err);
  }
};

/**
 * Helper function to check if a user is the captain of a vessel (without throwing error)
 * Returns true if user is the active captain, false otherwise
 */
export const isCaptainOfVessel = async (userId: string, vesselId: string): Promise<boolean> => {
  try {
    const repo = createCaptainRepository();
    const activeCaptain = await repo.findActiveCaptain(vesselId);
    return activeCaptain !== null && activeCaptain.captainId === userId;
  } catch {
    return false;
  }
};
