import { Router } from 'express';
import { validate } from '../../../core/middlewares/validation.middleware';
import {
  createFishingLogSchema,
  updateFishingLogSchema,
  getFishingLogsSchema,
  getCatchReportSchema,
} from './fishing-logs.validation';
import * as fishingLogController from './fishing-logs.controller';
import { authenticate, authorize } from '../../../core/middlewares/auth.middleware';
import { upload } from '../../../core/config/upload.config';

const router = Router();

// All routes require authentication
router.use(authenticate);

/**
 * @openapi
 * /trips/fishing-logs/reports/catch:
 *   get:
 *     tags:
 *       - Fishing Logs
 *     summary: Get catch report
 *     description: Generate catch statistics report for a specific period and/or trip
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: query
 *         name: tripId
 *         schema:
 *           type: string
 *           format: uuid
 *         description: Filter by trip ID
 *       - in: query
 *         name: startDate
 *         schema:
 *           type: string
 *           format: date
 *         description: Start date for report period
 *       - in: query
 *         name: endDate
 *         schema:
 *           type: string
 *           format: date
 *         description: End date for report period
 *     responses:
 *       200:
 *         description: Catch report generated successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: string
 *                   example: "success"
 *                 data:
 *                   type: object
 *                   properties:
 *                     totalCatchWeightKg:
 *                       type: number
 *                     speciesBreakdown:
 *                       type: array
 *                       items:
 *                         type: object
 *                     averageDepthMeters:
 *                       type: number
 *       401:
 *         description: Unauthorized
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 */
router.get(
  '/reports/catch',
  authorize(['admin', 'government', 'fleet_owner', 'captain', 'fisherman']),
  validate(getCatchReportSchema),
  fishingLogController.getCatchReport,
);

/**
 * @openapi
 * /trips/fishing-logs:
 *   post:
 *     tags:
 *       - Fishing Logs
 *     summary: Create fishing log
 *     description: Record a new fishing activity log entry
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             $ref: '#/components/schemas/CreateFishingLogRequest'
 *           example:
 *             tripId: "550e8400-e29b-41d4-a716-446655440000"
 *             logTime: "2025-12-06T08:30:00Z"
 *             latitude: 12.5678
 *             longitude: 109.1234
 *             gpsAccuracyMeters: 5
 *             speciesCode: "THU"
 *             catchWeightKg: 45.5
 *             fishingMethod: "Lưới kéo"
 *             depthMeters: 50
 *             waterTemperatureC: 28.5
 *             notes: "Vùng biển tốt, nhiều cá"
 *     responses:
 *       201:
 *         description: Fishing log created successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: string
 *                   example: "success"
 *                 data:
 *                   $ref: '#/components/schemas/FishingLog'
 *       400:
 *         description: Validation error
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ValidationError'
 *       401:
 *         description: Unauthorized
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 */
router.post(
  '/',
  authorize(['fleet_owner', 'captain', 'fisherman']),
  upload.single('image'),
  validate(createFishingLogSchema),
  fishingLogController.createFishingLog,
);

/**
 * @openapi
 * /trips/fishing-logs:
 *   get:
 *     tags:
 *       - Fishing Logs
 *     summary: Get all fishing logs
 *     description: Retrieve list of fishing logs with optional filters
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: query
 *         name: tripId
 *         schema:
 *           type: string
 *           format: uuid
 *         description: Filter by trip ID
 *       - in: query
 *         name: speciesCode
 *         schema:
 *           type: string
 *         description: Filter by species code
 *       - in: query
 *         name: startDate
 *         schema:
 *           type: string
 *           format: date
 *         description: Filter logs from this date
 *       - in: query
 *         name: endDate
 *         schema:
 *           type: string
 *           format: date
 *         description: Filter logs until this date
 *       - in: query
 *         name: page
 *         schema:
 *           type: integer
 *           default: 1
 *         description: Page number
 *       - in: query
 *         name: limit
 *         schema:
 *           type: integer
 *           default: 10
 *         description: Items per page
 *     responses:
 *       200:
 *         description: Fishing logs retrieved successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: string
 *                   example: "success"
 *                 data:
 *                   type: array
 *                   items:
 *                     $ref: '#/components/schemas/FishingLog'
 *                 pagination:
 *                   type: object
 *                   properties:
 *                     page:
 *                       type: integer
 *                     limit:
 *                       type: integer
 *                     total:
 *                       type: integer
 *       401:
 *         description: Unauthorized
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 */
router.get(
  '/',
  authorize(['admin', 'government', 'fleet_owner', 'captain', 'fisherman']),
  validate(getFishingLogsSchema),
  fishingLogController.getAllFishingLogs,
);

/**
 * @openapi
 * /trips/fishing-logs/{id}:
 *   get:
 *     tags:
 *       - Fishing Logs
 *     summary: Get fishing log by ID
 *     description: Retrieve detailed information of a specific fishing log
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: string
 *           format: uuid
 *         description: Fishing log ID
 *     responses:
 *       200:
 *         description: Fishing log retrieved successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: string
 *                   example: "success"
 *                 data:
 *                   $ref: '#/components/schemas/FishingLog'
 *       404:
 *         description: Fishing log not found
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 *       401:
 *         description: Unauthorized
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 */
router.get(
  '/:id',
  authorize(['admin', 'government', 'fleet_owner', 'captain', 'fisherman']),
  fishingLogController.getFishingLogById,
);

/**
 * @openapi
 * /trips/fishing-logs/{id}:
 *   put:
 *     tags:
 *       - Fishing Logs
 *     summary: Update fishing log
 *     description: Update an existing fishing log entry
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: string
 *           format: uuid
 *         description: Fishing log ID
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               catchWeightKg:
 *                 type: number
 *               speciesCode:
 *                 type: string
 *               fishingMethod:
 *                 type: string
 *               depthMeters:
 *                 type: integer
 *               waterTemperatureC:
 *                 type: number
 *               notes:
 *                 type: string
 *           example:
 *             catchWeightKg: 50.0
 *             notes: "Cập nhật khối lượng chính xác"
 *     responses:
 *       200:
 *         description: Fishing log updated successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: string
 *                   example: "success"
 *                 data:
 *                   $ref: '#/components/schemas/FishingLog'
 *       404:
 *         description: Fishing log not found
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 *       401:
 *         description: Unauthorized
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 */
router.put(
  '/:id',
  authorize(['fleet_owner', 'captain', 'fisherman']),
  validate(updateFishingLogSchema),
  fishingLogController.updateFishingLog,
);

/**
 * @openapi
 * /trips/fishing-logs/{id}:
 *   delete:
 *     tags:
 *       - Fishing Logs
 *     summary: Delete fishing log
 *     description: Delete a fishing log entry (Admin/Government only)
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: string
 *           format: uuid
 *         description: Fishing log ID
 *     responses:
 *       200:
 *         description: Fishing log deleted successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: string
 *                   example: "success"
 *                 message:
 *                   type: string
 *                   example: "Fishing log deleted successfully"
 *       404:
 *         description: Fishing log not found
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 *       401:
 *         description: Unauthorized
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 *       403:
 *         description: Forbidden - Admin/Government only
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 */
router.delete(
  '/:id',
  authorize(['admin', 'government']),
  fishingLogController.deleteFishingLog,
);

export default router;
