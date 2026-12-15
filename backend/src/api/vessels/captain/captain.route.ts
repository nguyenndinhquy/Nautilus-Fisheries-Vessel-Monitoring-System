import { Router } from 'express';
import { validate } from '../../../core/middlewares/validation.middleware';
import { assignCaptainSchema, deactivateCaptainSchema } from './captain.validation';
import * as captainController from './captain.controller';
import { authenticate, authorize } from '../../../core/middlewares/auth.middleware';

const router = Router();

// All captain assignment routes require authentication
router.use(authenticate);

// Get my assigned vessels (for captain role)
router.get('/me/vessels', authorize(['captain']), (req, res, next) =>
  captainController.getMyVessels(req, res, next),
);

// Assign captain to vessel (Admin, Government, Owner)
router.post(
  '/:vesselId/captain',
  authorize(['admin', 'government', 'fleet_owner', 'captain']),
  validate(assignCaptainSchema),
  (req, res, next) => captainController.assignCaptain(req, res, next),
);

// Get active captain for vessel
router.get(
  '/:vesselId/captain',
  authorize(['admin', 'government', 'fleet_owner', 'captain']),
  (req, res, next) => captainController.getActiveCaptain(req, res, next),
);

// Get captain assignment history for vessel
router.get(
  '/:vesselId/captain/history',
  authorize(['admin', 'government', 'fleet_owner', 'captain']),
  (req, res, next) => captainController.getAssignmentHistory(req, res, next),
);

// Deactivate captain assignment
router.delete(
  '/:vesselId/captain/:assignmentId',
  authorize(['admin', 'government', 'fleet_owner', 'captain']),
  validate(deactivateCaptainSchema),
  (req, res, next) => captainController.deactivateCaptain(req, res, next),
);

export default router;
