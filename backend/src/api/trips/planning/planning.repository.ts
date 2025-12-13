import prisma from '../../../core/config/db.config';
import { Prisma, PrismaClient } from '@prisma/client';

type Tx = Prisma.TransactionClient | PrismaClient;

const client = (tx?: Tx) => tx ?? prisma;

/**
 * Validate UUID format
 */
function isValidUUID(id: string): boolean {
  const uuidRegex = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
  return uuidRegex.test(id);
}

export function createTripRepository(tx?: Tx) {
  const db = client(tx);

  return {
    // Create
    create(data: Prisma.TripCreateInput | Prisma.TripUncheckedCreateInput) {
      return db.trip.create({ data });
    },

    // Read
    findById(id: string) {
      // Validate UUID format
      if (!isValidUUID(id)) {
        throw new Error(`Invalid trip ID format: "${id}". Expected UUID.`);
      }

      return db.trip.findUnique({
        where: { id },
        include: {
          vessel: {
            select: {
              id: true,
              vesselCode: true,
              vesselName: true,
              ownerId: true,
            },
          },
          approver: {
            select: {
              id: true,
              username: true,
              email: true,
            },
          },
          crewAssignments: {
            include: {
              crew: {
                select: {
                  id: true,
                  fullName: true,
                  roleOnVessel: true,
                },
              },
            },
          },
        },
      });
    },

    findByTripCode(tripCode: string) {
      return db.trip.findUnique({
        where: { tripCode },
      });
    },

    findAll(filter?: {
      vesselId?: string;
      tripStatus?: string;
      approvalStatus?: string;
      startDate?: string;
      endDate?: string;
      limit?: number;
      offset?: number;
    }) {
      const where: Prisma.TripWhereInput = {
        deletedAt: null, // Soft delete check
      };

      if (filter?.vesselId) {
        where.vesselId = filter.vesselId;
      }

      if (filter?.tripStatus) {
        where.tripStatus = filter.tripStatus as any;
      }

      if (filter?.approvalStatus) {
        where.approvalStatus = filter.approvalStatus as any;
      }

      if (filter?.startDate || filter?.endDate) {
        where.departureTime = {};
        if (filter.startDate) {
          where.departureTime.gte = new Date(filter.startDate);
        }
        if (filter.endDate) {
          where.departureTime.lte = new Date(filter.endDate);
        }
      }

      return db.trip.findMany({
        where,
        take: filter?.limit || 20,
        skip: filter?.offset || 0,
        orderBy: { createdAt: 'desc' },
        include: {
          vessel: {
            select: {
              id: true,
              vesselCode: true,
              vesselName: true,
            },
          },
          approver: {
            select: {
              id: true,
              username: true,
            },
          },
        },
      });
    },

    count(filter?: {
      vesselId?: string;
      tripStatus?: string;
      approvalStatus?: string;
      startDate?: string;
      endDate?: string;
    }) {
      const where: Prisma.TripWhereInput = {
        deletedAt: null,
      };

      if (filter?.vesselId) where.vesselId = filter.vesselId;
      if (filter?.tripStatus) where.tripStatus = filter.tripStatus as any;
      if (filter?.approvalStatus) where.approvalStatus = filter.approvalStatus as any;

      if (filter?.startDate || filter?.endDate) {
        where.departureTime = {};
        if (filter.startDate) {
          where.departureTime.gte = new Date(filter.startDate);
        }
        if (filter.endDate) {
          where.departureTime.lte = new Date(filter.endDate);
        }
      }

      return db.trip.count({ where });
    },

    // Update
    update(id: string, data: Prisma.TripUpdateInput) {
      return db.trip.update({
        where: { id },
        data,
      });
    },

    updateStatus(id: string, tripStatus: string) {
      return db.trip.update({
        where: { id },
        data: { tripStatus: tripStatus as any },
      });
    },

    approve(id: string, approvedBy: string, approvalNotes?: string) {
      return db.trip.update({
        where: { id },
        data: {
          approvalStatus: 'approved',
          approvedBy,
          approvalNotes,
        },
      });
    },

    // Delete (Soft delete)
    softDelete(id: string) {
      return db.trip.update({
        where: { id },
        data: { deletedAt: new Date() },
      });
    },

    // Crew Assignment
    assignCrew(data: Prisma.CrewAssignmentUncheckedCreateInput) {
      return db.crewAssignment.create({ data });
    },

    removeCrew(tripId: string, crewId: string) {
      return db.crewAssignment.deleteMany({
        where: {
          tripId,
          crewId,
        },
      });
    },

    getCrewByTrip(tripId: string) {
      return db.crewAssignment.findMany({
        where: { tripId },
        include: {
          crew: true,
        },
      });
    },
  };
}
