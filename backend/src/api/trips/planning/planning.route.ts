import { Router } from 'express';
import { validate } from '../../../core/middlewares/validation.middleware';
import {
  createTripSchema,
  updateTripSchema,
  updateTripStatusSchema,
  approveTripSchema,
  rejectTripSchema,
  getTripsSchema,
  assignCrewSchema,
} from './planning.validation';
import * as tripController from './planning.controller';
import { authenticate, authorize } from '../../../core/middlewares/auth.middleware';

const router = Router();

// All routes require authentication
router.use(authenticate);

/**
 * @openapi
 * /trips/planning/me:
 *   get:
 *     tags:
 *       - Trip Planning
 *     summary: Get my trips
 *     description: Retrieve trips for vessels assigned to the current captain/owner (for mobile offline-first)
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: query
 *         name: tripStatus
 *         schema:
 *           type: string
 *           enum: [planned, awaiting_approval, approved, in_progress, returning, completed, cancelled]
 *         description: Filter by trip status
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
 *         description: My trips retrieved successfully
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
 *                     $ref: '#/components/schemas/Trip'
 *       401:
 *         description: Unauthorized
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 */
router.get(
  '/me',
  authorize(['captain', 'fleet_owner']),
  validate(getTripsSchema),
  tripController.getMyTrips,
);

/**
 * @openapi
 * /trips/planning:
 *   get:
 *     tags:
 *       - Trip Planning
 *     summary: Get all trips
 *     description: Retrieve list of all trips with optional filters
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: query
 *         name: vesselId
 *         schema:
 *           type: string
 *           format: uuid
 *         description: Filter by vessel ID
 *       - in: query
 *         name: tripStatus
 *         schema:
 *           type: string
 *           enum: [planned, awaiting_approval, approved, in_progress, returning, completed, cancelled]
 *         description: Filter by trip status
 *       - in: query
 *         name: approvalStatus
 *         schema:
 *           type: string
 *           enum: [pending, approved, rejected]
 *         description: Filter by approval status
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
 *         description: Trips retrieved successfully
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
 *                     $ref: '#/components/schemas/Trip'
 *       401:
 *         description: Unauthorized
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 */
router.get(
  '/',
  authorize(['fleet_owner', 'captain', 'admin', 'government']),
  validate(getTripsSchema),
  tripController.getAllTrips,
);

/**
 * @openapi
 * /trips/planning:
 *   post:
 *     tags:
 *       - Trip Planning
 *     summary: Create trip
 *     description: Create a new fishing trip (supports offline-first with client timestamp)
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             $ref: '#/components/schemas/CreateTripRequest'
 *           example:
 *             vesselId: "550e8400-e29b-41d4-a716-446655440000"
 *             tripCode: "TRIP-2025-001"
 *             departurePort: "Cảng Đà Nẵng"
 *             departureTime: "2025-12-07T06:00:00Z"
 *             expectedReturnTime: "2025-12-10T18:00:00Z"
 *     responses:
 *       201:
 *         description: Trip created successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: string
 *                   example: "success"
 *                 data:
 *                   $ref: '#/components/schemas/Trip'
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
  authorize(['fleet_owner', 'captain', 'admin', 'government']),
  validate(createTripSchema),
  tripController.createTrip,
);

/**
 * @openapi
 * /trips/planning/{id}:
 *   get:
 *     tags:
 *       - Trip Planning
 *     summary: Get trip by ID
 *     description: Retrieve detailed information of a specific trip
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: string
 *           format: uuid
 *         description: Trip ID
 *     responses:
 *       200:
 *         description: Trip retrieved successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: string
 *                   example: "success"
 *                 data:
 *                   $ref: '#/components/schemas/Trip'
 *       404:
 *         description: Trip not found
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
  authorize(['fleet_owner', 'captain', 'admin', 'government']),
  tripController.getTripById,
);

/**
 * @openapi
 * /trips/planning/{id}:
 *   put:
 *     tags:
 *       - Trip Planning
 *     summary: Update trip
 *     description: Update trip information
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: string
 *           format: uuid
 *         description: Trip ID
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               departurePort:
 *                 type: string
 *               departureTime:
 *                 type: string
 *                 format: date-time
 *               expectedReturnTime:
 *                 type: string
 *                 format: date-time
 *               actualReturnTime:
 *                 type: string
 *                 format: date-time
 *           example:
 *             expectedReturnTime: "2025-12-11T18:00:00Z"
 *     responses:
 *       200:
 *         description: Trip updated successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: string
 *                   example: "success"
 *                 data:
 *                   $ref: '#/components/schemas/Trip'
 *       404:
 *         description: Trip not found
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 */
router.put(
  '/:id',
  authorize(['fleet_owner', 'captain', 'admin', 'government']),
  validate(updateTripSchema),
  tripController.updateTrip,
);

// PATCH /trips/planning/:id/status - Update trip status
// Allowed: Fleet Owner, Captain, Admin, Government
router.patch(
  '/:id/status',
  authorize(['fleet_owner', 'captain', 'admin', 'government']),
  validate(updateTripStatusSchema),
  tripController.updateTripStatus,
);

// PATCH /trips/planning/:id/approve - Approve trip
// Allowed: Admin, Government
router.patch(
  '/:id/approve',
  authorize(['admin', 'government']),
  validate(approveTripSchema),
  tripController.approveTrip,
);

// PATCH /trips/planning/:id/reject - Reject trip
// Allowed: Admin, Government
router.patch(
  '/:id/reject',
  authorize(['admin', 'government']),
  validate(rejectTripSchema),
  tripController.rejectTrip,
);

// PATCH /trips/planning/:id/submit - Submit for approval (FL2)
// Allowed: Captain only
router.patch(
  '/:id/submit',
  authorize(['captain']),
  tripController.submitForApproval,
);

// PATCH /trips/planning/:id/returning - Report returning (FL2)
// Allowed: Captain only
router.patch(
  '/:id/returning',
  authorize(['captain']),
  tripController.reportReturning,
);

// PATCH /trips/planning/:id/start - Start trip (FL2)
// Allowed: Captain only
router.patch(
  '/:id/start',
  authorize(['captain']),
  tripController.startTrip,
);

// PATCH /trips/planning/:id/complete - Complete trip (FL2)
// Allowed: Captain only
router.patch(
  '/:id/complete',
  authorize(['captain']),
  tripController.completeTrip,
);

// DELETE /trips/planning/:id - Delete trip
// Allowed: Admin, Government
router.delete(
  '/:id',
  authorize(['admin', 'government']),
  tripController.deleteTrip,
);

// POST /trips/planning/:id/crew - Assign crew to trip
// Allowed: Fleet Owner, Captain, Admin, Government
router.post(
  '/:id/crew',
  authorize(['fleet_owner', 'captain', 'admin', 'government']),
  validate(assignCrewSchema),
  tripController.assignCrew,
);

// DELETE /trips/planning/:id/crew/:crewId - Remove crew from trip
// Allowed: Fleet Owner, Captain, Admin, Government
router.delete(
  '/:id/crew/:crewId',
  authorize(['fleet_owner', 'captain', 'admin', 'government']),
  tripController.removeCrew,
);

// GET /trips/planning/:id/crew - Get crew by trip
// Allowed: Fleet Owner, Captain, Admin, Government
router.get(
  '/:id/crew',
  authorize(['fleet_owner', 'captain', 'admin', 'government']),
  tripController.getCrewByTrip,
);

export default router;
