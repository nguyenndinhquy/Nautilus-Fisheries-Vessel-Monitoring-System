import { createTripRepository } from './planning.repository';
import {
  CreateTripBody,
  UpdateTripBody,
  UpdateTripStatusBody,
  ApproveTripBody,
  GetTripsQuery,
  AssignCrewBody,
} from './planning.validation';
import AppError from '../../../core/errors/AppError';
import prisma from '../../../core/config/db.config';
import { TripStatus, ApprovalStatus } from '@prisma/client';

/**
 * Generate trip code
 */
function generateTripCode(): string {
  const timestamp = Date.now().toString(36).toUpperCase();
  const random = Math.random().toString(36).substring(2, 6).toUpperCase();
  return `TRIP-${timestamp}-${random}`;
}

/**
 * Validate trip status workflow
 */
function validateStatusTransition(currentStatus: TripStatus, newStatus: TripStatus, approvalStatus: ApprovalStatus): void {
  // Status workflow: planned → approved → in_progress → completed/cancelled
  const validTransitions: Record<TripStatus, TripStatus[]> = {
    planned: ['approved', 'cancelled'],
    approved: ['in_progress', 'cancelled'],
    in_progress: ['completed', 'cancelled'],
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
 * Create trip
 */
export async function createTrip(data: CreateTripBody) {
  const repo = createTripRepository();

  // Verify vessel exists
  const vessel = await prisma.vessel.findUnique({
    where: { id: data.vesselId },
  });

  if (!vessel) {
    throw new AppError('Không tìm thấy tàu', 404);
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

  const trip = await repo.create({
    vesselId: data.vesselId,
    tripCode,
    departurePort: data.departurePort,
    departureTime: new Date(data.departureTime),
    expectedReturnTime: data.expectedReturnTime ? new Date(data.expectedReturnTime) : undefined,
    tripStatus: TripStatus.planned,
    approvalStatus: ApprovalStatus.pending,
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
export async function updateTrip(id: string, data: UpdateTripBody) {
  const repo = createTripRepository();

  // Check if trip exists
  const existingTrip = await repo.findById(id);
  if (!existingTrip) {
    throw new AppError('Không tìm thấy chuyến đi', 404);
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
export async function updateTripStatus(id: string, data: UpdateTripStatusBody) {
  const repo = createTripRepository();

  const existingTrip = await repo.findById(id);
  if (!existingTrip) {
    throw new AppError('Không tìm thấy chuyến đi', 404);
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
 * Delete trip
 */
export async function deleteTrip(id: string) {
  const repo = createTripRepository();

  const existingTrip = await repo.findById(id);
  if (!existingTrip) {
    throw new AppError('Không tìm thấy chuyến đi', 404);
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
export async function assignCrew(tripId: string, data: AssignCrewBody) {
  const repo = createTripRepository();

  // Verify trip exists
  const trip = await repo.findById(tripId);
  if (!trip) {
    throw new AppError('Không tìm thấy chuyến đi', 404);
  }

  // Verify crew exists
  const crew = await prisma.crew.findUnique({
    where: { id: data.crewId },
  });
  if (!crew) {
    throw new AppError('Không tìm thấy thuyền viên', 404);
  }

  // Check if crew is already assigned
  const existingAssignment = await prisma.crewAssignment.findFirst({
    where: {
      tripId,
      crewId: data.crewId,
    },
  });

  if (existingAssignment) {
    throw new AppError('Thuyền viên đã được phân công cho chuyến đi này', 409);
  }

  const assignment = await repo.assignCrew({
    tripId,
    crewId: data.crewId,
    role: data.role,
    joinDate: new Date(data.joinDate),
    leaveDate: data.leaveDate ? new Date(data.leaveDate) : undefined,
  });

  return assignment;
}

/**
 * Remove crew from trip
 */
export async function removeCrew(tripId: string, crewId: string) {
  const repo = createTripRepository();

  // Verify trip exists
  const trip = await repo.findById(tripId);
  if (!trip) {
    throw new AppError('Không tìm thấy chuyến đi', 404);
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
