import { Request, Response, NextFunction } from 'express';
import {
  CreateTripBody,
  UpdateTripBody,
  UpdateTripStatusBody,
  ApproveTripBody,
  RejectTripBody,
  GetTripsQuery,
  AssignCrewBody,
} from './planning.validation';
import * as tripService from './planning.service';

/**
 * Create trip
 * POST /trips/planning
 */
export const createTrip = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const payload = req.body as CreateTripBody;
    const userId = req.user?.userId!;
    const userRole = req.user?.role!;
    
    const trip = await tripService.createTrip(payload, userId, userRole);
    return res.status(201).json({ status: 'success', data: trip });
  } catch (err) {
    next(err);
  }
};

/**
 * Get trip by ID
 * GET /trips/planning/:id
 */
export const getTripById = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const trip = await tripService.getTripById(id);
    return res.json({ status: 'success', data: trip });
  } catch (err) {
    next(err);
  }
};

/**
 * Get all trips
 * GET /trips/planning
 */
export const getAllTrips = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const query = req.query as unknown as GetTripsQuery;
    const result = await tripService.getAllTrips(query);
    return res.json({ 
      status: 'success', 
      data: result.items,
      pagination: {
        total: result.total,
        limit: result.limit,
        offset: result.offset
      }
    });
  } catch (err) {
    next(err);
  }
};

/**
 * Update trip
 * PUT /trips/planning/:id
 */
export const updateTrip = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const payload = req.body as UpdateTripBody;
    const userId = req.user?.userId!;
    const userRole = req.user?.role!;

    const trip = await tripService.updateTrip(id, payload, userId, userRole);
    return res.json({ status: 'success', data: trip });
  } catch (err) {
    next(err);
  }
};

/**
 * Update trip status
 * PATCH /trips/planning/:id/status
 */
export const updateTripStatus = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const payload = req.body as UpdateTripStatusBody;
    const userId = req.user?.userId!;
    const userRole = req.user?.role!;

    const trip = await tripService.updateTripStatus(id, payload, userId, userRole);
    return res.json({ status: 'success', data: trip });
  } catch (err) {
    next(err);
  }
};

/**
 * Approve trip
 * PATCH /trips/planning/:id/approve
 */
export const approveTrip = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const payload = req.body as ApproveTripBody;
    const approvedBy = req.user?.userId;

    if (!approvedBy) {
      return res.status(401).json({ message: 'Unauthorized' });
    }

    const trip = await tripService.approveTrip(id, approvedBy, payload);
    return res.json({ status: 'success', data: trip });
  } catch (err) {
    next(err);
  }
};

/**
 * Reject trip
 * PATCH /trips/planning/:id/reject
 */
export const rejectTrip = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const payload = req.body as RejectTripBody;
    const rejectedBy = req.user?.userId;

    if (!rejectedBy) {
      return res.status(401).json({ message: 'Unauthorized' });
    }

    const trip = await tripService.rejectTrip(id, rejectedBy, payload);
    return res.json({ status: 'success', data: trip });
  } catch (err) {
    next(err);
  }
};

/**
 * Delete trip
 * DELETE /trips/planning/:id
 */
export const deleteTrip = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const userId = req.user?.userId!;
    const userRole = req.user?.role!;

    const result = await tripService.deleteTrip(id, userId, userRole);
    return res.json({ status: 'success', data: result });
  } catch (err) {
    next(err);
  }
};

/**
 * Assign crew to trip
 * POST /trips/planning/:id/crew
 */
export const assignCrew = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const payload = req.body as AssignCrewBody;
    const userId = req.user?.userId!;
    const userRole = req.user?.role!;

    const assignment = await tripService.assignCrew(id, payload, userId, userRole);
    return res.status(201).json({ status: 'success', data: assignment });
  } catch (err) {
    next(err);
  }
};

/**
 * Remove crew from trip
 * DELETE /trips/planning/:id/crew/:crewId
 */
export const removeCrew = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id, crewId } = req.params;
    const userId = req.user?.userId!;
    const userRole = req.user?.role!;

    const result = await tripService.removeCrew(id, crewId, userId, userRole);
    return res.json({ status: 'success', data: result });
  } catch (err) {
    next(err);
  }
};

/**
 * Get crew by trip
 * GET /trips/planning/:id/crew
 */
export const getCrewByTrip = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const crewAssignments = await tripService.getCrewByTrip(id);
    return res.json({ status: 'success', data: crewAssignments });
  } catch (err) {
    next(err);
  }
};

/**
 * Get my vessels' trips (for captains)
 * GET /trips/planning/me
 */
export const getMyTrips = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const userId = req.user?.userId!;
    const query = req.query as unknown as Partial<GetTripsQuery>;
    const result = await tripService.getMyVesselsTrips(userId, query);
    return res.json({ 
      status: 'success', 
      data: result.items,
      pagination: {
        total: result.total,
        limit: result.limit,
        offset: result.offset
      }
    });
  } catch (err) {
    next(err);
  }
};

/**
 * Submit trip for approval (FL2 - Captain)
 * PATCH /trips/planning/:id/submit
 */
export const submitForApproval = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const userId = req.user?.userId!;
    const trip = await tripService.submitTripForApproval(id, userId);
    return res.json({ status: 'success', data: trip });
  } catch (err) {
    next(err);
  }
};

/**
 * Report returning (FL2 - Captain)
 * PATCH /trips/planning/:id/returning
 */
export const reportReturning = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const userId = req.user?.userId!;
    const trip = await tripService.reportReturning(id, userId);
    return res.json({ status: 'success', data: trip });
  } catch (err) {
    next(err);
  }
};

/**
 * Start trip (FL2 - Captain)
 * PATCH /trips/planning/:id/start
 */
export const startTrip = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const userId = req.user?.userId!;
    const trip = await tripService.startTrip(id, userId);
    return res.json({ status: 'success', data: trip });
  } catch (err) {
    next(err);
  }
};

/**
 * Complete trip (FL2 - Captain)
 * PATCH /trips/planning/:id/complete
 */
export const completeTrip = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const userId = req.user?.userId!;
    const trip = await tripService.completeTrip(id, userId);
    return res.json({ status: 'success', data: trip });
  } catch (err) {
    next(err);
  }
};
