import { Router } from 'express';
import { validate } from '../../../core/middlewares/validation.middleware';
import {
  createFishingLogSchema,
  updateFishingLogSchema,
  getFishingLogsSchema,
  getCatchReportSchema,
} from './fishing-logs.validation';
import * as fishingLogController from './fishing-logs.controller';
import { authenticate, authorize } from '../../../core/middlewares/auth.middleware';

const router = Router();

// All routes require authentication
router.use(authenticate);

// GET /trips/fishing-logs/reports/catch - Get catch report (must be before /:id route)
// Allowed: Admin, Government, Fleet Owner, Captain, Fisherman
router.get(
  '/reports/catch',
  authorize(['admin', 'government', 'fleet_owner', 'captain', 'fisherman']),
  validate(getCatchReportSchema),
  fishingLogController.getCatchReport,
);

// POST /trips/fishing-logs - Create fishing log
// Allowed: Fleet Owner, Captain, Fisherman
router.post(
  '/',
  authorize(['fleet_owner', 'captain', 'fisherman']),
  validate(createFishingLogSchema),
  fishingLogController.createFishingLog,
);

// GET /trips/fishing-logs - Get all fishing logs
// Allowed: Admin, Government, Fleet Owner, Captain, Fisherman
router.get(
  '/',
  authorize(['admin', 'government', 'fleet_owner', 'captain', 'fisherman']),
  validate(getFishingLogsSchema),
  fishingLogController.getAllFishingLogs,
);

// GET /trips/fishing-logs/:id - Get fishing log by ID
// Allowed: Admin, Government, Fleet Owner, Captain, Fisherman
router.get(
  '/:id',
  authorize(['admin', 'government', 'fleet_owner', 'captain', 'fisherman']),
  fishingLogController.getFishingLogById,
);

// PUT /trips/fishing-logs/:id - Update fishing log
// Allowed: Fleet Owner, Captain, Fisherman
router.put(
  '/:id',
  authorize(['fleet_owner', 'captain', 'fisherman']),
  validate(updateFishingLogSchema),
  fishingLogController.updateFishingLog,
);

// DELETE /trips/fishing-logs/:id - Delete fishing log
// Allowed: Admin, Government
router.delete(
  '/:id',
  authorize(['admin', 'government']),
  fishingLogController.deleteFishingLog,
);

export default router;
