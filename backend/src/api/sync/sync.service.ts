import prisma from '../../core/config/db.config';
import { Prisma, SyncStatus } from '@prisma/client';
import { SyncPushPayload, FishingLogSync, VMSPositionSync } from './sync.validation';
import AppError from '../../core/errors/AppError';

/**
 * Create PostGIS POINT geometry in WKT format
 * @param latitude - Latitude coordinate
 * @param longitude - Longitude coordinate
 * @returns WKT string: "POINT(longitude latitude)"
 */
function createPointWKT(latitude: number, longitude: number): string {
  return `POINT(${longitude} ${latitude})`;
}

/**
 * Verify that user has access to the vessel (Owner or Assigned Captain)
 * @param userId - User ID from JWT token
 * @param vesselId - Vessel ID from sync payload
 * @throws AppError if user doesn't have access
 */
async function verifyVesselAccess(userId: string, vesselId: string): Promise<void> {
  const vessel = await prisma.vessel.findUnique({
    where: { id: vesselId },
    include: {
      captainAssignments: {
        where: {
          captainId: userId,
          isActive: true,
        },
      },
    },
  });

  if (!vessel) {
    throw new AppError('Vessel not found', 404);
  }

  // Check if user is owner or assigned captain
  const isOwner = vessel.ownerId === userId;
  const isCaptain = vessel.captainAssignments.length > 0;

  if (!isOwner && !isCaptain) {
    throw new AppError('You do not have permission to sync data for this vessel', 403);
  }
}

/**
 * Process fishing logs within transaction
 * @param fishingLogs - Array of fishing log sync entries
 * @param userId - User ID for createdBy field
 * @param vesselId - Vessel ID for validation
 */
async function processFishingLogs(
  fishingLogs: FishingLogSync[],
  userId: string,
  vesselId: string
): Promise<number> {
  let processedCount = 0;

  for (const log of fishingLogs) {
    if (log.action === 'DELETE') {
      // Delete fishing log
      await prisma.fishingLog.deleteMany({
        where: {
          id: log.id,
          trip: {
            vesselId: vesselId,
          },
        },
      });
      processedCount++;
    } else {
      // UPSERT fishing log
      const geomWKT = createPointWKT(log.latitude, log.longitude);

      // First, upsert the fishing log without geom
      await prisma.fishingLog.upsert({
        where: { id: log.id },
        create: {
          id: log.id,
          tripId: log.tripId,
          logTime: new Date(log.logTime),
          latitude: log.latitude,
          longitude: log.longitude,
          gpsAccuracyMeters: log.gpsAccuracyMeters,
          speciesCode: log.speciesCode,
          catchWeightKg: log.catchWeightKg,
          fishingMethod: log.fishingMethod,
          depthMeters: log.depthMeters,
          waterTemperatureC: log.waterTemperatureC,
          photoUrl: log.photoUrl,
          notes: log.notes,
          clientTimestamp: log.clientTimestamp ? new Date(log.clientTimestamp) : undefined,
          createdBy: userId,
        },
        update: {
          logTime: new Date(log.logTime),
          latitude: log.latitude,
          longitude: log.longitude,
          gpsAccuracyMeters: log.gpsAccuracyMeters,
          speciesCode: log.speciesCode,
          catchWeightKg: log.catchWeightKg,
          fishingMethod: log.fishingMethod,
          depthMeters: log.depthMeters,
          waterTemperatureC: log.waterTemperatureC,
          photoUrl: log.photoUrl,
          notes: log.notes,
          clientTimestamp: log.clientTimestamp ? new Date(log.clientTimestamp) : undefined,
        },
      });

      // Update geom using raw SQL (PostGIS)
      await prisma.$executeRaw`
        UPDATE fishing_logs 
        SET geom = ST_GeomFromText(${geomWKT}, 4326)
        WHERE id = ${log.id}::uuid
      `;

      processedCount++;
    }
  }

  return processedCount;
}

/**
 * Process VMS positions within transaction
 * @param vmsPositions - Array of VMS position sync entries
 * @param vesselId - Vessel ID
 * @param tripId - Optional trip ID (if vessel is on active trip)
 */
async function processVMSPositions(
  vmsPositions: VMSPositionSync[],
  vesselId: string,
  tripId?: string
): Promise<number> {
  if (vmsPositions.length === 0) {
    return 0;
  }

  // Create VMS positions without geom first
  const vmsData = vmsPositions.map((pos) => ({
    vesselId: vesselId,
    tripId: tripId,
    timestamp: new Date(pos.timestamp),
    latitude: pos.latitude,
    longitude: pos.longitude,
    gpsAccuracyMeters: pos.gpsAccuracyMeters,
    speedKnots: pos.speedKnots,
    headingDegrees: pos.headingDegrees,
    signalQuality: pos.signalQuality,
  }));

  // Bulk create VMS positions
  await prisma.vMSData.createMany({
    data: vmsData,
    skipDuplicates: true, // Skip if timestamp already exists
  });

  // Update geom for all newly created positions using raw SQL
  // We update based on vesselId and timestamp range
  const timestamps = vmsPositions.map((pos) => new Date(pos.timestamp));
  const minTimestamp = new Date(Math.min(...timestamps.map((t) => t.getTime())));
  const maxTimestamp = new Date(Math.max(...timestamps.map((t) => t.getTime())));

  await prisma.$executeRaw`
    UPDATE vms_data 
    SET geom = ST_GeomFromText(
      'POINT(' || longitude || ' ' || latitude || ')', 
      4326
    )
    WHERE vessel_id = ${vesselId}::uuid
      AND timestamp >= ${minTimestamp}
      AND timestamp <= ${maxTimestamp}
      AND geom IS NULL
  `;

  return vmsPositions.length;
}

/**
 * Main sync processing function
 * @param userId - User ID from JWT token
 * @param payload - Sync payload from mobile app
 * @returns Sync log ID and processing statistics
 */
export async function processSyncPush(userId: string, payload: SyncPushPayload) {
  const startTime = Date.now();

  // Verify vessel access before starting
  await verifyVesselAccess(userId, payload.vesselId);

  // Get active trip for this vessel (if any)
  const activeTrip = await prisma.trip.findFirst({
    where: {
      vesselId: payload.vesselId,
      tripStatus: 'in_progress',
    },
  });

  // Create initial sync log with status 'failed' (will update on success)
  const syncLog = await prisma.syncLog.create({
    data: {
      userId: userId,
      vesselId: payload.vesselId,
      status: SyncStatus.failed, // Default to failed, update on success
      lastSyncTime: payload.lastSyncTime ? new Date(payload.lastSyncTime) : null,
      deviceInfo: payload.deviceInfo,
      appVersion: payload.appVersion,
    },
  });

  try {
    // Process all data in a single transaction
    const result = await prisma.$transaction(async (tx) => {
      let fishingLogsCount = 0;
      let vmsPositionsCount = 0;

      // Process fishing logs
      if (payload.data.fishingLogs && payload.data.fishingLogs.length > 0) {
        fishingLogsCount = await processFishingLogs(
          payload.data.fishingLogs,
          userId,
          payload.vesselId
        );
      }

      // Process VMS positions
      if (payload.data.vmsPositions && payload.data.vmsPositions.length > 0) {
        vmsPositionsCount = await processVMSPositions(
          payload.data.vmsPositions,
          payload.vesselId,
          activeTrip?.id
        );
      }

      return {
        fishingLogsCount,
        vmsPositionsCount,
        totalRecords: fishingLogsCount + vmsPositionsCount,
      };
    });

    // Update sync log with success
    const completedAt = new Date();
    await prisma.syncLog.update({
      where: { id: syncLog.id },
      data: {
        status: SyncStatus.success,
        completedAt: completedAt,
        recordsProcessed: result.totalRecords,
        fishingLogsCount: result.fishingLogsCount,
        vmsPositionsCount: result.vmsPositionsCount,
      },
    });

    return {
      syncLogId: syncLog.id,
      ...result,
      duration: Date.now() - startTime,
    };
  } catch (error) {
    // Update sync log with failure
    const errorMessage = error instanceof Error ? error.message : 'Unknown error occurred';

    await prisma.syncLog.update({
      where: { id: syncLog.id },
      data: {
        status: SyncStatus.failed,
        completedAt: new Date(),
        errorMessage: errorMessage,
      },
    });

    // Re-throw the error
    throw error;
  }
}

/**
 * Get sync history for a vessel
 * @param vesselId - Vessel ID
 * @param userId - User ID for authorization
 * @param limit - Number of records to return
 */
export async function getSyncHistory(vesselId: string, userId: string, limit: number = 20) {
  // Verify access
  await verifyVesselAccess(userId, vesselId);

  return await prisma.syncLog.findMany({
    where: { vesselId },
    orderBy: { startedAt: 'desc' },
    take: limit,
    select: {
      id: true,
      startedAt: true,
      completedAt: true,
      status: true,
      recordsProcessed: true,
      fishingLogsCount: true,
      vmsPositionsCount: true,
      errorMessage: true,
      appVersion: true,
    },
  });
}
