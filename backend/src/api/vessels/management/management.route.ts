import { Router } from 'express';
import { validate } from '../../../core/middlewares/validation.middleware';
import { createVesselSchema, updateVesselSchema, getVesselsSchema } from './management.validation';
import * as vesselController from './management.controller';
import { authenticate, authorize } from '../../../core/middlewares/auth.middleware';

const router = Router();

// All vessel management routes require authentication
router.use(authenticate);

// Create Vessel (Admin, Government)
router.post(
  '/',
  authorize(['admin', 'government']),
  validate(createVesselSchema),
  (req, res, next) => vesselController.createVessel(req, res, next),
);

// Get All Vessels (Admin, Government, FleetOwner)
router.get(
  '/',
  authorize(['admin', 'government', 'fleet_owner']),
  validate(getVesselsSchema),
  (req, res, next) => vesselController.getAllVessels(req, res, next),
);

// Get One Vessel (Admin, Government, FleetOwner)
router.get(
  '/:id',
  authorize(['admin', 'government', 'fleet_owner']),
  (req, res, next) => vesselController.getVesselById(req, res, next),
);

// Update Vessel (Admin, Government)
router.put(
  '/:id',
  authorize(['admin', 'government']),
  validate(updateVesselSchema),
  (req, res, next) => vesselController.updateVessel(req, res, next),
);

// Delete Vessel (Admin, Government)
router.delete(
  '/:id',
  authorize(['admin', 'government']),
  (req, res, next) => vesselController.deleteVessel(req, res, next),
);

export default router;
