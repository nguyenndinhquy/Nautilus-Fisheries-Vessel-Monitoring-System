import { z } from 'zod';
import { ZoneType } from '@prisma/client';

const passthroughObject = z.object({}).passthrough();

const requestSchema = <T extends z.ZodTypeAny>(body: T) =>
  z.object({
    body,
    query: passthroughObject,
    params: passthroughObject,
  });

// Create geofence zone schema
const createGeofenceBodySchema = z.object({
  zoneName: z.string().max(100, 'Tên vùng không được vượt quá 100 ký tự'),
  zoneType: z.nativeEnum(ZoneType),
  countryCode: z.string().length(2, 'Mã quốc gia phải có 2 ký tự').optional(),
  geom: z.string().min(1, 'Geometry không được để trống'), // WKT format
  regulations: z.string().optional(),
  effectiveDate: z.string().date('Ngày hiệu lực không hợp lệ').optional(),
  expiryDate: z.string().date('Ngày hết hạn không hợp lệ').optional(),
});

// Update geofence zone schema
const updateGeofenceBodySchema = z.object({
  zoneName: z.string().max(100).optional(),
  zoneType: z.nativeEnum(ZoneType).optional(),
  countryCode: z.string().length(2).optional(),
  geom: z.string().min(1).optional(),
  regulations: z.string().optional(),
  isActive: z.boolean().optional(),
  effectiveDate: z.string().date().optional(),
  expiryDate: z.string().date().optional(),
});

// Get geofence zones query schema
const getGeofencesQuerySchema = z.object({
  zoneType: z.nativeEnum(ZoneType).optional(),
  countryCode: z.string().optional(),
  isActive: z.coerce.boolean().optional(),
  limit: z.coerce.number().int().positive().max(100).optional().default(50),
  offset: z.coerce.number().int().min(0).optional().default(0),
});

// Check point in zone schema
const checkPointBodySchema = z.object({
  latitude: z.number().min(-90).max(90, 'Vĩ độ phải từ -90 đến 90'),
  longitude: z.number().min(-180).max(180, 'Kinh độ phải từ -180 đến 180'),
});

export const createGeofenceSchema = requestSchema(createGeofenceBodySchema);
export const updateGeofenceSchema = requestSchema(updateGeofenceBodySchema);
export const getGeofencesSchema = z.object({
  query: getGeofencesQuerySchema,
  params: passthroughObject,
  body: passthroughObject,
});
export const checkPointSchema = requestSchema(checkPointBodySchema);

export type CreateGeofenceBody = z.infer<typeof createGeofenceBodySchema>;
export type UpdateGeofenceBody = z.infer<typeof updateGeofenceBodySchema>;
export type GetGeofencesQuery = z.infer<typeof getGeofencesQuerySchema>;
export type CheckPointBody = z.infer<typeof checkPointBodySchema>;
