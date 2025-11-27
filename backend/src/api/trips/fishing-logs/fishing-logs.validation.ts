import { z } from 'zod';
import { SyncStatus } from '@prisma/client';

const passthroughObject = z.object({}).passthrough();

const requestSchema = <T extends z.ZodTypeAny>(body: T) =>
  z.object({
    body,
    query: passthroughObject,
    params: passthroughObject,
  });

// Create fishing log body schema
const createFishingLogBodySchema = z.object({
  tripId: z.string().uuid('Trip ID không hợp lệ'),
  logTime: z.string().datetime('Thời gian ghi nhật ký không hợp lệ'),
  latitude: z.number().min(-90).max(90, 'Vĩ độ phải từ -90 đến 90'),
  longitude: z.number().min(-180).max(180, 'Kinh độ phải từ -180 đến 180'),
  gpsAccuracyMeters: z.number().positive('Độ chính xác GPS phải là số dương').optional(),
  speciesCode: z.string().max(10, 'Mã loài không được vượt quá 10 ký tự').optional(),
  catchWeightKg: z.number().positive('Trọng lượng đánh bắt phải là số dương'),
  fishingMethod: z.string().max(50, 'Phương pháp đánh bắt không được vượt quá 50 ký tự').optional(),
  depthMeters: z.number().int().positive('Độ sâu phải là số nguyên dương').optional(),
  waterTemperatureC: z.number('Nhiệt độ nước phải là số').optional(),
  photoUrl: z.string().url('URL ảnh không hợp lệ').optional(),
  notes: z.string().optional(),
  clientTimestamp: z.string().datetime().optional(),
});

// Update fishing log body schema
const updateFishingLogBodySchema = z.object({
  logTime: z.string().datetime().optional(),
  latitude: z.number().min(-90).max(90).optional(),
  longitude: z.number().min(-180).max(180).optional(),
  gpsAccuracyMeters: z.number().positive().optional(),
  speciesCode: z.string().max(10).optional(),
  catchWeightKg: z.number().positive().optional(),
  fishingMethod: z.string().max(50).optional(),
  depthMeters: z.number().int().positive().optional(),
  waterTemperatureC: z.number().optional(),
  photoUrl: z.string().url().optional(),
  notes: z.string().optional(),
});

// Get fishing logs query schema
const getFishingLogsQuerySchema = z.object({
  tripId: z.string().uuid().optional(),
  speciesCode: z.string().optional(),
  startDate: z.string().date().optional(),
  endDate: z.string().date().optional(),
  syncStatus: z.nativeEnum(SyncStatus).optional(),
  limit: z.coerce.number().int().positive().max(100).optional().default(20),
  offset: z.coerce.number().int().min(0).optional().default(0),
});

// Get catch report query schema
const getCatchReportQuerySchema = z.object({
  tripId: z.string().uuid('Trip ID không hợp lệ'),
});

export const createFishingLogSchema = requestSchema(createFishingLogBodySchema);
export const updateFishingLogSchema = requestSchema(updateFishingLogBodySchema);
export const getFishingLogsSchema = z.object({
  query: getFishingLogsQuerySchema,
  params: passthroughObject,
  body: passthroughObject,
});
export const getCatchReportSchema = z.object({
  query: getCatchReportQuerySchema,
  params: passthroughObject,
  body: passthroughObject,
});

export type CreateFishingLogBody = z.infer<typeof createFishingLogBodySchema>;
export type UpdateFishingLogBody = z.infer<typeof updateFishingLogBodySchema>;
export type GetFishingLogsQuery = z.infer<typeof getFishingLogsQuerySchema>;
export type GetCatchReportQuery = z.infer<typeof getCatchReportQuerySchema>;
