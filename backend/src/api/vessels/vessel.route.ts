import { Router } from 'express';
import managementRoute from './management/management.route';
import trackingRoute from './tracking/tracking.route';
import documentsRoute from './documents/documents.route';
import devicesRoute from './devices/devices.route';
import captainRoute from './captain/captain.route';

const router = Router();

// Vessel management CRUD
router.use('/management', managementRoute);

// VMS tracking data
router.use('/:vesselId/tracking', trackingRoute);

// Vessel documents
router.use('/:vesselId/documents', documentsRoute);

// VMS device management
router.use('/:vesselId/device', devicesRoute);

// Captain assignment management
router.use('/captain', captainRoute);

export default router;
