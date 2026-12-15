import { z } from 'zod';
import { requestSchema, passthroughObject } from '../../../core/middlewares/validation.middleware';
import { VesselStatus } from '@prisma/client';

const vesselStatusSchema = z.nativeEnum(VesselStatus);

const createVesselBodySchema = z.object({
  vesselCode: z
    .string()
    .trim()
    .min(3, 'Mã tàu phải có ít nhất 3 ký tự')
    .max(20, 'Mã tàu không được vượt quá 20 ký tự'),
  vesselName: z
    .string()
    .trim()
    .max(100, 'Tên tàu không được vượt quá 100 ký tự')
    .optional(),
  ownerId: z.string().uuid('ID chủ tàu không hợp lệ'),
  vesselType: z.string().max(50).optional(),
  lengthMeters: z.number().positive().optional(),
  grossTonnage: z.number().positive().optional(),
  enginePowerHp: z.number().int().positive().optional(),
  buildYear: z.number().int().min(1900).max(new Date().getFullYear()).optional(),
  registrationPort: z.string().max(100).optional(),
  imoNumber: z.string().max(20).optional(),
  vmsDeviceId: z.string().max(50).optional(),
  status: vesselStatusSchema.optional().default(VesselStatus.active),
});

const updateVesselBodySchema = createVesselBodySchema.partial().omit({ vesselCode: true });

const getVesselQuerySchema = z.object({
  search: z.string().optional(),
  ownerId: z.string().uuid().optional(),
  status: vesselStatusSchema.optional(),
  limit: z.coerce.number().min(1).max(100).optional().default(20),
  offset: z.coerce.number().min(0).optional().default(0),
  sortBy: z.enum(['vesselCode', 'vesselName', 'createdAt', 'status']).optional().default('createdAt'),
  sortOrder: z.enum(['asc', 'desc']).optional().default('desc'),
});

export const createVesselSchema = requestSchema(createVesselBodySchema);
export const updateVesselSchema = requestSchema(updateVesselBodySchema);
export const getVesselsSchema = z.object({
  query: getVesselQuerySchema,
  params: passthroughObject,
  body: passthroughObject,
});

export type CreateVesselBody = z.infer<typeof createVesselBodySchema>;
export type UpdateVesselBody = z.infer<typeof updateVesselBodySchema>;
export type GetVesselQuery = z.infer<typeof getVesselQuerySchema>;
