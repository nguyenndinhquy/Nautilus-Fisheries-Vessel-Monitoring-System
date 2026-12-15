import { Router } from 'express';
import * as dashboardController from './dashboard.controller';
import { authenticate } from '../../core/middlewares/auth.middleware';

const router = Router();

/**
 * @swagger
 * /api/dashboard:
 *   get:
 *     summary: Get dashboard statistics for a vessel
 *     tags: [Dashboard]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: query
 *         name: vesselId
 *         required: true
 *         schema:
 *           type: string
 *           format: uuid
 *         description: UUID of the vessel
 *     responses:
 *       200:
 *         description: Dashboard statistics retrieved successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: string
 *                   example: success
 *                 data:
 *                   type: object
 *                   properties:
 *                     totalTrips:
 *                       type: integer
 *                       example: 15
 *                     currentTrip:
 *                       type: object
 *                       nullable: true
 *                       properties:
 *                         id:
 *                           type: string
 *                         tripCode:
 *                           type: string
 *                         tripStatus:
 *                           type: string
 *                         departureTime:
 *                           type: string
 *                           format: date-time
 *                     totalCatchWeight:
 *                       type: number
 *                       example: 1250.5
 *                     pendingNotifications:
 *                       type: integer
 *                       example: 3
 *                     expiringDocuments:
 *                       type: integer
 *                       example: 2
 *       400:
 *         description: Missing vesselId parameter
 *       403:
 *         description: Unauthorized to view this vessel's dashboard
 *       404:
 *         description: Vessel not found
 */
router.get('/', authenticate, dashboardController.getDashboardStats);

export default router;
