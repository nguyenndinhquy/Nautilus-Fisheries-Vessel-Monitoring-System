import { createCaptainRepository } from './captain.repository';
import { createAuthRepository } from '../../auth/auth.repository.revised';
import { createVesselRepository } from '../management/management.repository';
import { AssignCaptainBody, DeactivateCaptainBody } from './captain.validation';
import AppError from '../../../core/errors/AppError';
import prisma from '../../../core/config/db.config';

export const assignCaptain = async (
  vesselId: string,
  payload: AssignCaptainBody,
  assignedBy: string,
  userRole: string,
) => {
  return await prisma.$transaction(async (tx) => {
    const captainRepo = createCaptainRepository(tx);
    const userRepo = createAuthRepository(tx);
    const vesselRepo = createVesselRepository(tx);

    // Verify vessel exists
    const vessel = await vesselRepo.findById(vesselId);
    if (!vessel) {
      throw new AppError('Không tìm thấy tàu', 404);
    }

    // Authorization: captain can only assign to vessels they own or are assigned to
    if (userRole === 'captain') {
      const isAssigned = await captainRepo.findActiveCaptain(vesselId);
      if (!isAssigned || isAssigned.captainId !== assignedBy) {
        throw new AppError('Bạn không có quyền phân công thuyền trưởng cho tàu này', 403);
      }
    } else if (userRole === 'fleet_owner') {
      // Fleet owner can only assign to their own vessels
      if (vessel.ownerId !== assignedBy) {
        throw new AppError('Bạn không có quyền phân công thuyền trưởng cho tàu này', 403);
      }
    }

    // Verify captain user exists and has captain role
    const captain = await userRepo.findUserById(payload.captainId);
    if (!captain) {
      throw new AppError('Không tìm thấy thuyền trưởng', 404);
    }
    if (captain.role !== 'captain') {
      throw new AppError('Người dùng này không có vai trò thuyền trưởng', 400);
    }

    // Check if vessel already has active captain
    const existingCaptain = await captainRepo.findActiveCaptain(vesselId);
    if (existingCaptain) {
      // Auto-deactivate existing captain
      await captainRepo.deactivateAllForVessel(vesselId, new Date());
    }

    // Create new assignment
    const assignment = await captainRepo.assignCaptain({
      vesselId,
      captainId: payload.captainId,
      joinDate: payload.joinDate,
      notes: payload.notes,
      assignedBy,
      isActive: true,
    });

    return assignment;
  });
};

export const getActiveCaptain = async (vesselId: string, userId?: string, userRole?: string) => {
  const repo = createCaptainRepository();
  const vesselRepo = createVesselRepository();

  // Verify vessel exists
  const vessel = await vesselRepo.findById(vesselId);
  if (!vessel) {
    throw new AppError('Không tìm thấy tàu', 404);
  }

  // Authorization: captain can only view vessels they are assigned to
  if (userRole === 'captain' && userId) {
    const assignment = await repo.findActiveCaptain(vesselId);
    if (!assignment || assignment.captainId !== userId) {
      throw new AppError('Bạn không có quyền xem thông tin thuyền trưởng của tàu này', 403);
    }
    return assignment;
  } else if (userRole === 'fleet_owner' && userId) {
    // Fleet owner can only view their own vessels
    if (vessel.ownerId !== userId) {
      throw new AppError('Bạn không có quyền xem thông tin thuyền trưởng của tàu này', 403);
    }
  }

  const assignment = await repo.findActiveCaptain(vesselId);
  return assignment;
};

export const getAssignmentHistory = async (vesselId: string, userId?: string, userRole?: string) => {
  const repo = createCaptainRepository();
  const vesselRepo = createVesselRepository();

  // Verify vessel exists
  const vessel = await vesselRepo.findById(vesselId);
  if (!vessel) {
    throw new AppError('Không tìm thấy tàu', 404);
  }

  // Authorization: captain can only view vessels they are assigned to
  if (userRole === 'captain' && userId) {
    const assignment = await repo.findActiveCaptain(vesselId);
    if (!assignment || assignment.captainId !== userId) {
      throw new AppError('Bạn không có quyền xem lịch sử phân công của tàu này', 403);
    }
  } else if (userRole === 'fleet_owner' && userId) {
    // Fleet owner can only view their own vessels
    if (vessel.ownerId !== userId) {
      throw new AppError('Bạn không có quyền xem lịch sử phân công của tàu này', 403);
    }
  }

  const history = await repo.getAssignmentHistory(vesselId);
  return history;
};

export const deactivateCaptain = async (
  vesselId: string,
  assignmentId: string,
  payload: DeactivateCaptainBody,
  userId?: string,
  userRole?: string,
) => {
  const repo = createCaptainRepository();

  // Verify assignment exists and belongs to vessel
  const assignment = await repo.findById(assignmentId);
  if (!assignment) {
    throw new AppError('Không tìm thấy phân công', 404);
  }
  if (assignment.vesselId !== vesselId) {
    throw new AppError('Phân công không thuộc tàu này', 400);
  }
  if (!assignment.isActive) {
    throw new AppError('Phân công này đã kết thúc', 400);
  }

  // Authorization: captain can only deactivate on vessels they are assigned to
  if (userRole === 'captain' && userId) {
    if (assignment.captainId !== userId) {
      throw new AppError('Bạn không có quyền hủy phân công thuyền trưởng của tàu này', 403);
    }
  } else if (userRole === 'fleet_owner' && userId) {
    // Fleet owner can only deactivate on their own vessels
    const vesselRepo = createVesselRepository();
    const vessel = await vesselRepo.findById(vesselId);
    if (vessel && vessel.ownerId !== userId) {
      throw new AppError('Bạn không có quyền hủy phân công thuyền trưởng của tàu này', 403);
    }
  }

  const leaveDate = payload.leaveDate || new Date();
  const updated = await repo.deactivate(assignmentId, leaveDate);

  return updated;
};

export const getMyVessels = async (captainId: string) => {
  const repo = createCaptainRepository();
  const vessels = await repo.findVesselsForCaptain(captainId, true);
  return vessels;
};
