import prisma from '../../../core/config/db.config';
import { DeviceStatus } from '@prisma/client';

/**
 * Register VMS device to vessel
 */
export async function registerDevice(vesselId: string, vmsDeviceId: string) {
  return prisma.vessel.update({
    where: { id: vesselId },
    data: { vmsDeviceId },
    select: {
      id: true,
      vesselCode: true,
      vesselName: true,
      vmsDeviceId: true,
      status: true,
    },
  });
}

/**
 * Get device status from latest VMS data
 */
export async function getDeviceStatus(vesselId: string) {
  const latestVMSData = await prisma.vMSData.findFirst({
    where: { vesselId },
    orderBy: { timestamp: 'desc' },
    select: {
      timestamp: true,
      deviceStatus: true,
      signalQuality: true,
      latitude: true,
      longitude: true,
      speedKnots: true,
      headingDegrees: true,
    },
  });

  const vessel = await prisma.vessel.findUnique({
    where: { id: vesselId },
    select: {
      vmsDeviceId: true,
      vesselCode: true,
      vesselName: true,
    },
  });

  return {
    vessel,
    latestData: latestVMSData,
  };
}

/**
 * Find offline devices (no VMS data in last N minutes)
 */
export async function findOfflineDevices(minutesThreshold: number = 60) {
  const thresholdTime = new Date();
  thresholdTime.setMinutes(thresholdTime.getMinutes() - minutesThreshold);

  // Get all vessels with VMS devices
  const vessels = await prisma.vessel.findMany({
    where: {
      vmsDeviceId: { not: null },
      deletedAt: null,
      status: 'active',
    },
    select: {
      id: true,
      vesselCode: true,
      vesselName: true,
      vmsDeviceId: true,
    },
  });

  const offlineDevices = [];

  for (const vessel of vessels) {
    const latestVMSData = await prisma.vMSData.findFirst({
      where: { vesselId: vessel.id },
      orderBy: { timestamp: 'desc' },
      select: {
        timestamp: true,
        deviceStatus: true,
      },
    });

    // Consider offline if no data or data is older than threshold
    const isOffline =
      !latestVMSData ||
      latestVMSData.timestamp < thresholdTime ||
      latestVMSData.deviceStatus === 'offline' ||
      latestVMSData.deviceStatus === 'error';

    if (isOffline) {
      offlineDevices.push({
        vessel,
        lastSeen: latestVMSData?.timestamp || null,
        lastStatus: latestVMSData?.deviceStatus || 'unknown',
      });
    }
  }

  return offlineDevices;
}

/**
 * Get all vessels with VMS devices
 */
export async function getAllVMSDevices() {
  return prisma.vessel.findMany({
    where: {
      vmsDeviceId: { not: null },
      deletedAt: null,
    },
    select: {
      id: true,
      vesselCode: true,
      vesselName: true,
      vmsDeviceId: true,
      status: true,
    },
  });
}
