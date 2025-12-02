import { Router } from 'express';
import { validate } from '../../core/middlewares/validation.middleware';
import {
  createGeofenceSchema,
  updateGeofenceSchema,
  getGeofencesSchema,
  checkPointSchema,
} from './geofence.validation';
import * as geofenceController from './geofence.controller';
import { authenticate, authorize } from '../../core/middlewares/auth.middleware';

const router = Router();

// All routes require authentication
router.use(authenticate);

// POST /geofence/check-point - Check if coordinates in zone
// Allowed: All authenticated users
router.post(
  '/check-point',
  validate(checkPointSchema),
  geofenceController.checkPoint,
);

// POST /geofence - Create geofence zone
// Allowed: Admin, Government only
router.post(
  '/',
  authorize(['admin', 'government']),
  validate(createGeofenceSchema),
  geofenceController.createGeofence,
);

// GET /geofence - Get all geofence zones
// Allowed: All authenticated users
router.get(
  '/',
  validate(getGeofencesSchema),
  geofenceController.getAllGeofences,
);

// GET /geofence/:id - Get geofence zone by ID
// Allowed: All authenticated users
router.get(
  '/:id',
  geofenceController.getGeofenceById,
);

// PUT /geofence/:id - Update geofence zone
// Allowed: Admin, Government only
router.put(
  '/:id',
  authorize(['admin', 'government']),
  validate(updateGeofenceSchema),
  geofenceController.updateGeofence,
);

// DELETE /geofence/:id - Delete geofence zone
// Allowed: Admin, Government only
router.delete(
  '/:id',
  authorize(['admin', 'government']),
  geofenceController.deleteGeofence,
);

export default router;
