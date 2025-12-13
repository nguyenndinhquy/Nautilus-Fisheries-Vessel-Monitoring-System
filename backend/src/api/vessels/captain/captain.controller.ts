import { Request, Response, NextFunction } from 'express';
import { AssignCaptainBody, DeactivateCaptainBody } from './captain.validation';
import * as captainService from './captain.service';

export const assignCaptain = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { vesselId } = req.params;
    const payload = req.body as AssignCaptainBody;
    const assignedBy = req.user?.userId as string;
    const userRole = req.user?.role as string;

    const assignment = await captainService.assignCaptain(vesselId, payload, assignedBy, userRole);
    return res.status(201).json({ status: 'success', data: assignment });
  } catch (err) {
    next(err);
  }
};

export const getActiveCaptain = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { vesselId } = req.params;
    const userId = req.user?.userId;
    const userRole = req.user?.role;

    const assignment = await captainService.getActiveCaptain(vesselId, userId, userRole);
    return res.json({ status: 'success', data: assignment });
  } catch (err) {
    next(err);
  }
};

export const getAssignmentHistory = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { vesselId } = req.params;
    const userId = req.user?.userId;
    const userRole = req.user?.role;

    const history = await captainService.getAssignmentHistory(vesselId, userId, userRole);
    return res.json({ status: 'success', data: history });
  } catch (err) {
    next(err);
  }
};

export const deactivateCaptain = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { vesselId, assignmentId } = req.params;
    const payload = req.body as DeactivateCaptainBody;
    const userId = req.user?.userId;
    const userRole = req.user?.role;

    const result = await captainService.deactivateCaptain(vesselId, assignmentId, payload, userId, userRole);
    return res.json({ status: 'success', data: result });
  } catch (err) {
    next(err);
  }
};

export const getMyVessels = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const captainId = req.user?.userId as string;
    const vessels = await captainService.getMyVessels(captainId);
    return res.json({ status: 'success', data: vessels });
  } catch (err) {
    next(err);
  }
};
