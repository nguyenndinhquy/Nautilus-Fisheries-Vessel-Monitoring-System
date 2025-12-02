import { Request, Response, NextFunction } from 'express';
import { CreateVesselBody, UpdateVesselBody, GetVesselQuery } from './management.validation';
import * as vesselService from './management.service';

export const createVessel = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const payload = req.body as CreateVesselBody;
    const vessel = await vesselService.createVessel(payload);
    return res.status(201).json({ status: 'success', data: vessel });
  } catch (err) {
    next(err);
  }
};

export const getVesselById = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const userId = req.user?.userId;
    const userRole = req.user?.role;
    const vessel = await vesselService.getVesselById(id, userId, userRole);
    return res.json({ status: 'success', data: vessel });
  } catch (err) {
    next(err);
  }
};

export const getAllVessels = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const query = req.query as unknown as GetVesselQuery;
    const userId = req.user?.userId;
    const userRole = req.user?.role;
    const result = await vesselService.getAllVessels(query, userId, userRole);
    // Flatten structure: data is the list, pagination info is separate
    return res.json({ 
      status: 'success', 
      data: result.items,
      pagination: {
        total: result.total,
        limit: result.limit,
        offset: result.offset
      }
    });
  } catch (err) {
    next(err);
  }
};

export const updateVessel = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const payload = req.body as UpdateVesselBody;
    const userId = req.user?.userId || '';
    const userRole = req.user?.role || '';
    const vessel = await vesselService.updateVessel(id, payload, userId, userRole);
    return res.json({ status: 'success', data: vessel });
  } catch (err) {
    next(err);
  }
};

export const deleteVessel = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const result = await vesselService.deleteVessel(id);
    return res.json({ status: 'success', data: result });
  } catch (err) {
    next(err);
  }
};

export const lookupVessel = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { code } = req.query;
    if (!code || typeof code !== 'string') {
      return res.status(400).json({ message: 'Vessel code is required' });
    }
    const result = await vesselService.lookupVesselByCode(code);
    return res.json({ status: 'success', data: result });
  } catch (err) {
    next(err);
  }
};
