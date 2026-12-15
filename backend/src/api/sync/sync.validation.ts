import { z } from 'zod';

/**
 * Validation schema for Fishing Log sync entry
 */
export const FishingLogSyncSchema = z.object({
  id: z.string().uuid('Invalid fishing log ID'),
  tripId: z.string().uuid('Invalid trip ID'),
  logTime: z.string().datetime('Invalid log time format'),
  latitude: z.number().min(-90).max(90, 'Latitude must be between -90 and 90'),
  longitude: z.number().min(-180).max(180, 'Longitude must be between -180 and 180'),
  gpsAccuracyMeters: z.number().positive().optional(),
  speciesCode: z.string().max(10).optional(),
  catchWeightKg: z.number().nonnegative(),
  fishingMethod: z.string().max(50).optional(),
  depthMeters: z.number().int().positive().optional(),
  waterTemperatureC: z.number().optional(),
  photoUrl: z.string().url().optional().or(z.literal('')),
  notes: z.string().optional(),
  clientTimestamp: z.string().datetime().optional(),
  action: z.enum(['UPSERT', 'DELETE'], {
    message: 'Action must be UPSERT or DELETE',
  }),
});

/**
 * Validation schema for VMS Position sync entry
 */
export const VMSPositionSyncSchema = z.object({
  timestamp: z.string().datetime('Invalid timestamp format'),
  latitude: z.number().min(-90).max(90, 'Latitude must be between -90 and 90'),
  longitude: z.number().min(-180).max(180, 'Longitude must be between -180 and 180'),
  gpsAccuracyMeters: z.number().positive().optional(),
  speedKnots: z.number().nonnegative().optional(),
  headingDegrees: z.number().int().min(0).max(360).optional(),
  signalQuality: z.number().int().min(0).max(100).optional(),
});

/**
 * Validation schema for the complete sync push payload
 */
export const SyncPushPayloadSchema = z.object({
  vesselId: z.string().uuid('Invalid vessel ID'),
  lastSyncTime: z.string().datetime('Invalid last sync time format').optional(),
  deviceInfo: z
    .object({
      platform: z.enum(['ios', 'android', 'web']).optional(),
      version: z.string().optional(),
      deviceId: z.string().optional(),
      model: z.string().optional(),
    })
    .optional(),
  appVersion: z.string().max(20).optional(),
  data: z.object({
    fishingLogs: z.array(FishingLogSyncSchema).optional().default([]),
    vmsPositions: z.array(VMSPositionSyncSchema).optional().default([]),
  }),
});

export type FishingLogSync = z.infer<typeof FishingLogSyncSchema>;
export type VMSPositionSync = z.infer<typeof VMSPositionSyncSchema>;
export type SyncPushPayload = z.infer<typeof SyncPushPayloadSchema>;
