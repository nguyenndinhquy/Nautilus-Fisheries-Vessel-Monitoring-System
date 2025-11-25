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
    const vessel = await vesselService.getVesselById(id);
    return res.json({ status: 'success', data: vessel });
  } catch (err) {
    next(err);
  }
};

export const getAllVessels = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const query = req.query as unknown as GetVesselQuery;
    const result = await vesselService.getAllVessels(query);
    return res.json({ status: 'success', data: result });
  } catch (err) {
    next(err);
  }
};

export const updateVessel = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const payload = req.body as UpdateVesselBody;
    const vessel = await vesselService.updateVessel(id, payload);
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
