import { Router } from 'express';
import { validate } from '../../../core/middlewares/validation.middleware';
import { SaveVMSDataSchema, GetTrackHistorySchema } from './tracking.validation';
import * as trackingController from './tracking.controller';

const router = Router({ mergeParams: true });

// POST /vessels/:vesselId/tracking - Save VMS data point
router.post('/', validate(SaveVMSDataSchema), trackingController.saveVMSData);

// GET /vessels/:vesselId/tracking/current - Get current position
router.get('/current', trackingController.getCurrentPosition);

// GET /vessels/:vesselId/tracking/history - Get track history
router.get('/history', validate(GetTrackHistorySchema), trackingController.getTrackHistory);

export default router;
