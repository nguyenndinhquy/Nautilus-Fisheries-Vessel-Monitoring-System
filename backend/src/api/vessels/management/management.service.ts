import { createVesselRepository } from './management.repository';
import { CreateVesselBody, UpdateVesselBody, GetVesselQuery } from './management.validation';
import AppError from '../../../core/errors/AppError';
import { Prisma } from '@prisma/client';
import { createTripRepository } from '../../trips/planning/planning.repository';
import { createAuthRepository } from '../../auth/auth.repository.revised';

export const createVessel = async (payload: CreateVesselBody) => {
  const repo = createVesselRepository();
  const userRepo = createAuthRepository();

  // Check if owner exists
  const owner = await userRepo.findUserById(payload.ownerId);
  if (!owner) {
    throw new AppError(`Không tìm thấy chủ tàu với ID: ${payload.ownerId}`, 400);
  }

  // Check if vessel code exists
  const existingVessel = await repo.findByVesselCode(payload.vesselCode);
  if (existingVessel) {
    throw new AppError(`Tàu với mã ${payload.vesselCode} đã tồn tại`, 409);
  }

  // Check if VMS device ID exists (if provided)
  if (payload.vmsDeviceId) {
    const existingDevice = await repo.findByVmsDeviceId(payload.vmsDeviceId);
    if (existingDevice) {
      throw new AppError(
        `Thiết bị VMS với mã ${payload.vmsDeviceId} đã được sử dụng cho tàu ${existingDevice.vesselCode}`,
        400
      );
    }
  }

  // Create vessel
  const vessel = await repo.create(payload as Prisma.VesselUncheckedCreateInput);
  return vessel;
};

export const getVesselById = async (id: string, userId?: string, userRole?: string) => {
  const repo = createVesselRepository();
  const vessel = await repo.findById(id);
  
  if (!vessel) {
    throw new AppError('Không tìm thấy tàu', 404);
  }

  // Authorization check
  if (userId && userRole) {
    // Admin and Government can view all vessels
    if (userRole === 'admin' || userRole === 'government') {
      return vessel;
    }

    // Fleet Owner can only view their own vessels
    if (userRole === 'fleet_owner') {
      if (vessel.ownerId !== userId) {
        throw new AppError('Bạn không có quyền xem tàu này', 403);
      }
      return vessel;
    }

    // Captain can only view vessels they are assigned to
    if (userRole === 'captain') {
      const assignment = await repo.findActiveCaptainAssignment(id, userId);
      if (!assignment) {
        throw new AppError('Bạn không có quyền xem tàu này', 403);
      }
      return vessel;
    }
  }

  return vessel;
};

export const getAllVessels = async (query: GetVesselQuery, userId?: string, userRole?: string) => {
  const repo = createVesselRepository();
  
  // Apply role-based filtering
  const enhancedQuery = { ...query };
  
  if (userId && userRole) {
    // Fleet Owner can only see their own vessels
    if (userRole === 'fleet_owner') {
      enhancedQuery.ownerId = userId;
    }
    
    // Captain can only see vessels they are assigned to
    if (userRole === 'captain') {
      const assignedVesselIds = await repo.findVesselIdsByCaptain(userId);
      if (assignedVesselIds.length === 0) {
        return { items: [], total: 0, limit: query.limit, offset: query.offset };
      }
      // Add vessel IDs filter to query
      (enhancedQuery as any).vesselIds = assignedVesselIds;
    }
  }
  
  const vessels = await repo.findAll(enhancedQuery);
  const total = await repo.count(enhancedQuery);
  
  return {
    items: vessels,
    total,
    limit: query.limit,
    offset: query.offset,
  };
};

export const updateVessel = async (
  id: string,
  payload: UpdateVesselBody,
  userId: string,
  userRole: string
) => {
  const repo = createVesselRepository();
  
  // Check if vessel exists
  const existingVessel = await repo.findById(id);
  if (!existingVessel) {
    throw new AppError('Không tìm thấy tàu', 404);
  }

  // Check vmsDeviceId uniqueness if being updated
  if (payload.vmsDeviceId) {
    const existingDevice = await repo.findByVmsDeviceId(payload.vmsDeviceId);
    if (existingDevice && existingDevice.id !== id) {
      throw new AppError(
        `Thiết bị VMS với mã ${payload.vmsDeviceId} đã được sử dụng cho tàu ${existingDevice.vesselCode}`,
        400
      );
    }
  }

  // FL1: Fleet Owner restrictions
  if (userRole === 'fleet_owner') {
    // Owner can only update their own vessels
    if (existingVessel.ownerId !== userId) {
      throw new AppError('Bạn không có quyền cập nhật tàu này', 403);
    }

    // Owner CANNOT update technical fields (FL1 requirement)
    const restrictedFields = [
      'lengthMeters',
      'grossTonnage',
      'enginePowerHp',
      'buildYear',
      'registrationPort',
      'imoNumber',
      'vmsDeviceId',
      'vesselCode',
      'registrationNumber',
    ];

    const attemptedRestrictedUpdates = restrictedFields.filter(
      field => (payload as any)[field] !== undefined
    );

    if (attemptedRestrictedUpdates.length > 0) {
      throw new AppError(
        `Chủ tàu không được phép cập nhật các trường kỹ thuật: ${attemptedRestrictedUpdates.join(', ')}`,
        403
      );
    }
  }

  // Captain restrictions - similar to fleet_owner
  if (userRole === 'captain') {
    // Captain can only update vessels they are assigned to
    const assignment = await repo.findActiveCaptainAssignment(id, userId);
    if (!assignment) {
      throw new AppError('Bạn không có quyền cập nhật tàu này', 403);
    }

    // Captain CANNOT update technical fields (same as fleet_owner)
    const restrictedFields = [
      'lengthMeters',
      'grossTonnage',
      'enginePowerHp',
      'buildYear',
      'registrationPort',
      'imoNumber',
      'vmsDeviceId',
      'vesselCode',
      'registrationNumber',
      'ownerId', // Captain cannot change owner
    ];

    const attemptedRestrictedUpdates = restrictedFields.filter(
      field => (payload as any)[field] !== undefined
    );

    if (attemptedRestrictedUpdates.length > 0) {
      throw new AppError(
        `Thuyền trưởng không được phép cập nhật các trường kỹ thuật: ${attemptedRestrictedUpdates.join(', ')}`,
        403
      );
    }
  }

  const updatedVessel = await repo.update(id, payload);
  return updatedVessel;
};

export const deleteVessel = async (id: string) => {
  const repo = createVesselRepository();
  
  // Check if vessel exists
  const existingVessel = await repo.findById(id);
  if (!existingVessel) {
    throw new AppError('Không tìm thấy tàu', 404);
  }

  await repo.softDelete(id);
  return { message: 'Xóa tàu thành công' };
};

export const lookupVesselByCode = async (code: string) => {
  const vesselRepo = createVesselRepository();
  const tripRepo = createTripRepository();

  const vessel = await vesselRepo.findByVesselCode(code);
  if (!vessel) {
    throw new AppError(`Không tìm thấy tàu với mã ${code}`, 404);
  }

  // Get the latest trip for this vessel
  const trips = await tripRepo.findAll({
    vesselId: vessel.id,
    limit: 1,
  });

  return {
    vessel,
    latestTrip: trips.length > 0 ? trips[0] : null,
  };
};
