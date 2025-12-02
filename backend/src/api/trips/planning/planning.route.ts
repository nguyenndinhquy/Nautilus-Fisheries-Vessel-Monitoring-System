import { Router } from 'express';
import { validate } from '../../../core/middlewares/validation.middleware';
import {
  createTripSchema,
  updateTripSchema,
  updateTripStatusSchema,
  approveTripSchema,
  getTripsSchema,
  assignCrewSchema,
} from './planning.validation';
import * as tripController from './planning.controller';
import { authenticate, authorize } from '../../../core/middlewares/auth.middleware';

const router = Router();

// All routes require authentication
router.use(authenticate);

// GET /trips/planning/me - Get my vessels' trips (for captains)
// Allowed: Captain, Fleet Owner
router.get(
  '/me',
  authorize(['captain', 'fleet_owner']),
  validate(getTripsSchema),
  tripController.getMyTrips,
);

// GET /trips/planning - Get all trips
// Allowed: Fleet Owner, Captain, Admin, Government
router.get(
  '/',
  authorize(['fleet_owner', 'captain', 'admin', 'government']),
  validate(getTripsSchema),
  tripController.getAllTrips,
);

// POST /trips/planning - Create trip
// Allowed: Fleet Owner, Captain, Admin, Government
// Authorization enforced in service layer (checks captain assignment)
router.post(
  '/',
  authorize(['fleet_owner', 'captain', 'admin', 'government']),
  validate(createTripSchema),
  tripController.createTrip,
);

// GET /trips/planning/:id - Get trip by ID
// Allowed: Fleet Owner, Captain, Admin, Government
router.get(
  '/:id',
  authorize(['fleet_owner', 'captain', 'admin', 'government']),
  tripController.getTripById,
);

// PUT /trips/planning/:id - Update trip
// Allowed: Fleet Owner, Captain, Admin, Government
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
