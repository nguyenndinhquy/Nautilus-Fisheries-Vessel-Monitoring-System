import prisma from '../../../core/config/db.config';
import { Prisma, PrismaClient, Vessel } from '@prisma/client';

type Tx = Prisma.TransactionClient | PrismaClient;

const client = (tx?: Tx) => tx ?? prisma;

export function createVesselRepository(tx?: Tx) {
  const db = client(tx);

  return {
    // Create
    create(data: Prisma.VesselCreateInput | Prisma.VesselUncheckedCreateInput) {
      return db.vessel.create({ data });
    },

    // Read
    findById(id: string) {
      return db.vessel.findUnique({
        where: { id },
        include: { owner: true },
      });
    },

    findByVesselCode(code: string) {
      return db.vessel.findUnique({
        where: { vesselCode: code },
      });
    },

    findAll(filter?: {
      keyword?: string;
      ownerId?: string;
      status?: string;
      limit?: number;
      offset?: number;
    }) {
      const where: Prisma.VesselWhereInput = {
        deletedAt: null, // Soft delete check
      };

      if (filter?.keyword) {
        where.OR = [
          { vesselName: { contains: filter.keyword, mode: 'insensitive' } },
          { vesselCode: { contains: filter.keyword, mode: 'insensitive' } },
          { registrationPort: { contains: filter.keyword, mode: 'insensitive' } },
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

      return db.vessel.findMany({
        where,
        take: filter?.limit || 20,
        skip: filter?.offset || 0,
        orderBy: { createdAt: 'desc' },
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

    count(filter?: { keyword?: string; ownerId?: string; status?: string }) {
      const where: Prisma.VesselWhereInput = {
        deletedAt: null,
      };

      if (filter?.keyword) {
        where.OR = [
          { vesselName: { contains: filter.keyword, mode: 'insensitive' } },
          { vesselCode: { contains: filter.keyword, mode: 'insensitive' } },
          { registrationPort: { contains: filter.keyword, mode: 'insensitive' } },
        ];
      }

      if (filter?.ownerId) where.ownerId = filter.ownerId;
      if (filter?.status) where.status = filter.status as any;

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
  };
}
