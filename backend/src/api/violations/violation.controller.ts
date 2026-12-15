import { Request, Response, NextFunction } from 'express';
import {
  GetViolationsQuery,
  AcknowledgeViolationBody,
} from './violation.validation';
import * as violationService from './violation.service';

/**
 * Get violation by ID
 * GET /violations/:id
 */
export const getViolationById = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const violation = await violationService.getViolationById(id);
    return res.json({ status: 'success', data: violation });
  } catch (err) {
    next(err);
  }
};

/**
 * Get all violations
 * GET /violations
 */
export const getAllViolations = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const query = req.query as unknown as GetViolationsQuery;
    const result = await violationService.getAllViolations(query);
    return res.json({ status: 'success', data: result });
  } catch (err) {
    next(err);
  }
};

/**
 * Acknowledge violation
 * PATCH /violations/:id/acknowledge
 */
export const acknowledgeViolation = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const payload = req.body as AcknowledgeViolationBody;
    const acknowledgedBy = req.user?.userId || '';
    
    const violation = await violationService.acknowledgeViolation(id, acknowledgedBy, payload);
    return res.json({ status: 'success', data: violation });
  } catch (err) {
    next(err);
  }
};

/**
 * Get violations by vessel
 * GET /vessels/:vesselId/violations
 */
export const getViolationsByVessel = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { vesselId } = req.params;
    const query = req.query as unknown as Partial<GetViolationsQuery>;
    const result = await violationService.getViolationsByVessel(vesselId, query);
    return res.json({ status: 'success', data: result });
  } catch (err) {
    next(err);
  }
};

/**
 * Get violations by trip
 * GET /trips/:tripId/violations
 */
export const getViolationsByTrip = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { tripId } = req.params;
    const query = req.query as unknown as Partial<GetViolationsQuery>;
    const result = await violationService.getViolationsByTrip(tripId, query);
    return res.json({ status: 'success', data: result });
  } catch (err) {
    next(err);
  }
};

/**
 * Get violation statistics for a vessel
 * GET /violations/stats?vesselId={id}
 */
export const getViolationStats = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { vesselId } = req.query;
    
    if (!vesselId || typeof vesselId !== 'string') {
      return res.status(400).json({ 
        status: 'error',
        message: 'vesselId query parameter is required' 
      });
    }
    
    const stats = await violationService.getViolationStats(vesselId);
    return res.json({ status: 'success', data: stats });
  } catch (err) {
    next(err);
  }
};
