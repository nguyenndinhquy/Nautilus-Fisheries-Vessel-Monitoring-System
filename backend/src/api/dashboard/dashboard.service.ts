import prisma from '../../core/config/db.config';
import AppError from '../../core/errors/AppError';
import { isCaptainOfVessel } from '../../core/middlewares/captain-auth.middleware';

/**
 * Get dashboard statistics for a vessel
 * Optimized with parallel queries and hybrid response structure
 */
export async function getDashboardStats(vesselId: string, userId: string, userRole: string) {
  // Verify vessel exists and get basic info
  const vessel = await prisma.vessel.findUnique({
    where: { id: vesselId, deletedAt: null },
    select: {
      id: true,
      vesselName: true,
      status: true,
      ownerId: true,
    },
  });

  if (!vessel) {
    throw new AppError('Không tìm thấy tàu', 404);
  }

  // Authorization check
  const isCaptain = await isCaptainOfVessel(userId, vesselId);
  const isOwner = vessel.ownerId === userId;
  const isAdminOrGov = ['admin', 'government'].includes(userRole);

  if (!isCaptain && !isOwner && !isAdminOrGov) {
    throw new AppError('Bạn không có quyền xem thống kê tàu này', 403);
  }

  // Calculate start of current year for catch weight optimization
  const startOfYear = new Date(new Date().getFullYear(), 0, 1);

  // Execute all independent queries in parallel for performance
  const [
    totalTrips,
    currentTrip,
    catchStats,
    pendingNotifications,
    expiringDocuments,
    lastSync,
  ] = await Promise.all([
    // 1. Total trips count
    prisma.trip.count({
      where: {
        vesselId,
        deletedAt: null,
      },
    }),

    // 2. Current active trip (in_progress)
    prisma.trip.findFirst({
      where: {
        vesselId,
        tripStatus: 'in_progress',
        deletedAt: null,
      },
      select: {
        id: true,
        tripCode: true,
        departurePort: true,
        departureTime: true,
        expectedReturnTime: true,
        tripStatus: true,
        approvalStatus: true,
        createdAt: true,
        updatedAt: true,
      },
      orderBy: {
        departureTime: 'desc',
      },
    }),

    // 3. Total catch weight (CURRENT YEAR ONLY for performance)
    prisma.fishingLog.aggregate({
      where: {
        trip: {
          vesselId,
          tripStatus: 'completed',
          deletedAt: null,
        },
        logTime: {
          gte: startOfYear,
        },
      },
      _sum: {
        catchWeightKg: true,
      },
    }),

    // 4. Pending notifications count
    prisma.alert.count({
      where: {
        vesselId,
        isAcknowledged: false,
      },
    }),

    // 5. Expiring documents count (within 30 days)
    prisma.document.count({
      where: {
        vesselId,
        expiryDate: {
          lte: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000), // 30 days from now
          gte: new Date(),
        },
        status: { not: 'expired' },
      },
    }),

    // 6. Last sync time
    prisma.syncLog.findFirst({
      where: {
        vesselId,
        completedAt: { not: null },
      },
      select: {
        completedAt: true,
      },
      orderBy: {
        completedAt: 'desc',
      },
    }),
  ]);

  // Build hybrid flattened/grouped response structure
  return {
    vesselId: vessel.id,
    vesselName: vessel.vesselName || 'Unknown',
    vesselStatus: vessel.status,
    stats: {
      totalTrips,
      totalCatchWeightKg: catchStats._sum?.catchWeightKg || 0,
      pendingNotifications,
      expiringDocuments,
    },
    operationalState: {
      isCompliant: true, // Placeholder - implement compliance logic later
      lastSyncTime: lastSync?.completedAt || null,
      activeTripId: currentTrip?.id || null,
    },
    currentTrip: currentTrip || null,
  };
}
