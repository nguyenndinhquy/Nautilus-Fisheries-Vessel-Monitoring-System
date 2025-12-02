import { DeviceStatus } from '@prisma/client';
import * as trackingRepo from './tracking.repository';
import AppError from '../../../core/errors/AppError';
import prisma from '../../../core/config/db.config';
import * as violationService from '../../violations/violation.service';

interface SaveVMSDataInput {
  vesselId: string;
  latitude: number;
  longitude: number;
  timestamp: string;
  tripId?: string;
  gpsAccuracyMeters?: number;
  speedKnots?: number;
  headingDegrees?: number;
  signalQuality?: number;
  deviceStatus?: DeviceStatus;
}

/**
 * Save VMS data point
 */
export async function saveVMSData(data: SaveVMSDataInput) {
  // Verify vessel exists
  const vessel = await prisma.vessel.findUnique({
    where: { id: data.vesselId },
  });

  if (!vessel) {
    throw new AppError('Không tìm thấy tàu', 404);
  }

  // Verify trip exists if tripId provided
  if (data.tripId) {
    const trip = await prisma.trip.findUnique({
      where: { id: data.tripId },
    });

    if (!trip) {
      throw new AppError('Không tìm thấy chuyến đi', 404);
    }

    if (trip.vesselId !== data.vesselId) {
      throw new AppError('Chuyến đi không thuộc về tàu này', 400);
    }
  }

  const vmsData = await trackingRepo.saveVMSData({
    vesselId: data.vesselId,
    latitude: data.latitude,
    longitude: data.longitude,
    timestamp: new Date(data.timestamp),
    tripId: data.tripId,
    gpsAccuracyMeters: data.gpsAccuracyMeters,
    speedKnots: data.speedKnots,
    headingDegrees: data.headingDegrees,
    signalQuality: data.signalQuality,
    deviceStatus: data.deviceStatus || 'online',
  });

  // Automatically detect boundary violations
  try {
    await violationService.detectViolation(
      data.vesselId,
      data.latitude,
      data.longitude,
      data.tripId
    );
  } catch (err) {
    // Log error but don't fail VMS data saving
    console.error('Violation detection error:', err);
  }

  return vmsData;
}

/**
 * Get vessel current position
 */
export async function getCurrentPosition(vesselId: string) {
  const currentPosition = await trackingRepo.getCurrentPosition(vesselId);

  if (!currentPosition) {
    throw new AppError('Không tìm thấy dữ liệu vị trí của tàu', 404);
  }

  return currentPosition;
}

/**
 * Get vessel track history
 */
export async function getTrackHistory(
  vesselId: string,
  startTime?: string,
  endTime?: string,
  limit?: number,
  offset?: number
) {
  // Verify vessel exists
  const vessel = await prisma.vessel.findUnique({
    where: { id: vesselId },
  });

  if (!vessel) {
    throw new AppError('Không tìm thấy tàu', 404);
  }

  const result = await trackingRepo.getTrackHistory({
    vesselId,
    startTime: startTime ? new Date(startTime) : undefined,
    endTime: endTime ? new Date(endTime) : undefined,
    limit: limit || 100,
    offset: offset || 0,
  });

  return result;
}
