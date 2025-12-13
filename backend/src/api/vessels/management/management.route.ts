import { Router } from 'express';
import { validate } from '../../../core/middlewares/validation.middleware';
import { createVesselSchema, updateVesselSchema, getVesselsSchema } from './management.validation';
import * as vesselController from './management.controller';
import { authenticate, authorize } from '../../../core/middlewares/auth.middleware';

const router = Router();

// Note: Global authentication removed to allow public access for testing
// router.use(authenticate);

/**
 * @openapi
 * /vessels:
 *   post:
 *     tags:
 *       - Vessels
 *     summary: Create vessel
 *     description: Register a new fishing vessel (Admin/Government only)
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             $ref: '#/components/schemas/CreateVesselRequest'
 *           example:
 *             vesselCode: "VN-DN-12345"
 *             vesselName: "Tàu Cá Biển Đông"
 *             ownerId: "550e8400-e29b-41d4-a716-446655440000"
 *             vesselType: "Tàu kéo"
 *             lengthMeters: 24.5
 *             grossTonnage: 150.5
 *             enginePowerHp: 320
 *             buildYear: 2018
 *             registrationPort: "Đà Nẵng"
 *             status: "active"
 *     responses:
 *       201:
 *         description: Vessel created successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: string
 *                   example: "success"
 *                 data:
 *                   $ref: '#/components/schemas/Vessel'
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
 *       403:
 *         description: Forbidden - Admin/Government only
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 */
router.post(
  '/',
  authenticate,
  authorize(['admin', 'government' ]),
  validate(createVesselSchema),
  (req, res, next) => vesselController.createVessel(req, res, next),
);

/**
 * @openapi
 * /vessels:
 *   get:
 *     tags:
 *       - Vessels
 *     summary: Get all vessels
 *     description: Retrieve list of vessels (for Dashboard) - Filtered by user role
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: query
 *         name: status
 *         schema:
 *           type: string
 *           enum: [active, inactive, maintenance, decommissioned]
 *         description: Filter by vessel status
 *       - in: query
 *         name: ownerId
 *         schema:
 *           type: string
 *           format: uuid
 *         description: Filter by owner ID
 *       - in: query
 *         name: page
 *         schema:
 *           type: integer
 *           default: 1
 *       - in: query
 *         name: limit
 *         schema:
 *           type: integer
 *           default: 10
 *     responses:
 *       200:
 *         description: Vessels retrieved successfully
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
 *                     $ref: '#/components/schemas/Vessel'
 *       401:
 *         description: Unauthorized
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 */
router.get(
  '/',
  authenticate,
  validate(getVesselsSchema),
  (req, res, next) => vesselController.getAllVessels(req, res, next),
);

/**
 * @openapi
 * /vessels/lookup:
 *   get:
 *     tags:
 *       - Vessels
 *     summary: Lookup vessel by code
 *     description: Find vessel by vessel code (for quick search)
 *     parameters:
 *       - in: query
 *         name: vesselCode
 *         required: true
 *         schema:
 *           type: string
 *         description: Vessel registration code
 *     responses:
 *       200:
 *         description: Vessel found
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: string
 *                   example: "success"
 *                 data:
 *                   $ref: '#/components/schemas/Vessel'
 *       404:
 *         description: Vessel not found
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 */
router.get(
  '/lookup',
  // authenticate, // Temporarily disabled for testing
  (req, res, next) => vesselController.lookupVessel(req, res, next),
);

/**
 * @openapi
 * /vessels/{id}:
 *   get:
 *     tags:
 *       - Vessels
 *     summary: Get vessel by ID
 *     description: Retrieve detailed vessel information (for Vessel Profile screen) - Captain/Owner can view their vessels
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: string
 *           format: uuid
 *         description: Vessel ID
 *     responses:
 *       200:
 *         description: Vessel retrieved successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: string
 *                   example: "success"
 *                 data:
 *                   $ref: '#/components/schemas/Vessel'
 *       404:
 *         description: Vessel not found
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
  authenticate,
  authorize(['fleet_owner', 'captain', 'admin', 'government']),
  (req, res, next) => vesselController.getVesselById(req, res, next),
);

/**
 * @openapi
 * /vessels/{id}:
 *   put:
 *     tags:
 *       - Vessels
 *     summary: Update vessel
 *     description: Update vessel information (Fleet Owner/Captain can update their vessels, Admin/Government can update any)
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: string
 *           format: uuid
 *         description: Vessel ID
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               vesselName:
 *                 type: string
 *               vesselType:
 *                 type: string
 *               lengthMeters:
 *                 type: number
 *               grossTonnage:
 *                 type: number
 *               enginePowerHp:
 *                 type: integer
 *               status:
 *                 type: string
 *                 enum: [active, inactive, maintenance, decommissioned]
 *           example:
 *             vesselName: "Tàu Cá Biển Đông 01"
 *             status: "active"
 *     responses:
 *       200:
 *         description: Vessel updated successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: string
 *                   example: "success"
 *                 data:
 *                   $ref: '#/components/schemas/Vessel'
 *       404:
 *         description: Vessel not found
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 */
router.put(
  '/:id',
  authenticate,
  authorize(['fleet_owner', 'captain', 'admin', 'government']),
  validate(updateVesselSchema),
  (req, res, next) => vesselController.updateVessel(req, res, next),
);

/**
 * @openapi
 * /vessels/{id}:
 *   delete:
 *     tags:
 *       - Vessels
 *     summary: Delete vessel
 *     description: Delete a vessel (Fleet Owner/Captain can delete their vessels, Admin/Government can delete any)
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: string
 *           format: uuid
 *         description: Vessel ID
 *     responses:
 *       200:
 *         description: Vessel deleted successfully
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
 *                   example: "Vessel deleted successfully"
 *       404:
 *         description: Vessel not found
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
  authenticate,
  authorize(['fleet_owner', 'captain', 'admin', 'government']),
  (req, res, next) => vesselController.deleteVessel(req, res, next),
);

export default router;
