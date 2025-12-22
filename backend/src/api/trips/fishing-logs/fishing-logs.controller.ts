import { Request, Response, NextFunction } from 'express';
import {
  CreateFishingLogBody,
  UpdateFishingLogBody,
  GetFishingLogsQuery,
  GetCatchReportQuery,
} from './fishing-logs.validation';
import * as fishingLogService from './fishing-logs.service';

/**
 * Create fishing log
 * POST /trips/fishing-logs
 */
export const createFishingLog = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const createdBy = req.user?.userId;
    const userRole = req.user?.role || '';

    if (!createdBy) {
      return res.status(401).json({ message: 'Unauthorized' });
    }

    const payload = req.body as CreateFishingLogBody;

    // Handle uploaded photo
    if (req.file) {
      payload.photoUrl = `/uploads/fishing-logs/${req.file.filename}`;
    }

    const fishingLog = await fishingLogService.createFishingLog(payload, createdBy, userRole);
    return res.status(201).json({ status: 'success', data: fishingLog });
  } catch (err) {
    next(err);
  }
};

/**
 * Get fishing log by ID
 * GET /trips/fishing-logs/:id
 */
export const getFishingLogById = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const fishingLog = await fishingLogService.getFishingLogById(id);
    return res.json({ status: 'success', data: fishingLog });
  } catch (err) {
    next(err);
  }
};

/**
 * Get all fishing logs
 * GET /trips/fishing-logs
 */
export const getAllFishingLogs = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const query = req.query as unknown as GetFishingLogsQuery;
    
    // Debug logging
    console.log('📋 Fishing logs query:', {
      tripId: query.tripId,
      speciesCode: query.speciesCode,
      limit: query.limit,
      offset: query.offset,
      userId: req.user?.userId,
      role: req.user?.role,
    });
    
    // Validate tripId if provided
    if (query.tripId) {
      const uuidRegex = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
      if (!uuidRegex.test(query.tripId)) {
        console.error('❌ Invalid tripId format:', query.tripId);
        return res.status(400).json({
          status: 'error',
          message: 'Invalid tripId format. Must be a valid UUID.',
        });
      }
    }
    
    const result = await fishingLogService.getAllFishingLogs(query);
    console.log('✅ Fishing logs fetched:', { count: result.total });
    return res.json({ status: 'success', data: result });
  } catch (err) {
    console.error('❌ Error in getAllFishingLogs:', err);
    next(err);
  }
};

/**
 * Update fishing log
 * PUT /trips/fishing-logs/:id
 */
export const updateFishingLog = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const payload = req.body as UpdateFishingLogBody;
    const userId = req.user?.userId || '';
    const userRole = req.user?.role || '';
    const fishingLog = await fishingLogService.updateFishingLog(id, payload, userId, userRole);
    return res.json({ status: 'success', data: fishingLog });
  } catch (err) {
    next(err);
  }
};

/**
 * Delete fishing log
 * DELETE /trips/fishing-logs/:id
 */
export const deleteFishingLog = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const result = await fishingLogService.deleteFishingLog(id);
    return res.json({ status: 'success', data: result });
  } catch (err) {
    next(err);
  }
};

/**
 * Get catch report by trip
 * GET /trips/fishing-logs/reports/catch
 */
export const getCatchReport = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const query = req.query as unknown as GetCatchReportQuery;
    const report = await fishingLogService.getCatchReportByTrip(query);
    return res.json({ status: 'success', data: report });
  } catch (err) {
    next(err);
  }
};
