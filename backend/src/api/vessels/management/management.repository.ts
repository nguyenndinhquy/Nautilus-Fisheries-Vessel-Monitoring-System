import prisma from '../../../core/config/db.config';
import { Prisma, PrismaClient, Vessel } from '@prisma/client';

type Tx = Prisma.TransactionClient | PrismaClient;

const client = (tx?: Tx) => tx ?? prisma;

/**
 * Validate UUID format
 */
function isValidUUID(id: string): boolean {
  const uuidRegex = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
  return uuidRegex.test(id);
}

export function createVesselRepository(tx?: Tx) {
  const db = client(tx);

  return {
    // Create
    create(data: Prisma.VesselCreateInput | Prisma.VesselUncheckedCreateInput) {
      return db.vessel.create({ data });
    },

    // Read
    async findById(id: string) {
      // Validate UUID format
      if (!isValidUUID(id)) {
        throw new Error(`Invalid vessel ID format: "${id}". Expected UUID.`);
      }

      const vessel = await db.vessel.findUnique({
        where: { id },
        include: { 
          owner: {
            select: {
              id: true,
              username: true,
              email: true,
              phone: true,
            }
          },
          _count: {
            select: {
              documents: true,
              certificates: true,
            }
          }
        },
      });

      if (!vessel) return null;

      // Get expiring documents count (expiring within 30 days)
      const thirtyDaysFromNow = new Date();
      thirtyDaysFromNow.setDate(thirtyDaysFromNow.getDate() + 30);

      const expiringDocumentsCount = await db.document.count({
        where: {
          vesselId: id,
          expiryDate: {
            lte: thirtyDaysFromNow,
            gte: new Date(),
          },
          status: { not: 'expired' }
        }
      });

      // Get active crew count (crew currently assigned to active trips)
      const activeCrewCount = await db.crewAssignment.count({
        where: {
          trip: {
            vesselId: id,
            tripStatus: { in: ['planned', 'approved', 'in_progress'] },
          },
          leaveDate: null,
        },
      });

      return {
        ...vessel,
        totalDocuments: vessel._count.documents,
        totalCertificates: vessel._count.certificates,
        expiringDocuments: expiringDocumentsCount,
        activeCrew: activeCrewCount,
      };
    },

    findByVesselCode(code: string) {
      return db.vessel.findUnique({
        where: { vesselCode: code },
      });
    },

    findByVmsDeviceId(deviceId: string) {
      return db.vessel.findFirst({
        where: { 
          vmsDeviceId: deviceId,
          deletedAt: null  // Ignore soft-deleted vessels
        },
      });
    },

    findAll(filter?: {
      search?: string;
      ownerId?: string;
      status?: string;
      vesselIds?: string[];
      limit?: number;
      offset?: number;
      sortBy?: string;
      sortOrder?: string;
    }) {
      const where: Prisma.VesselWhereInput = {
        deletedAt: null, // Soft delete check
      };

      if (filter?.search) {
        where.OR = [
          { vesselName: { contains: filter.search, mode: 'insensitive' } },
          { vesselCode: { contains: filter.search, mode: 'insensitive' } },
          { registrationPort: { contains: filter.search, mode: 'insensitive' } },
          // Search by owner's full name (JOIN with User table)
          {
            owner: {
              fullName: { contains: filter.search, mode: 'insensitive' }
            }
          },
        ];
      }

      if (filter?.ownerId) {
        where.ownerId = filter.ownerId;
      }

      if (filter?.status) {
        // Cast string to enum if valid, otherwise ignore or handle error
        // For now assuming valid enum string is passed
        where.status = filter.status as any;
      }

      // Filter by vessel IDs (for captain role)
      if (filter?.vesselIds && filter.vesselIds.length > 0) {
        where.id = { in: filter.vesselIds };
      }

      // Build dynamic orderBy
      const orderByField = filter?.sortBy || 'createdAt';
      const orderByDirection = (filter?.sortOrder || 'desc') as 'asc' | 'desc';
      const orderBy: Prisma.VesselOrderByWithRelationInput = {
        [orderByField]: orderByDirection,
      };

      return db.vessel.findMany({
        where,
        take: filter?.limit || 20,
        skip: filter?.offset || 0,
        orderBy,
        include: {
          owner: {
            select: {
              id: true,
              username: true,
              email: true,
              phone: true,
            },
          },
        },
      });
    },

    count(filter?: { search?: string; ownerId?: string; status?: string; vesselIds?: string[] }) {
      const where: Prisma.VesselWhereInput = {
        deletedAt: null,
      };

      if (filter?.search) {
        where.OR = [
          { vesselName: { contains: filter.search, mode: 'insensitive' } },
          { vesselCode: { contains: filter.search, mode: 'insensitive' } },
          { registrationPort: { contains: filter.search, mode: 'insensitive' } },
          // Search by owner's full name (JOIN with User table)
          {
            owner: {
              fullName: { contains: filter.search, mode: 'insensitive' }
            }
          },
        ];
      }

      if (filter?.ownerId) where.ownerId = filter.ownerId;
      if (filter?.status) where.status = filter.status as any;
      if (filter?.vesselIds && filter.vesselIds.length > 0) {
        where.id = { in: filter.vesselIds };
      }

      return db.vessel.count({ where });
    },

    // Update
    update(id: string, data: Prisma.VesselUpdateInput) {
      return db.vessel.update({
        where: { id },
        data,
      });
    },

    // Delete (Soft delete)
    softDelete(id: string) {
      return db.vessel.update({
        where: { id },
        data: { deletedAt: new Date(), status: 'inactive' },
      });
    },

    // Helper: Find active captain assignment
    findActiveCaptainAssignment(vesselId: string, captainId: string) {
      return db.vesselCaptainAssignment.findFirst({
        where: {
          vesselId,
          captainId,
          isActive: true,
          OR: [
            { leaveDate: null },
            { leaveDate: { gte: new Date() } }
          ]
        }
      });
    },

    // Helper: Find all vessel IDs assigned to a captain
    async findVesselIdsByCaptain(captainId: string): Promise<string[]> {
      const assignments = await db.vesselCaptainAssignment.findMany({
        where: {
          captainId,
          isActive: true,
          OR: [
            { leaveDate: null },
            { leaveDate: { gte: new Date() } }
          ]
        },
        select: { vesselId: true }
      });
      return assignments.map(a => a.vesselId);
    },
  };
}
