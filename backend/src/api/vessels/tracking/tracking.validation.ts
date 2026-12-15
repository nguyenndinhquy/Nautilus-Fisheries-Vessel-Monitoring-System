import { z } from 'zod';
import { requestSchema, passthroughObject } from '../../../core/middlewares/validation.middleware';

// Save VMS data point body schema
const saveVMSDataBodySchema = z.object({
  latitude: z.number().min(-90).max(90),
  longitude: z.number().min(-180).max(180),
  timestamp: z.string().datetime(),
  tripId: z.string().uuid().optional(),
  gpsAccuracyMeters: z.number().positive().optional(),
  speedKnots: z.number().nonnegative().optional(),
  headingDegrees: z.number().int().min(0).max(360).optional(),
  signalQuality: z.number().int().min(0).max(100).optional(),
  deviceStatus: z.enum(['online', 'offline', 'error']).optional(),
});

// Track history query schema
const getTrackHistoryQuerySchema = z.object({
  startTime: z.string().datetime().optional(),
  endTime: z.string().datetime().optional(),
  limit: z.coerce.number().int().positive().max(1000).optional(),
  offset: z.coerce.number().int().nonnegative().optional(),
});

export const SaveVMSDataSchema = requestSchema(saveVMSDataBodySchema);
export const GetTrackHistorySchema = z.object({
  query: getTrackHistoryQuerySchema,
  params: passthroughObject,
  body: passthroughObject,
});

export type SaveVMSDataBody = z.infer<typeof saveVMSDataBodySchema>;
export type GetTrackHistoryQuery = z.infer<typeof getTrackHistoryQuerySchema>;
