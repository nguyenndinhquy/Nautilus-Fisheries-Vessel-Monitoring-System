import { Router } from 'express';
import { validate } from '../../../core/middlewares/validation.middleware';
import { createVesselSchema, updateVesselSchema, getVesselsSchema } from './management.validation';
import * as vesselController from './management.controller';
import { authenticate, authorize } from '../../../core/middlewares/auth.middleware';

const router = Router();

// Note: Global authentication removed to allow public access for testing
// router.use(authenticate);

// Create Vessel (Admin, Government)
router.post(
  '/',
  authenticate,
  authorize(['admin', 'government']),
  validate(createVesselSchema),
  (req, res, next) => vesselController.createVessel(req, res, next),
);

// Get All Vessels (Requires Auth for role-based filtering)
router.get(
  '/',
  authenticate,
  validate(getVesselsSchema),
  (req, res, next) => vesselController.getAllVessels(req, res, next),
);

// Get One Vessel (Requires Auth for role-based access)
router.get(
  '/lookup',
  // authenticate, // Temporarily disabled for testing
  (req, res, next) => vesselController.lookupVessel(req, res, next),
);

// Get One Vessel (Requires Auth for role-based access)
router.get(
  '/:id',
  authenticate,
  (req, res, next) => vesselController.getVesselById(req, res, next),
);

// Update Vessel (Admin, Government)
router.put(
  '/:id',
  authenticate,
  authorize(['admin', 'government']),
  validate(updateVesselSchema),
  (req, res, next) => vesselController.updateVessel(req, res, next),
);

// Delete Vessel (Admin, Government)
router.delete(
  '/:id',
  authenticate,
  authorize(['admin', 'government']),
  (req, res, next) => vesselController.deleteVessel(req, res, next),
);

export default router;
