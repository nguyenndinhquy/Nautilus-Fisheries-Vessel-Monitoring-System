import { Router } from 'express';
import { authenticate as authMiddleware, authorize } from '../../core/middlewares/auth.middleware';
import * as complianceController from './compliance.controller';

const router = Router();

/**
 * @route   POST /api/reports/compliance/generate
 * @desc    Generate compliance report for a vessel
 * @access  Private (Admin, Government only)
 */
router.post(
  '/generate',
  authMiddleware,
  authorize(['admin', 'government']),
  complianceController.generateReport
);

/**
 * @route   GET /api/vessels/:vesselId/compliance/summary
 * @desc    Get latest compliance summary for a vessel
 * @access  Private (Owner, Captain, Admin, Government)
 */
router.get(
  '/vessels/:vesselId/compliance/summary',
  authMiddleware,
  complianceController.getComplianceSummary
);

export default router;
