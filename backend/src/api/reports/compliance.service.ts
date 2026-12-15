import prisma from '../../core/config/db.config';
import { ComplianceStatus } from '@prisma/client';
import AppError from '../../core/errors/AppError';
import { logInfo } from '../../core/utils/logger.util';

/**
 * Calculate boundary compliance rate
 * Formula: ((TotalTrips - TripsWithViolations) / TotalTrips) * 100
 */
async function calculateBoundaryCompliance(
  vesselId: string,
  startDate: Date,
  endDate: Date
): Promise<number> {
  // Count total trips in period
  const totalTrips = await prisma.trip.count({
    where: {
      vesselId,
      departureTime: {
        gte: startDate,
        lte: endDate,
      },
    },
  });

  // Handle edge case: no trips
  if (totalTrips === 0) {
    return 100; // No trips = no violations = 100% compliance
  }

  // Count trips with boundary violations
  const tripsWithViolations = await prisma.trip.count({
    where: {
      vesselId,
      departureTime: {
        gte: startDate,
        lte: endDate,
      },
      boundaryViolations: {
        some: {},
      },
    },
  });

  return ((totalTrips - tripsWithViolations) / totalTrips) * 100;
}

/**
 * Calculate logbook compliance rate
 * Formula: (TripsWithLogs / TotalTrips) * 100
 */
async function calculateLogbookCompliance(
  vesselId: string,
  startDate: Date,
  endDate: Date
): Promise<number> {
  // Count total trips in period
  const totalTrips = await prisma.trip.count({
    where: {
      vesselId,
      departureTime: {
        gte: startDate,
        lte: endDate,
      },
    },
  });

  // Handle edge case: no trips
  if (totalTrips === 0) {
    return 100; // No trips = 100% compliance
  }

  // Count trips with at least one fishing log
  const tripsWithLogs = await prisma.trip.count({
    where: {
      vesselId,
      departureTime: {
        gte: startDate,
        lte: endDate,
      },
      fishingLogs: {
        some: {},
      },
    },
  });

  return (tripsWithLogs / totalTrips) * 100;
}

/**
 * Calculate VMS uptime rate
 * Simple binary check: has VMS data = 100%, no data = 0%
 */
async function calculateVMSUptime(
  vesselId: string,
  startDate: Date,
  endDate: Date
): Promise<number> {
  const vmsDataCount = await prisma.vMSData.count({
    where: {
      vesselId,
      timestamp: {
        gte: startDate,
        lte: endDate,
      },
    },
  });

  return vmsDataCount > 0 ? 100 : 0;
}

/**
 * Determine compliance status based on overall score
 */
function determineComplianceStatus(overallScore: number): ComplianceStatus {
  if (overallScore >= 80) return 'compliant';
  if (overallScore >= 60) return 'warning';
  return 'non_compliant';
}

/**
 * Verify user has access to vessel (Owner, Captain, Admin, or Government)
 */
async function verifyVesselAccess(userId: string, vesselId: string): Promise<void> {
  const user = await prisma.user.findUnique({
    where: { id: userId },
  });

  if (!user) {
    throw new AppError('User not found', 404);
  }

  // Admin and Government can access all vessels
  if (user.role === 'admin' || user.role === 'government') {
    return;
  }

  // Check if user is owner or assigned captain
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

  const isOwner = vessel.ownerId === userId;
  const isCaptain = vessel.captainAssignments.length > 0;

  if (!isOwner && !isCaptain) {
    throw new AppError('You do not have permission to access this vessel', 403);
  }
}

/**
 * Generate compliance report for a vessel
 */
export async function generateComplianceReport(
  userId: string,
  vesselId: string,
  reportPeriodStart: string,
  reportPeriodEnd: string
) {
  const startDate = new Date(reportPeriodStart);
  const endDate = new Date(reportPeriodEnd);

  // Verify vessel exists
  const vessel = await prisma.vessel.findUnique({
    where: { id: vesselId },
  });

  if (!vessel) {
    throw new AppError('Vessel not found', 404);
  }

  logInfo(`Generating compliance report for vessel ${vesselId}`, {
    userId,
    vesselId,
    startDate,
    endDate,
  });

  // Calculate all compliance metrics
  const [boundaryRate, logbookRate, vmsRate] = await Promise.all([
    calculateBoundaryCompliance(vesselId, startDate, endDate),
    calculateLogbookCompliance(vesselId, startDate, endDate),
    calculateVMSUptime(vesselId, startDate, endDate),
  ]);

  // Calculate weighted overall score
  // Boundary: 40%, Logbook: 30%, VMS: 30%
  const overallScore = boundaryRate * 0.4 + logbookRate * 0.3 + vmsRate * 0.3;

  // Determine compliance status
  const status = determineComplianceStatus(overallScore);

  // Get trip and violation statistics
  const totalTrips = await prisma.trip.count({
    where: {
      vesselId,
      departureTime: {
        gte: startDate,
        lte: endDate,
      },
    },
  });

  const totalViolations = await prisma.boundaryViolation.count({
    where: {
      vesselId,
      violationTime: {
        gte: startDate,
        lte: endDate,
      },
    },
  });

  // Create compliance report
  const report = await prisma.complianceReport.create({
    data: {
      vesselId,
      reportPeriodStart: startDate,
      reportPeriodEnd: endDate,
      totalTrips,
      totalViolations,
      logbookComplianceRate: logbookRate,
      vmsUptimeRate: vmsRate,
      boundaryComplianceRate: boundaryRate,
      overallScore,
      status,
      generatedBy: userId,
    },
    include: {
      vessel: {
        select: {
          vesselCode: true,
          vesselName: true,
        },
      },
    },
  });

  logInfo(`Compliance report generated successfully`, {
    reportId: report.id,
    vesselId,
    overallScore,
    status,
  });

  return report;
}

/**
 * Get latest compliance summary for a vessel
 */
export async function getLatestComplianceSummary(vesselId: string, userId: string) {
  // Verify user has access to this vessel
  await verifyVesselAccess(userId, vesselId);

  // Get latest compliance report
  const report = await prisma.complianceReport.findFirst({
    where: { vesselId },
    orderBy: { generatedAt: 'desc' },
    include: {
      vessel: {
        select: {
          vesselCode: true,
          vesselName: true,
        },
      },
    },
  });

  return report;
}
