import prisma from '../../../core/config/db.config';
import { Prisma, PrismaClient } from '@prisma/client';

type Tx = Prisma.TransactionClient | PrismaClient;

const client = (tx?: Tx) => tx ?? prisma;

export function createCaptainRepository(tx?: Tx) {
  const db = client(tx);

  return {
    // Assign captain to vessel
    assignCaptain(data: Prisma.VesselCaptainAssignmentUncheckedCreateInput) {
      return db.vesselCaptainAssignment.create({ data });
    },

    // Find active captain for a vessel
    findActiveCaptain(vesselId: string) {
      return db.vesselCaptainAssignment.findFirst({
        where: {
          vesselId,
          isActive: true,
        },
        include: {
          captain: {
            select: {
              id: true,
              username: true,
              email: true,
              phone: true,
              role: true,
            },
          },
        },
      });
    },

    // Find all vessels assigned to a captain
    findVesselsForCaptain(captainId: string, activeOnly: boolean = true) {
      const where: Prisma.VesselCaptainAssignmentWhereInput = {
        captainId,
      };
      if (activeOnly) {
        where.isActive = true;
      }

      return db.vesselCaptainAssignment.findMany({
        where,
        include: {
          vessel: {
            select: {
              id: true,
              vesselCode: true,
              vesselName: true,
              vesselType: true,
              status: true,
            },
          },
        },
        orderBy: { joinDate: 'desc' },
      });
    },

    // Get assignment history for a vessel
    getAssignmentHistory(vesselId: string) {
      return db.vesselCaptainAssignment.findMany({
        where: { vesselId },
        include: {
          captain: {
            select: {
              id: true,
              username: true,
              email: true,
              phone: true,
            },
          },
          assigner: {
            select: {
              id: true,
              username: true,
            },
          },
        },
        orderBy: { joinDate: 'desc' },
      });
    },

    // Find assignment by ID
    findById(id: string) {
      return db.vesselCaptainAssignment.findUnique({
        where: { id },
        include: {
          captain: true,
          vessel: true,
        },
      });
    },

    // Deactivate assignment
    deactivate(id: string, leaveDate: Date) {
      return db.vesselCaptainAssignment.update({
        where: { id },
        data: {
          isActive: false,
          leaveDate,
        },
      });
    },

    // Deactivate all active assignments for a vessel
    deactivateAllForVessel(vesselId: string, leaveDate: Date) {
      return db.vesselCaptainAssignment.updateMany({
        where: {
          vesselId,
          isActive: true,
        },
        data: {
          isActive: false,
          leaveDate,
        },
      });
    },

    // Check if captain is currently assigned to any vessel
    isCaptainActive(captainId: string) {
      return db.vesselCaptainAssignment
        .count({
          where: {
            captainId,
            isActive: true,
          },
        })
        .then((c) => c > 0);
    },
  };
}
