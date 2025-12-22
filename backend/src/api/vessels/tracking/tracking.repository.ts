import prisma from '../../../core/config/db.config';
import { DeviceStatus } from '@prisma/client';

interface SaveVMSDataParams {
  vesselId: string;
  latitude: number;
  longitude: number;
  timestamp: Date;
  tripId?: string;
  gpsAccuracyMeters?: number;
  speedKnots?: number;
  headingDegrees?: number;
  signalQuality?: number;
  deviceStatus?: DeviceStatus;
}

interface TrackHistoryParams {
  vesselId: string;
  startTime?: Date;
  endTime?: Date;
  limit?: number;
  offset?: number;
}

/**
 * Save VMS data point with PostGIS geometry
 */
export async function saveVMSData(params: SaveVMSDataParams) {
  const { vesselId, latitude, longitude, timestamp, ...otherData } = params;

  // Create WKT (Well-Known Text) format for PostGIS: POINT(longitude latitude)
  const geomWKT = `POINT(${longitude} ${latitude})`;

  return prisma.vMSData.create({
    data: {
      vesselId,
      latitude,
      longitude,
      geom: geomWKT,
      timestamp,
      ...otherData,
    },
  });
}

/**
 * Get vessel current position (latest VMS data)
 */
export async function getCurrentPosition(vesselId: string) {
  return prisma.vMSData.findFirst({
    where: {
      vesselId,
    },
    orderBy: {
      timestamp: 'desc',
    },
    include: {
      vessel: {
        select: {
          vesselCode: true,
          vesselName: true,
          status: true,
        },
      },
      trip: {
        select: {
          tripCode: true,
          tripStatus: true,
        },
      },
    },
  });
}

/**
 * Get all vessels' current positions (latest VMS data for each vessel)
 */
export async function getAllCurrentPositions() {
  // Get all vessels
  const vessels = await prisma.vessel.findMany({
    where: {
      deletedAt: null, // Only active vessels
    },
    select: {
      id: true,
    },
  });

  // Get latest VMS data for each vessel
  const positions = await Promise.all(
    vessels.map(async (vessel) => {
      return prisma.vMSData.findFirst({
        where: {
          vesselId: vessel.id,
        },
        orderBy: {
          timestamp: 'desc',
        },
        include: {
          vessel: {
            select: {
              vesselCode: true,
              vesselName: true,
              vesselType: true,
              status: true,
            },
          },
          trip: {
            select: {
              tripCode: true,
              tripStatus: true,
            },
          },
        },
      });
    })
  );

  // Filter out nulls (vessels with no VMS data)
  return positions.filter((p) => p !== null);
}

/**
 * Get vessel track history with time filters and pagination
 */
export async function getTrackHistory(params: TrackHistoryParams) {
  const { vesselId, startTime, endTime, limit = 100, offset = 0 } = params;

  const where: any = {
    vesselId,
  };

  if (startTime || endTime) {
    where.timestamp = {};
    if (startTime) where.timestamp.gte = startTime;
    if (endTime) where.timestamp.lte = endTime;
  }

  const [items, total] = await Promise.all([
    prisma.vMSData.findMany({
      where,
      orderBy: {
        timestamp: 'desc',
      },
      skip: offset,
      take: limit,
      select: {
        id: true,
        latitude: true,
        longitude: true,
        timestamp: true,
        speedKnots: true,
        headingDegrees: true,
        gpsAccuracyMeters: true,
        deviceStatus: true,
        signalQuality: true,
      },
    }),
    prisma.vMSData.count({ where }),
  ]);

  return {
    items,
    total,
    limit,
    offset,
  };
}

/**
 * Get VMS data within a time range (for analytics)
 */
export async function getVMSDataByTimeRange(
  vesselId: string,
  startTime: Date,
  endTime: Date
) {
  return prisma.vMSData.findMany({
    where: {
      vesselId,
      timestamp: {
        gte: startTime,
        lte: endTime,
      },
    },
    orderBy: {
      timestamp: 'asc',
    },
  });
}

/**
 * Get last VMS data timestamp for device status check
 */
export async function getLastVMSTimestamp(vesselId: string): Promise<Date | null> {
  const result = await prisma.vMSData.findFirst({
    where: { vesselId },
    orderBy: { timestamp: 'desc' },
    select: { timestamp: true },
  });

  return result?.timestamp || null;
}
