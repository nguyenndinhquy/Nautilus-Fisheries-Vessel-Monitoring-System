import { z } from 'zod';
import { requestSchema, passthroughObject } from '../../../core/middlewares/validation.middleware';

const assignCaptainBodySchema = z.object({
  captainId: z.string().uuid('ID thuyền trưởng không hợp lệ'),
  joinDate: z.string().or(z.date()).transform((val) => new Date(val)),
  notes: z.string().optional(),
});

const deactivateCaptainBodySchema = z.object({
  leaveDate: z.string().or(z.date()).transform((val) => new Date(val)).optional(),
});

export const assignCaptainSchema = requestSchema(assignCaptainBodySchema);
export const deactivateCaptainSchema = requestSchema(deactivateCaptainBodySchema);

export type AssignCaptainBody = z.infer<typeof assignCaptainBodySchema>;
export type DeactivateCaptainBody = z.infer<typeof deactivateCaptainBodySchema>;
