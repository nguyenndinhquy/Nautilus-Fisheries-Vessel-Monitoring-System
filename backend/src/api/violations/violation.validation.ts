import { z } from 'zod';
import { Severity } from '@prisma/client';

const passthroughObject = z.object({}).passthrough();

const requestSchema = <T extends z.ZodTypeAny>(body: T) =>
  z.object({
    body,
    query: passthroughObject,
    params: passthroughObject,
  });

// Get violations query schema
const getViolationsQuerySchema = z.object({
  vesselId: z.string().uuid().optional(),
  tripId: z.string().uuid().optional(),
  zoneId: z.string().uuid().optional(),
  severity: z.nativeEnum(Severity).optional(),
  acknowledged: z.coerce.boolean().optional(),
  startDate: z.string().datetime().optional(),
  endDate: z.string().datetime().optional(),
  limit: z.coerce.number().int().positive().max(100).optional().default(50),
  offset: z.coerce.number().int().min(0).optional().default(0),
});

// Acknowledge violation schema
const acknowledgeViolationBodySchema = z.object({
  resolutionNotes: z.string().optional(),
});

export const getViolationsSchema = z.object({
  query: getViolationsQuerySchema,
  params: passthroughObject,
  body: passthroughObject,
});

export const acknowledgeViolationSchema = requestSchema(acknowledgeViolationBodySchema);

export type GetViolationsQuery = z.infer<typeof getViolationsQuerySchema>;
export type AcknowledgeViolationBody = z.infer<typeof acknowledgeViolationBodySchema>;
