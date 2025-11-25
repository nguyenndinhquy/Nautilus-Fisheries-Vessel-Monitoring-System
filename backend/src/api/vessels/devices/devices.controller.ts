import { Request, Response, NextFunction } from 'express';
import { RegisterDeviceBody } from './devices.validation';
import * as devicesService from './devices.service';

/**
 * Register VMS device to vessel
 * POST /vessels/:vesselId/device
 */
export const registerDevice = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { vesselId } = req.params;
    const payload = req.body as RegisterDeviceBody;

    const vessel = await devicesService.registerDevice(vesselId, payload.vmsDeviceId);

    return res.status(200).json({ status: 'success', data: vessel });
  } catch (err) {
    next(err);
  }
};

/**
 * Get device status for a vessel
 * GET /vessels/:vesselId/device/status
 */
export const getDeviceStatus = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { vesselId } = req.params;
    const deviceStatus = await devicesService.getDeviceStatus(vesselId);

    return res.json({ status: 'success', data: deviceStatus });
  } catch (err) {
    next(err);
  }
};

/**
 * Get all offline devices
 * GET /devices/offline
 */
export const getOfflineDevices = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const minutesThreshold = req.query.minutesThreshold 
      ? parseInt(req.query.minutesThreshold as string) 
      : 60;

    const offlineDevices = await devicesService.getOfflineDevices(minutesThreshold);

    return res.json({ status: 'success', data: offlineDevices });
  } catch (err) {
    next(err);
  }
};

/**
 * Get all VMS devices
 * GET /devices
 */
export const getAllVMSDevices = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const devices = await devicesService.getAllVMSDevices();

    return res.json({ status: 'success', data: devices });
  } catch (err) {
    next(err);
  }
};
