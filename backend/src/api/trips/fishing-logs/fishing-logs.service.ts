import { createFishingLogRepository } from './fishing-logs.repository';
import {
  CreateFishingLogBody,
  UpdateFishingLogBody,
  GetFishingLogsQuery,
  GetCatchReportQuery,
} from './fishing-logs.validation';
import AppError from '../../../core/errors/AppError';
import prisma from '../../../core/config/db.config';
import crypto from 'crypto';
import { isCaptainOfVessel } from '../../../core/middlewares/captain-auth.middleware';

/**
 * Create fishing log
 */
export async function createFishingLog(data: CreateFishingLogBody, createdBy: string, userRole: string) {
  const repo = createFishingLogRepository();

  // Verify trip exists and is in_progress
  const trip = await prisma.trip.findUnique({
    where: { id: data.tripId },
    include: { vessel: true },
  });

  if (!trip) {
    throw new AppError('Không tìm thấy chuyến đi', 404);
  }

  if (trip.tripStatus !== 'in_progress') {
    throw new AppError('Chỉ có thể ghi nhật ký cho chuyến đi đang diễn ra', 400);
  }

  // Validate logTime is not before trip departure
  const logTime = new Date(data.logTime);
  const departureTime = new Date(trip.departureTime);
  
  if (logTime < departureTime) {
    throw new AppError(
      `Thời gian ghi nhật ký (${logTime.toISOString()}) không thể trước thời gian xuất bến (${departureTime.toISOString()})`,
      400
    );
  }

  // Captain authorization check (Admin/Government bypass)
  if (!['admin', 'government'].includes(userRole)) {
    const isCaptain = await isCaptainOfVessel(createdBy, trip.vesselId);
    if (!isCaptain) {
      throw new AppError('Chỉ thuyền trưởng được gán cho tàu mới có thể tạo nhật ký đánh bắt', 403);
    }
  }

  // Verify species exists (REQUIRED field)
  if (!data.speciesCode) {
    throw new AppError('Mã loài cá là bắt buộc', 400);
  }

  const species = await prisma.species.findUnique({
    where: { code: data.speciesCode },
  });

  if (!species) {
    throw new AppError(`Không tìm thấy loài cá với mã "${data.speciesCode}"`, 404);
  }

  const fishingLog = await repo.create({
    id: crypto.randomUUID(),
    tripId: data.tripId,
    logTime: new Date(data.logTime),
    latitude: data.latitude,
    longitude: data.longitude,
    gpsAccuracyMeters: data.gpsAccuracyMeters,
    speciesCode: data.speciesCode,
    catchWeightKg: data.catchWeightKg,
    fishingMethod: data.fishingMethod,
    depthMeters: data.depthMeters,
    waterTemperatureC: data.waterTemperatureC,
    photoUrl: data.photoUrl,
    notes: data.notes || undefined,
    clientTimestamp: data.clientTimestamp ? new Date(data.clientTimestamp) : undefined,
    createdBy,
  });

  return fishingLog;
}

/**
 * Get fishing log by ID
 */
export async function getFishingLogById(id: string) {
  const repo = createFishingLogRepository();
  const fishingLog = await repo.findById(id);

  if (!fishingLog) {
    throw new AppError('Không tìm thấy nhật ký đánh bắt', 404);
  }

  return fishingLog;
}

/**
 * Get all fishing logs
 */
export async function getAllFishingLogs(query: GetFishingLogsQuery) {
  const repo = createFishingLogRepository();
  const fishingLogs = await repo.findAll(query);
  const total = await repo.count(query);

  return {
    items: fishingLogs,
    total,
    limit: query.limit,
    offset: query.offset,
  };
}

/**
 * Update fishing log
 */
export async function updateFishingLog(id: string, data: UpdateFishingLogBody, userId: string, userRole: string) {
  const repo = createFishingLogRepository();

  // Check if fishing log exists
  const existingLog = await repo.findById(id);
  if (!existingLog) {
    throw new AppError('Không tìm thấy nhật ký đánh bắt', 404);
  }

  // Get trip and vessel info for authorization
  const trip = await prisma.trip.findUnique({
    where: { id: existingLog.trip_id },
    include: { vessel: true },
  });

  if (!trip) {
    throw new AppError('Không tìm thấy chuyến đi', 404);
  }

  // Captain authorization check (Admin/Government bypass)
  if (!['admin', 'government'].includes(userRole)) {
    const isCaptain = await isCaptainOfVessel(userId, trip.vesselId);
    if (!isCaptain) {
      throw new AppError('Chỉ thuyền trưởng được gán cho tàu mới có thể cập nhật nhật ký đánh bắt', 403);
    }
  }

  // Verify species exists if provided
  if (data.speciesCode) {
    const species = await prisma.species.findUnique({
      where: { code: data.speciesCode },
    });

    if (!species) {
      throw new AppError(`Không tìm thấy loài cá với mã ${data.speciesCode}`, 404);
    }
  }

  const updateData: any = {};
  if (data.logTime) updateData.logTime = new Date(data.logTime);
  if (data.latitude !== undefined) updateData.latitude = data.latitude;
  if (data.longitude !== undefined) updateData.longitude = data.longitude;
  if (data.gpsAccuracyMeters !== undefined) updateData.gpsAccuracyMeters = data.gpsAccuracyMeters;
  if (data.speciesCode !== undefined) updateData.speciesCode = data.speciesCode;
  if (data.catchWeightKg !== undefined) updateData.catchWeightKg = data.catchWeightKg;
  if (data.fishingMethod !== undefined) updateData.fishingMethod = data.fishingMethod;
  if (data.depthMeters !== undefined) updateData.depthMeters = data.depthMeters;
  if (data.waterTemperatureC !== undefined) updateData.waterTemperatureC = data.waterTemperatureC;
  if (data.photoUrl !== undefined) updateData.photoUrl = data.photoUrl;
  if (data.notes !== undefined) updateData.notes = data.notes || undefined;

  const updatedLog = await repo.update(id, updateData);
  return updatedLog;
}

/**
 * Delete fishing log
 */
export async function deleteFishingLog(id: string) {
  const repo = createFishingLogRepository();

  const existingLog = await repo.findById(id);
  if (!existingLog) {
    throw new AppError('Không tìm thấy nhật ký đánh bắt', 404);
  }

  await repo.delete(id);
  return { message: 'Xóa nhật ký đánh bắt thành công' };
}

/**
 * Get catch report by trip
 */
export async function getCatchReportByTrip(query: GetCatchReportQuery) {
  const repo = createFishingLogRepository();

  // Verify trip exists
  const trip = await prisma.trip.findUnique({
    where: { id: query.tripId },
  });

  if (!trip) {
    throw new AppError('Không tìm thấy chuyến đi', 404);
  }

  const catchReport = await repo.getCatchReportByTrip(query.tripId);

  // Calculate total catch
  const totalCatchKg = catchReport.reduce(
    (sum: number, item: any) => sum + parseFloat(item.total_catch_kg || 0),
    0
  );

  return {
    tripId: query.tripId,
    totalCatchKg,
    speciesBreakdown: catchReport,
  };
}
