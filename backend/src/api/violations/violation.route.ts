import { Router } from 'express';
import { validate } from '../../core/middlewares/validation.middleware';
import {
  getViolationsSchema,
  acknowledgeViolationSchema,
} from './violation.validation';
import * as violationController from './violation.controller';
import { authenticate, authorize } from '../../core/middlewares/auth.middleware';

const router = Router();

// All routes require authentication
router.use(authenticate);

// GET /violations - Get all violations
// Allowed: Admin, Government
router.get(
  '/',
  authorize(['admin', 'government']),
  validate(getViolationsSchema),
  violationController.getAllViolations,
);

// GET /violations/:id - Get violation details
// Allowed: Admin, Government
router.get(
  '/:id',
  authorize(['admin', 'government']),
  violationController.getViolationById,
);

// PATCH /violations/:id/acknowledge - Acknowledge violation
// Allowed: Admin, Government only
router.patch(
  '/:id/acknowledge',
  authorize(['admin', 'government']),
  validate(acknowledgeViolationSchema),
  violationController.acknowledgeViolation,
);

// GET /violations/stats - Get violation statistics for a vessel
// Allowed: All authenticated users (stats filtered by vessel access)
router.get(
  '/stats',
  violationController.getViolationStats,
);

export default router;
