import { Router } from 'express';
import { authenticate as authMiddleware } from '../../core/middlewares/auth.middleware';
import * as syncController from './sync.controller';

const router = Router();

/**
 * @route   POST /api/sync/push
 * @desc    Push batch data from mobile app (offline sync)
 * @access  Private (Captain, Fleet Owner)
 */
router.post('/push', authMiddleware, syncController.pushSync);

/**
 * @route   GET /api/sync/logs/:vesselId
 * @desc    Get sync history for a vessel
 * @access  Private (Captain, Fleet Owner)
 */
router.get('/logs/:vesselId', authMiddleware, syncController.getSyncLogs);

export default router;
