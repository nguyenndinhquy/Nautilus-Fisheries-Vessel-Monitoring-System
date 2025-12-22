import { DeviceStatus } from '@prisma/client';
import * as trackingRepo from './tracking.repository';
import AppError from '../../../core/errors/AppError';
import prisma from '../../../core/config/db.config';
import * as violationService from '../../violations/violation.service';
import * as geospatialService from '../../../services/geospatial.service';
import * as alertService from '../../alerts/alert.service';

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

  // ========== FL4: Boundary Violation Monitoring ==========
  try {
    await checkBoundaryViolation(
      data.vesselId,
      data.latitude,
      data.longitude,
      data.tripId
    );
  } catch (err) {
    console.error('FL4 boundary check error:', err);
  }

  // ========== FL5: Weather/Storm Alert ==========
  try {
    await checkWeatherAlerts(
      data.vesselId,
      data.latitude,
      data.longitude,
      data.tripId
    );
  } catch (err) {
    console.error('FL5 weather check error:', err);
  }

  return vmsData;
}

/**
 * FL4: Check boundary violations (2-level system with anti-spam)
 */
async function checkBoundaryViolation(
  vesselId: string,
  latitude: number,
  longitude: number,
  tripId?: string
) {
  const isInAllowedZone = await geospatialService.isWithinAllowedZones(latitude, longitude);
  const activeViolation = await geospatialService.getActiveViolation(vesselId);

  // Case 1: Vessel OUTSIDE allowed zone
  if (!isInAllowedZone) {
    if (!activeViolation) {
      // LEVEL 1: First violation → Create + Send warning (once)
      const violation = await violationService.createOutOfBoundsViolation(
        vesselId,
        latitude,
        longitude,
        tripId
      );

      await alertService.sendBoundaryWarning(
        vesselId,
        tripId,
        violation.id,
        'Vùng cho phép'
      );
    } else {
      // LEVEL 2: Ongoing violation → Check duration
      const durationMinutes =
        (Date.now() - new Date(activeViolation.violationTime).getTime()) / (1000 * 60);

      // Escalate to CRITICAL (only once when crossing 30min threshold)
      if (durationMinutes > 30 && activeViolation.severity !== 'critical') {
        await violationService.escalateViolationSeverity(activeViolation.id);

        // Send critical alert (will auto-throttle if sent recently)
        await alertService.sendCriticalAlert(
          vesselId,
          tripId,
          activeViolation.id,
          Math.floor(durationMinutes)
        );
      }
      // If already critical, try to send reminder (auto-throttled to 6h)
      else if (activeViolation.severity === 'critical') {
        await alertService.sendCriticalAlert(
          vesselId,
          tripId,
          activeViolation.id,
          Math.floor(durationMinutes)
        );
      }
    }
  }
  // Case 2: Vessel BACK IN allowed zone (Recovery)
  else if (activeViolation) {
    await violationService.closeViolation(activeViolation.id);
  }
}

/**
 * FL5: Check weather/storm alerts (anti-spam: 1h interval)
 */
async function checkWeatherAlerts(
  vesselId: string,
  latitude: number,
  longitude: number,
  tripId?: string
) {
  const stormZones = await geospatialService.checkStormZones(latitude, longitude);

  for (const zone of stormZones) {
    // sendWeatherAlert will auto-throttle (1h interval)
    await alertService.sendWeatherAlert(
      vesselId,
      tripId,
      zone.zone_name,
      zone.regulations
    );
  }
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
 * Get all vessels' current positions
 */
export async function getAllCurrentPositions() {
  return trackingRepo.getAllCurrentPositions();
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
