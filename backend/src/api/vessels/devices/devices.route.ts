import { Router } from 'express';
import { validate } from '../../../core/middlewares/validation.middleware';
import { RegisterDeviceSchema } from './devices.validation';
import * as devicesController from './devices.controller';

const router = Router({ mergeParams: true });

// POST /vessels/:vesselId/device - Register VMS device
router.post('/', validate(RegisterDeviceSchema), devicesController.registerDevice);

// GET /vessels/:vesselId/device/status - Get device status
router.get('/status', devicesController.getDeviceStatus);

export default router;
