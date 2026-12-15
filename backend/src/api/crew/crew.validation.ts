import { z } from 'zod';
import { requestSchema, passthroughObject } from '../../core/middlewares/validation.middleware';

// Create crew
const createCrewBodySchema = z.object({
  fullName: z.string().min(1, 'Họ tên không được để trống').max(100),
  citizenId: z.string().max(20).optional(),
  dateOfBirth: z.string().or(z.date()).optional(),
  phone: z.string().max(20).optional(),
  address: z.string().optional(),
  roleOnVessel: z.string().max(50).optional(),
  certificationNumber: z.string().max(50).optional(),
  photoUrl: z.string().url().optional(),
  idDocumentUrl: z.string().url().optional(),
  vesselId: z.string().uuid().optional(), // For authorization check
});

// Update crew
const updateCrewBodySchema = z.object({
  fullName: z.string().min(1).max(100).optional(),
  citizenId: z.string().max(20).optional(),
  dateOfBirth: z.string().or(z.date()).optional(),
  phone: z.string().max(20).optional(),
  address: z.string().optional(),
  roleOnVessel: z.string().max(50).optional(),
  certificationNumber: z.string().max(50).optional(),
  photoUrl: z.string().url().optional(),
  idDocumentUrl: z.string().url().optional(),
});

// Get crew query
const getCrewQueryObj = {
  search: z.string().optional(),
  limit: z.coerce.number().int().min(1).max(100).default(20),
  offset: z.coerce.number().int().min(0).default(0),
};

const getCrewQuerySchema = z.object(getCrewQueryObj);

// Add certificate
const addCertificateBodySchema = z.object({
  certificateType: z.string().min(1, 'Loại chứng chỉ không được để trống').max(50),
  certificateNumber: z.string().max(50).optional(),
  issueDate: z.string().or(z.date()).optional(),
  expiryDate: z.string().or(z.date()).optional(),
  issuingAuthority: z.string().max(100).optional(),
  documentUrl: z.string().url().optional(),
});

export const createCrewSchema = requestSchema(createCrewBodySchema);
export const updateCrewSchema = requestSchema(updateCrewBodySchema);
export const getCrewSchema = z.object({ 
  query: z.object(getCrewQueryObj).merge(passthroughObject)
});
export const addCertificateSchema = requestSchema(addCertificateBodySchema);

export type CreateCrewBody = z.infer<typeof createCrewBodySchema>;
export type UpdateCrewBody = z.infer<typeof updateCrewBodySchema>;
export type GetCrewQuery = z.infer<typeof getCrewQuerySchema>;
export type AddCertificateBody = z.infer<typeof addCertificateBodySchema>;
