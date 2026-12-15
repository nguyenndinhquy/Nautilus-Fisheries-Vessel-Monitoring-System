import { Request, Response, NextFunction } from 'express';
import {
  CreateGeofenceBody,
  UpdateGeofenceBody,
  GetGeofencesQuery,
  CheckPointBody,
} from './geofence.validation';
import * as geofenceService from './geofence.service';

/**
 * Create geofence zone
 * POST /geofence
 */
export const createGeofence = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const payload = req.body as CreateGeofenceBody;
    const geofence = await geofenceService.createGeofence(payload);
    return res.status(201).json({ status: 'success', data: geofence });
  } catch (err) {
    next(err);
  }
};

/**
 * Get geofence zone by ID
 * GET /geofence/:id
 */
export const getGeofenceById = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const geofence = await geofenceService.getGeofenceById(id);
    return res.json({ status: 'success', data: geofence });
  } catch (err) {
    next(err);
  }
};

/**
 * Get all geofence zones
 * GET /geofence
 */
export const getAllGeofences = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const query = req.query as unknown as GetGeofencesQuery;
    const result = await geofenceService.getAllGeofences(query);
    return res.json({ status: 'success', data: result });
  } catch (err) {
    next(err);
  }
};

/**
 * Update geofence zone
 * PUT /geofence/:id
 */
export const updateGeofence = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const payload = req.body as UpdateGeofenceBody;
    const geofence = await geofenceService.updateGeofence(id, payload);
    return res.json({ status: 'success', data: geofence });
  } catch (err) {
    next(err);
  }
};

/**
 * Delete geofence zone
 * DELETE /geofence/:id
 */
export const deleteGeofence = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const result = await geofenceService.deleteGeofence(id);
    return res.json({ status: 'success', data: result });
  } catch (err) {
    next(err);
  }
};

/**
 * Check if coordinates are in any zones
 * POST /geofence/check-point
 */
export const checkPoint = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const payload = req.body as CheckPointBody;
    const result = await geofenceService.checkPoint(payload);
    return res.json({ status: 'success', data: result });
  } catch (err) {
    next(err);
  }
};
