import { Router } from 'express';
import managementRoute from './management/management.route';
import trackingRoute from './tracking/tracking.route';
import documentsRoute from './documents/documents.route';
import devicesRoute from './devices/devices.route';
import captainRoute from './captain/captain.route';

const router = Router();

// Captain assignment management (Specific path first)
router.use('/captain', captainRoute);

// VMS tracking - all vessels (must come before :vesselId routes)
import * as trackingController from './tracking/tracking.controller';
router.get('/tracking/all', trackingController.getAllCurrentPositions);

// VMS tracking data (per vessel)
router.use('/:vesselId/tracking', trackingRoute);

// Vessel documents
router.use('/:vesselId/documents', documentsRoute);

// VMS device management
router.use('/:vesselId/device', devicesRoute);

// Vessel management CRUD (Generic path last to avoid capturing other routes)
// Handles /api/vessels (GET, POST) and /api/vessels/:id (GET, PUT, DELETE)
router.use('/', managementRoute);

export default router;
