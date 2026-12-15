import { z } from 'zod';
import { requestSchema, passthroughObject } from '../../../core/middlewares/validation.middleware';

// Upload document body schema
const uploadDocumentBodySchema = z.object({
  documentType: z.string().min(1).max(50),
  documentNumber: z.string().max(50).optional(),
  fileUrl: z.string().url().optional(),
  fileName: z.string().max(255).optional(),
  fileSizeBytes: z.number().int().positive().optional(),
  mimeType: z.string().max(100).optional(),
  tripId: z.string().uuid().optional(),
  expiryDate: z.string().date().optional(),
});

// Review document body schema
const reviewDocumentBodySchema = z.object({
  reviewNotes: z.string().optional(),
});

// Get expiring documents query schema
const getExpiringDocumentsQuerySchema = z.object({
  daysAhead: z.coerce.number().int().positive().max(365).optional(),
});

export const UploadDocumentSchema = requestSchema(uploadDocumentBodySchema);
export const ReviewDocumentSchema = requestSchema(reviewDocumentBodySchema);
export const GetExpiringDocumentsSchema = z.object({
  query: getExpiringDocumentsQuerySchema,
  params: passthroughObject,
  body: passthroughObject,
});

export type UploadDocumentBody = z.infer<typeof uploadDocumentBodySchema>;
export type ReviewDocumentBody = z.infer<typeof reviewDocumentBodySchema>;
export type GetExpiringDocumentsQuery = z.infer<typeof getExpiringDocumentsQuerySchema>;
