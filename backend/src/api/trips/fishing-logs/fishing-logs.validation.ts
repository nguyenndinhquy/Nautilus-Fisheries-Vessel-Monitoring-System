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
  
  // Validation thời gian chặt chẽ hơn
  logTime: z.string()
    .refine((date) => !isNaN(Date.parse(date)), {
      message: 'Thời gian ghi nhật ký không hợp lệ',
    })
    .refine((date) => new Date(date) <= new Date(), {
      message: 'Thời gian ghi không được ở tương lai',
    }),
  
  latitude: z.coerce.number().min(-90).max(90, 'Vĩ độ phải từ -90 đến 90'),
  longitude: z.coerce.number().min(-180).max(180, 'Kinh độ phải từ -180 đến 180'),
  gpsAccuracyMeters: z.coerce.number().positive('Độ chính xác GPS phải là số dương').optional(),
  
  // BẮT BUỘC phải chọn loài (business rule)
  speciesCode: z.string()
    .min(1, 'Vui lòng chọn loài cá')
    .max(10, 'Mã loài không được vượt quá 10 ký tự'),
  
  // Sanity check cho cân nặng (max 10 tấn = 10000 kg)
  catchWeightKg: z.coerce.number()
    .positive('Trọng lượng đánh bắt phải là số dương')
    .max(10000, 'Sản lượng quá lớn, vui lòng kiểm tra lại (Max 10 tấn)'),
  
  fishingMethod: z.string().max(50, 'Phương pháp đánh bắt không được vượt quá 50 ký tự').optional(),
  depthMeters: z.coerce.number().int().positive('Độ sâu phải là số nguyên dương').optional(),
  waterTemperatureC: z.coerce.number('Nhiệt độ nước phải là số').optional(),
  photoUrl: z.string().url('URL ảnh không hợp lệ').optional(),
  // Allow null for notes (Flutter might send null)
  notes: z.string().max(500, 'Ghi chú không được vượt quá 500 ký tự').nullable().optional(),
  clientTimestamp: z.string().refine((date) => !isNaN(Date.parse(date))).optional(),
})
.refine(
  (data) => {
    // Special validation: If speciesCode is "OTH" (Other/Unidentified), 
    // notes field MUST contain the custom species name
    if (data.speciesCode === 'OTH') {
      // Check for truthy string value (null/undefined are falsy)
      return typeof data.notes === 'string' && data.notes.trim().length > 0;
    }
    return true;
  }, 
  {
    message: 'Khi chọn "Loài khác", vui lòng nhập tên loài cá vào trường Ghi chú (ví dụ: "Loài: Cá chẽm vàng")',
    path: ['notes'],
  }
);

// Update fishing log body schema
const updateFishingLogBodySchema = z.object({
  logTime: z.string().refine((date) => !isNaN(Date.parse(date)), {
    message: 'Thời gian ghi nhật ký không hợp lệ',
  }).optional(),
  latitude: z.number().min(-90).max(90).optional(),
  longitude: z.number().min(-180).max(180).optional(),
  gpsAccuracyMeters: z.number().positive().optional(),
  speciesCode: z.string().max(10).optional(),
  catchWeightKg: z.number().positive().optional(),
  fishingMethod: z.string().max(50).optional(),
  depthMeters: z.number().int().positive().optional(),
  waterTemperatureC: z.number().optional(),
  photoUrl: z.string().url().optional(),
  notes: z.string().max(500).nullable().optional(),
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

// Export raw schemas for testing
export { createFishingLogBodySchema, updateFishingLogBodySchema };

export type CreateFishingLogBody = z.infer<typeof createFishingLogBodySchema>;
export type UpdateFishingLogBody = z.infer<typeof updateFishingLogBodySchema>;
export type GetFishingLogsQuery = z.infer<typeof getFishingLogsQuerySchema>;
export type GetCatchReportQuery = z.infer<typeof getCatchReportQuerySchema>;
