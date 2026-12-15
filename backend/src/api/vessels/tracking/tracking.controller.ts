import { Request, Response, NextFunction } from 'express';
import { SaveVMSDataBody, GetTrackHistoryQuery } from './tracking.validation';
import * as trackingService from './tracking.service';

/**
 * Save VMS data point
 * POST /vessels/:vesselId/tracking
 */
export const saveVMSData = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { vesselId } = req.params;
    const payload = req.body as SaveVMSDataBody;

    const vmsData = await trackingService.saveVMSData({
      vesselId,
      ...payload,
    });

    return res.status(201).json({ status: 'success', data: vmsData });
  } catch (err) {
    next(err);
  }
};

/**
 * Get vessel current position
 * GET /vessels/:vesselId/tracking/current
 */
export const getCurrentPosition = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { vesselId } = req.params;
    const currentPosition = await trackingService.getCurrentPosition(vesselId);

    return res.json({ status: 'success', data: currentPosition });
  } catch (err) {
    next(err);
  }
};

/**
 * Get all vessels' current positions
 * GET /vessels/tracking/all
 */
export const getAllCurrentPositions = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const positions = await trackingService.getAllCurrentPositions();

    return res.json({ status: 'success', data: positions });
  } catch (err) {
    next(err);
  }
};

/**
 * Get vessel track history
 * GET /vessels/:vesselId/tracking/history
 */
export const getTrackHistory = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { vesselId } = req.params;
    const query = req.query as unknown as GetTrackHistoryQuery;

    const result = await trackingService.getTrackHistory(
      vesselId,
      query.startTime,
      query.endTime,
      query.limit,
      query.offset
    );

    return res.json({ status: 'success', data: result });
  } catch (err) {
    next(err);
  }
};
