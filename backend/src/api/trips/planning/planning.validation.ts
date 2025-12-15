import { z } from 'zod';
import { TripStatus, ApprovalStatus } from '@prisma/client';

const passthroughObject = z.object({}).passthrough();

const requestSchema = <T extends z.ZodTypeAny>(body: T) =>
  z.object({
    body,
    query: passthroughObject,
    params: passthroughObject,
  });

// Create trip body schema
const createTripBodySchema = z.object({
  vesselId: z.string().uuid('Vessel ID không hợp lệ'),
  tripCode: z.string().max(30, 'Mã chuyến đi không được vượt quá 30 ký tự').optional(),
  departurePort: z.string().max(100, 'Cảng khởi hành không được vượt quá 100 ký tự').optional(),
  departureTime: z.string().datetime('Thời gian khởi hành không hợp lệ'),
  expectedReturnTime: z.string().datetime('Thời gian dự kiến về không hợp lệ').optional(),
  crewIds: z.array(z.string().uuid('Crew ID không hợp lệ')).optional(), // NEW: For atomic crew assignment
});

// Update trip body schema
const updateTripBodySchema = z.object({
  departurePort: z.string().max(100).optional(),
  departureTime: z.string().datetime().optional(),
  expectedReturnTime: z.string().datetime().optional(),
  actualReturnTime: z.string().datetime().optional(),
});

// Update trip status body schema
const updateTripStatusBodySchema = z.object({
  tripStatus: z.nativeEnum(TripStatus),
});

// Approve trip body schema
const approveTripBodySchema = z.object({
  approvalNotes: z.string().optional(),
});

// Reject trip body schema
const rejectTripBodySchema = z.object({
  rejectionReason: z.string().min(1, 'Lý do từ chối là bắt buộc'),
});

// Get trips query schema
const getTripsQuerySchema = z.object({
  vesselId: z.string().uuid().optional(),
  tripStatus: z.nativeEnum(TripStatus).optional(),
  approvalStatus: z.nativeEnum(ApprovalStatus).optional(),
  startDate: z.string().date().optional(),
  endDate: z.string().date().optional(),
  limit: z.coerce.number().int().positive().max(100).optional().default(20),
  offset: z.coerce.number().int().min(0).optional().default(0),
});

// Assign crew body schema
const assignCrewBodySchema = z.object({
  crewId: z.string().uuid('Crew ID không hợp lệ'),
  role: z.string().max(50, 'Vai trò không được vượt quá 50 ký tự').optional(),
  joinDate: z.string().date('Ngày tham gia không hợp lệ'),
  leaveDate: z.string().date('Ngày rời đi không hợp lệ').optional(),
});

export const createTripSchema = requestSchema(createTripBodySchema);
export const updateTripSchema = requestSchema(updateTripBodySchema);
export const updateTripStatusSchema = requestSchema(updateTripStatusBodySchema);
export const approveTripSchema = requestSchema(approveTripBodySchema);
export const rejectTripSchema = requestSchema(rejectTripBodySchema);
export const getTripsSchema = z.object({
  query: getTripsQuerySchema,
  params: passthroughObject,
  body: passthroughObject,
});
export const assignCrewSchema = requestSchema(assignCrewBodySchema);

export type CreateTripBody = z.infer<typeof createTripBodySchema>;
export type UpdateTripBody = z.infer<typeof updateTripBodySchema>;
export type UpdateTripStatusBody = z.infer<typeof updateTripStatusBodySchema>;
export type ApproveTripBody = z.infer<typeof approveTripBodySchema>;
export type RejectTripBody = z.infer<typeof rejectTripBodySchema>;
export type GetTripsQuery = z.infer<typeof getTripsQuerySchema>;
export type AssignCrewBody = z.infer<typeof assignCrewBodySchema>;
