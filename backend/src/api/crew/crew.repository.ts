import prisma from '../../core/config/db.config';
import { Prisma } from '@prisma/client';

type Tx = Omit<typeof prisma, '$connect' | '$disconnect' | '$on' | '$transaction' | '$use' | '$extends'>;

export const createCrewRepository = (tx: Tx = prisma) => ({
  /**
   * Create crew member
   */
  async create(data: Prisma.CrewCreateInput | Prisma.CrewUncheckedCreateInput) {
    return await tx.crew.create({
      data,
      include: {
        crewCertificates: true,
      },
    });
  },

  /**
   * Find crew by ID
   */
  async findById(id: string) {
    return await tx.crew.findUnique({
      where: { id },
      include: {
        crewCertificates: true,
        crewAssignments: {
          include: {
            trip: {
              include: {
                vessel: true,
              },
            },
          },
        },
      },
    });
  },

  /**
   * Find all crew members
   */
  async findAll(filter?: { search?: string; limit?: number; offset?: number }) {
    const where: Prisma.CrewWhereInput = {};

    if (filter?.search) {
      where.OR = [
        { fullName: { contains: filter.search, mode: 'insensitive' } },
        { citizenId: { contains: filter.search, mode: 'insensitive' } },
        { phone: { contains: filter.search, mode: 'insensitive' } },
      ];
    }

    return await tx.crew.findMany({
      where,
      include: {
        crewCertificates: true,
      },
      take: filter?.limit || 20,
      skip: filter?.offset || 0,
      orderBy: { createdAt: 'desc' },
    });
  },

  /**
   * Count crew members
   */
  async count(filter?: { search?: string }) {
    const where: Prisma.CrewWhereInput = {};

    if (filter?.search) {
      where.OR = [
        { fullName: { contains: filter.search, mode: 'insensitive' } },
        { citizenId: { contains: filter.search, mode: 'insensitive' } },
        { phone: { contains: filter.search, mode: 'insensitive' } },
      ];
    }

    return await tx.crew.count({ where });
  },

  /**
   * Update crew member
   */
  async update(id: string, data: Prisma.CrewUpdateInput) {
    return await tx.crew.update({
      where: { id },
      data,
      include: {
        crewCertificates: true,
      },
    });
  },

  /**
   * Delete crew member
   */
  async delete(id: string) {
    return await tx.crew.delete({
      where: { id },
    });
  },

  /**
   * Add certificate to crew
   */
  async addCertificate(data: Prisma.CrewCertificateUncheckedCreateInput) {
    return await tx.crewCertificate.create({
      data,
    });
  },

  /**
   * Get certificates for crew
   */
  async getCertificates(crewId: string) {
    return await tx.crewCertificate.findMany({
      where: { crewId },
      orderBy: { createdAt: 'desc' },
    });
  },

  /**
   * Update certificate
   */
  async updateCertificate(id: string, data: Prisma.CrewCertificateUpdateInput) {
    return await tx.crewCertificate.update({
      where: { id },
      data,
    });
  },

  /**
   * Delete certificate
   */
  async deleteCertificate(id: string) {
    return await tx.crewCertificate.delete({
      where: { id },
    });
  },

  /**
   * Get crew assignments (trips)
   */
  async getAssignments(crewId: string) {
    return await tx.crewAssignment.findMany({
      where: { crewId },
      include: {
        trip: {
          include: {
            vessel: true,
          },
        },
      },
      orderBy: { joinDate: 'desc' },
    });
  },
});
