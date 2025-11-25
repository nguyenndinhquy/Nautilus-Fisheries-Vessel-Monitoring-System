import * as devicesRepo from './devices.repository';
import AppError from '../../../core/errors/AppError';
import prisma from '../../../core/config/db.config';

/**
 * Register VMS device to vessel
 */
export async function registerDevice(vesselId: string, vmsDeviceId: string) {
  // Verify vessel exists
  const vessel = await prisma.vessel.findUnique({
    where: { id: vesselId },
  });

  if (!vessel) {
    throw new AppError('Không tìm thấy tàu', 404);
  }

  // Check if device ID is already in use by another vessel
  const existingVessel = await prisma.vessel.findFirst({
    where: {
      vmsDeviceId,
      id: { not: vesselId },
      deletedAt: null,
    },
  });

  if (existingVessel) {
    throw new AppError(`Thiết bị VMS ${vmsDeviceId} đã được đăng ký cho tàu ${existingVessel.vesselCode}`, 409);
  }

  const updatedVessel = await devicesRepo.registerDevice(vesselId, vmsDeviceId);
  return updatedVessel;
}

/**
 * Get device status for a vessel
 */
export async function getDeviceStatus(vesselId: string) {
  // Verify vessel exists
  const vessel = await prisma.vessel.findUnique({
    where: { id: vesselId },
  });

  if (!vessel) {
    throw new AppError('Không tìm thấy tàu', 404);
  }

  if (!vessel.vmsDeviceId) {
    throw new AppError('Tàu chưa được đăng ký thiết bị VMS', 400);
  }

  const deviceStatus = await devicesRepo.getDeviceStatus(vesselId);

  // Calculate device health
  const now = new Date();
  const lastSeen = deviceStatus.latestData?.timestamp;
  const minutesSinceLastSeen = lastSeen
    ? Math.floor((now.getTime() - lastSeen.getTime()) / 1000 / 60)
    : null;

  let status: 'online' | 'offline' | 'warning' | 'unknown' = 'unknown';

  if (lastSeen) {
    if (minutesSinceLastSeen! < 10) {
      status = 'online';
    } else if (minutesSinceLastSeen! < 60) {
      status = 'warning';
    } else {
      status = 'offline';
    }
  }

  return {
    ...deviceStatus,
    health: {
      status,
      minutesSinceLastSeen,
      signalQuality: deviceStatus.latestData?.signalQuality,
    },
  };
}

/**
 * Get all offline devices
 */
export async function getOfflineDevices(minutesThreshold: number = 60) {
  const offlineDevices = await devicesRepo.findOfflineDevices(minutesThreshold);
  return offlineDevices;
}

/**
 * Get all VMS devices
 */
export async function getAllVMSDevices() {
  const devices = await devicesRepo.getAllVMSDevices();
  return devices;
}
