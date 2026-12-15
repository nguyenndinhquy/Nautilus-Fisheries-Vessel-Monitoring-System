import { createTripRepository } from './planning.repository';
import {
  CreateTripBody,
  UpdateTripBody,
  UpdateTripStatusBody,
  ApproveTripBody,
  RejectTripBody,
  GetTripsQuery,
  AssignCrewBody,
} from './planning.validation';
import AppError from '../../../core/errors/AppError';
import CrewConflictError from '../../../core/errors/CrewConflictError';
import prisma from '../../../core/config/db.config';
import { TripStatus, ApprovalStatus } from '@prisma/client';
import { isCaptainOfVessel } from '../../../core/middlewares/captain-auth.middleware';
import { createCaptainRepository } from '../../vessels/captain/captain.repository';

/**
 * Generate trip code
 */
function generateTripCode(): string {
  const timestamp = Date.now().toString(36).toUpperCase();
  const random = Math.random().toString(36).substring(2, 6).toUpperCase();
  return `TRIP-${timestamp}-${random}`;
}

/**
 * Validate trip status workflow (FL2)
 */
function validateStatusTransition(currentStatus: TripStatus, newStatus: TripStatus, approvalStatus: ApprovalStatus): void {
  // Idempotent: allow same-status transitions (no-op)
  if (currentStatus === newStatus) {
    return;
  }

  // FL2 workflow: planned → awaiting_approval → approved → in_progress → returning → completed
  // Also allow: planned → in_progress (if approved)
  const validTransitions: Record<TripStatus, TripStatus[]> = {
    planned: ['awaiting_approval', 'in_progress', 'cancelled'],
    awaiting_approval: ['approved', 'planned', 'cancelled'], // Can go back to planned
    approved: ['in_progress', 'cancelled'],
    in_progress: ['returning', 'completed', 'cancelled'],
    returning: ['completed', 'cancelled'],
    completed: [],
    cancelled: [],
  };

  if (!validTransitions[currentStatus].includes(newStatus)) {
    throw new AppError(
      `Không thể chuyển trạng thái từ "${currentStatus}" sang "${newStatus}"`,
      400
    );
  }

  // Trip must be approved before it can start
  if (newStatus === 'in_progress' && approvalStatus !== 'approved') {
    throw new AppError('Chuyến đi phải được phê duyệt trước khi bắt đầu', 400);
  }
}

/**
 * Create trip with atomic crew assignment
 */
export async function createTrip(data: CreateTripBody, createdBy: string, userRole: string) {
  const repo = createTripRepository();

  // Verify vessel exists and is not soft-deleted
  const vessel = await prisma.vessel.findFirst({
    where: { 
      id: data.vesselId,
      deletedAt: null, // Soft delete check
    },
  });

  if (!vessel) {
    throw new AppError('Không tìm thấy tàu', 404);
  }

  // Authorization check: Only assigned captain, vessel owner, or admin/government can create trips
  const isCaptain = await isCaptainOfVessel(createdBy, data.vesselId);
  const isOwner = vessel.ownerId === createdBy;
  const isAdminOrGov = ['admin', 'government'].includes(userRole);

  if (!isCaptain && !isOwner && !isAdminOrGov) {
    throw new AppError('Bạn không có quyền tạo chuyến đi cho tàu này', 403);
  }

  // Generate trip code if not provided
  const tripCode = data.tripCode || generateTripCode();

  // Check if trip code already exists
  if (data.tripCode) {
    const existingTrip = await repo.findByTripCode(data.tripCode);
    if (existingTrip) {
      throw new AppError(`Mã chuyến đi ${data.tripCode} đã tồn tại`, 409);
    }
  }

  // === NEW: ATOMIC TRANSACTION for Trip + Crew Assignment ===
  const trip = await prisma.$transaction(async (tx) => {
    const txRepo = createTripRepository(tx);

    // Step 1: Validate crew availability if crewIds provided
    if (data.crewIds && data.crewIds.length > 0) {
      // Check for conflicts using repository method
      const conflicts = await txRepo.checkCrewConflicts(data.crewIds);

      // If conflicts found, throw CrewConflictError
      if (conflicts.length > 0) {
        throw new CrewConflictError(
          'Một số thuyền viên đang bận trên chuyến đi khác',
          conflicts
        );
      }

      // Verify all crew members exist
      const crewMembers = await tx.crew.findMany({
        where: { id: { in: data.crewIds } },
      });

      if (crewMembers.length !== data.crewIds.length) {
        throw new AppError('Một số thuyền viên không tồn tại', 404);
      }
    }

    // Step 2: Create trip
    const createdTrip = await tx.trip.create({
      data: {
        vesselId: data.vesselId,
        tripCode,
        departurePort: data.departurePort,
        departureTime: new Date(data.departureTime),
        expectedReturnTime: data.expectedReturnTime ? new Date(data.expectedReturnTime) : undefined,
        tripStatus: TripStatus.planned,
        approvalStatus: ApprovalStatus.pending,
      },
    });

    // Step 3: Assign crew members (if provided)
    if (data.crewIds && data.crewIds.length > 0) {
      // Extract date portion only (YYYY-MM-DD) to match @db.Date type
      // This avoids timezone issues with DateTime conversion
      const departureDateOnly = new Date(data.departureTime);
      departureDateOnly.setHours(0, 0, 0, 0); // Reset time to midnight UTC
      
      const crewData = data.crewIds.map((crewId) => ({
        crewId,
        role: undefined,
        joinDate: departureDateOnly, // Date only, no time component
        leaveDate: undefined,
      }));

      await txRepo.assignMultipleCrew(createdTrip.id, crewData);
    }

    // Return full trip with crew assignments
    return txRepo.findById(createdTrip.id);
  });

  return trip;
}

/**
 * Get trip by ID
 */
export async function getTripById(id: string) {
  const repo = createTripRepository();
  const trip = await repo.findById(id);

  if (!trip) {
    throw new AppError('Không tìm thấy chuyến đi', 404);
  }

  return trip;
}

/**
 * Get all trips
 */
export async function getAllTrips(query: GetTripsQuery) {
  const repo = createTripRepository();
  const trips = await repo.findAll(query);
  const total = await repo.count(query);

  return {
    items: trips,
    total,
    limit: query.limit,
    offset: query.offset,
  };
}

/**
 * Update trip
 */
export async function updateTrip(id: string, data: UpdateTripBody, userId: string, userRole: string) {
  const repo = createTripRepository();

  // Check if trip exists
  const existingTrip = await repo.findById(id);
  if (!existingTrip) {
    throw new AppError('Không tìm thấy chuyến đi', 404);
  }

  // Authorization check
  const hasAccess = await checkTripAccess(id, userId, userRole);
  if (!hasAccess) {
    throw new AppError('Bạn không có quyền cập nhật chuyến đi này', 403);
  }

  // Cannot update trip if it's in progress or completed
  if (existingTrip.tripStatus === 'in_progress' || existingTrip.tripStatus === 'completed') {
    throw new AppError('Không thể cập nhật chuyến đi đang diễn ra hoặc đã hoàn thành', 400);
  }

  const updateData: any = {};
  if (data.departurePort) updateData.departurePort = data.departurePort;
  if (data.departureTime) updateData.departureTime = new Date(data.departureTime);
  if (data.expectedReturnTime) updateData.expectedReturnTime = new Date(data.expectedReturnTime);
  if (data.actualReturnTime) updateData.actualReturnTime = new Date(data.actualReturnTime);

  const updatedTrip = await repo.update(id, updateData);
  return updatedTrip;
}

/**
 * Update trip status
 */
export async function updateTripStatus(id: string, data: UpdateTripStatusBody, userId: string, userRole: string) {
  const repo = createTripRepository();

  const existingTrip = await repo.findById(id);
  if (!existingTrip) {
    throw new AppError('Không tìm thấy chuyến đi', 404);
  }

  // Authorization check
  const hasAccess = await checkTripAccess(id, userId, userRole);
  if (!hasAccess) {
    throw new AppError('Bạn không có quyền cập nhật trạng thái chuyến đi này', 403);
  }

  // Validate status transition
  validateStatusTransition(existingTrip.tripStatus, data.tripStatus, existingTrip.approvalStatus);

  const updatedTrip = await repo.updateStatus(id, data.tripStatus);
  return updatedTrip;
}

/**
 * Approve trip
 */
export async function approveTrip(id: string, approvedBy: string, data: ApproveTripBody) {
  const repo = createTripRepository();

  const existingTrip = await repo.findById(id);
  if (!existingTrip) {
    throw new AppError('Không tìm thấy chuyến đi', 404);
  }

  if (existingTrip.approvalStatus !== 'pending') {
    throw new AppError('Chuyến đi đã được phê duyệt hoặc từ chối', 400);
  }

  const approvedTrip = await repo.approve(id, approvedBy, data.approvalNotes);
  return approvedTrip;
}

/**
 * Reject trip
 */
export async function rejectTrip(id: string, rejectedBy: string, data: RejectTripBody) {
  const repo = createTripRepository();

  const existingTrip = await repo.findById(id);
  if (!existingTrip) {
    throw new AppError('Không tìm thấy chuyến đi', 404);
  }

  if (existingTrip.approvalStatus !== 'pending') {
    throw new AppError('Chuyến đi đã được phê duyệt hoặc từ chối', 400);
  }

  const rejectedTrip = await repo.reject(id, rejectedBy, data.rejectionReason);
  return rejectedTrip;
}

/**
 * Delete trip
 */
export async function deleteTrip(id: string, userId: string, userRole: string) {
  const repo = createTripRepository();

  const existingTrip = await repo.findById(id);
  if (!existingTrip) {
    throw new AppError('Không tìm thấy chuyến đi', 404);
  }

  // Authorization check
  const hasAccess = await checkTripAccess(id, userId, userRole);
  if (!hasAccess) {
    throw new AppError('Bạn không có quyền xóa chuyến đi này', 403);
  }

  // Can only delete planned or cancelled trips
  if (existingTrip.tripStatus !== 'planned' && existingTrip.tripStatus !== 'cancelled') {
    throw new AppError('Chỉ có thể xóa chuyến đi ở trạng thái "planned" hoặc "cancelled"', 400);
  }

  await repo.softDelete(id);
  return { message: 'Xóa chuyến đi thành công' };
}

/**
 * Assign crew to trip
 */
export async function assignCrew(tripId: string, data: AssignCrewBody, userId: string, userRole: string) {
  const repo = createTripRepository();

  // Verify trip exists
  const trip = await repo.findById(tripId);
  if (!trip) {
    throw new AppError('Không tìm thấy chuyến đi', 404);
  }

  // Authorization check
  const hasAccess = await checkTripAccess(tripId, userId, userRole);
  if (!hasAccess) {
    throw new AppError('Bạn không có quyền phân công thuyền viên cho chuyến đi này', 403);
  }

  // Verify crew exists
  const crew = await prisma.crew.findUnique({
    where: { id: data.crewId },
  });
  if (!crew) {
    throw new AppError('Không tìm thấy thuyền viên', 404);
  }

  // Check if crew is already assigned to this trip
  const existingAssignment = await prisma.crewAssignment.findFirst({
    where: {
      tripId,
      crewId: data.crewId,
    },
  });

  if (existingAssignment) {
    throw new AppError('Thuyền viên đã được phân công cho chuyến đi này', 409);
  }

  // Check for conflicts with other in-progress trips
  const conflicts = await repo.checkCrewConflicts([data.crewId]);
  if (conflicts.length > 0) {
    throw new CrewConflictError(
      'Thuyền viên đang bận trên chuyến đi khác',
      conflicts
    );
  }

  // Prepare dates (convert to Date-only format to match schema @db.Date)
  const joinDateOnly = new Date(data.joinDate);
  joinDateOnly.setHours(0, 0, 0, 0);
  
  const leaveDateOnly = data.leaveDate ? new Date(data.leaveDate) : undefined;
  if (leaveDateOnly) {
    leaveDateOnly.setHours(0, 0, 0, 0);
  }

  const assignment = await repo.assignCrew({
    tripId,
    crewId: data.crewId,
    role: data.role,
    joinDate: joinDateOnly,
    leaveDate: leaveDateOnly,
  });

  return assignment;
}

/**
 * Remove crew from trip
 */
export async function removeCrew(tripId: string, crewId: string, userId: string, userRole: string) {
  const repo = createTripRepository();

  // Verify trip exists
  const trip = await repo.findById(tripId);
  if (!trip) {
    throw new AppError('Không tìm thấy chuyến đi', 404);
  }

  // Authorization check
  const hasAccess = await checkTripAccess(tripId, userId, userRole);
  if (!hasAccess) {
    throw new AppError('Bạn không có quyền cập nhật chuyến đi này', 403);
  }

  await repo.removeCrew(tripId, crewId);
  return { message: 'Xóa thuyền viên khỏi chuyến đi thành công' };
}

/**
 * Get crew by trip
 */
export async function getCrewByTrip(tripId: string) {
  const repo = createTripRepository();

  // Verify trip exists
  const trip = await repo.findById(tripId);
  if (!trip) {
    throw new AppError('Không tìm thấy chuyến đi', 404);
  }

  const crewAssignments = await repo.getCrewByTrip(tripId);
  return crewAssignments;
}

/**
 * Get trips for captain's assigned vessels
 */
export async function getMyVesselsTrips(captainId: string, query?: Partial<GetTripsQuery>) {
  const captainRepo = createCaptainRepository();
  const tripRepo = createTripRepository();

  // Get all vessels assigned to this captain
  const assignments = await captainRepo.findVesselsForCaptain(captainId, true);
  const vesselIds = assignments.map((a) => a.vesselId);

  if (vesselIds.length === 0) {
    return {
      items: [],
      total: 0,
      limit: query?.limit || 20,
      offset: query?.offset || 0,
    };
  }

  // Get trips for these vessels
  const trips = await tripRepo.findAll({
    ...query,
    vesselId: vesselIds.length === 1 ? vesselIds[0] : undefined,
    limit: query?.limit || 20,
    offset: query?.offset || 0,
  });

  // If multiple vessels, filter in memory (not ideal but works for now)
  const filteredTrips = vesselIds.length > 1 
    ? trips.filter((trip) => vesselIds.includes(trip.vesselId))
    : trips;

  const total = filteredTrips.length;

  return {
    items: filteredTrips,
    total,
    limit: query?.limit || 20,
    offset: query?.offset || 0,
  };
}

/**
 * Submit trip for approval (FL2 - Captain only)
 */
export async function submitTripForApproval(tripId: string, captainId: string) {
  const repo = createTripRepository();
  const trip = await repo.findById(tripId);

  if (!trip) {
    throw new AppError('Không tìm thấy chuyến đi', 404);
  }

  if (trip.tripStatus !== 'planned') {
    throw new AppError('Chỉ có thể gửi yêu cầu cho chuyến đi ở trạng thái PLANNED', 400);
  }

  // Update to AWAITING_APPROVAL
  const updatedTrip = await repo.updateStatus(tripId, 'awaiting_approval' as TripStatus);
  return updatedTrip;
}

/**
 * Report returning (FL2 - Captain only)
 */
export async function reportReturning(tripId: string, captainId: string) {
  const repo = createTripRepository();
  const trip = await repo.findById(tripId);

  if (!trip) {
    throw new AppError('Không tìm thấy chuyến đi', 404);
  }

  if (trip.tripStatus !== 'in_progress') {
    throw new AppError('Chỉ có thể báo cáo về bến khi chuyến đi đang diễn ra', 400);
  }

  const updatedTrip = await repo.updateStatus(tripId, 'returning' as TripStatus);
  return updatedTrip;
}

/**
 * Start trip (PATCH /:id/start)
 * Constraint: Only approved trips can start, and vessel must not have another in_progress trip
 */
export async function startTrip(tripId: string, userId: string) {
  const repo = createTripRepository();
  const trip = await repo.findById(tripId);

  if (!trip) {
    throw new AppError('Không tìm thấy chuyến đi', 404);
  }

  // Constraint: Only approved trips can start
  if (trip.approvalStatus !== 'approved') {
    throw new AppError('Chỉ có thể bắt đầu chuyến đi đã được phê duyệt', 400);
  }

  if (trip.tripStatus !== 'approved') {
    throw new AppError('Chuyến đi phải ở trạng thái "approved" để bắt đầu', 400);
  }

  // Validation: Check if vessel is already in another in_progress trip
  const activeTrip = await prisma.trip.findFirst({
    where: {
      vesselId: trip.vesselId,
      tripStatus: 'in_progress',
      deletedAt: null,
      id: { not: tripId }, // Exclude current trip
    },
  });

  if (activeTrip) {
    throw new AppError(
      `Tàu đang có chuyến đi khác đang diễn ra (${activeTrip.tripCode || activeTrip.id})`,
      409
    );
  }

  // Transaction: Update status + Create audit log
  const updatedTrip = await prisma.$transaction(async (tx) => {
    const txRepo = createTripRepository(tx);
    
    // Update trip status to in_progress
    const result = await txRepo.updateStatus(tripId, 'in_progress' as TripStatus);

    // Create audit log for compliance tracking
    await tx.auditLog.create({
      data: {
        userId,
        action: 'start_trip',
        entityType: 'trip',
        entityId: tripId,
        oldValue: { tripStatus: trip.tripStatus },
        newValue: { tripStatus: 'in_progress' },
      },
    });

    return result;
  });

  return updatedTrip;
}

/**
 * Complete trip (PATCH /:id/complete)
 * Constraint: Only in_progress or returning trips can be completed
 */
export async function completeTrip(tripId: string, userId: string) {
  const repo = createTripRepository();
  const trip = await repo.findById(tripId);

  if (!trip) {
    throw new AppError('Không tìm thấy chuyến đi', 404);
  }

  // Constraint: Only in_progress or returning trips can be completed
  if (trip.tripStatus !== 'in_progress' && trip.tripStatus !== 'returning') {
    throw new AppError(
      'Chỉ có thể hoàn thành chuyến đi đang diễn ra hoặc đang về bến',
      400
    );
  }

  // Transaction: Update status + actualReturnTime + Create audit log
  const updatedTrip = await prisma.$transaction(async (tx) => {
    // Update trip status to completed and set actualReturnTime
    const result = await tx.trip.update({
      where: { id: tripId },
      data: {
        tripStatus: 'completed',
        actualReturnTime: new Date(), // Set to now
      },
      include: {
        vessel: true,
        crewAssignments: {
          include: { crew: true },
        },
      },
    });

    // Create audit log for compliance tracking
    await tx.auditLog.create({
      data: {
        userId,
        action: 'complete_trip',
        entityType: 'trip',
        entityId: tripId,
        oldValue: { 
          tripStatus: trip.tripStatus,
          actualReturnTime: trip.actualReturnTime,
        },
        newValue: { 
          tripStatus: 'completed',
          actualReturnTime: new Date(),
        },
      },
    });

    return result;
  });

  return updatedTrip;
}

/**
 * Helper: Check if user has access to trip
 */
export async function checkTripAccess(tripId: string, userId: string, userRole: string): Promise<boolean> {
  const trip = await getTripById(tripId);
  const vessel = await prisma.vessel.findUnique({
    where: { id: trip.vesselId },
  });

  if (!vessel) return false;

  // Admin and government always have access
  if (['admin', 'government'].includes(userRole)) {
    return true;
  }

  // Check if captain of vessel
  const isCaptain = await isCaptainOfVessel(userId, trip.vesselId);
  if (isCaptain) return true;

  // Check if vessel owner
  if (vessel.ownerId === userId) return true;

  return false;
}

