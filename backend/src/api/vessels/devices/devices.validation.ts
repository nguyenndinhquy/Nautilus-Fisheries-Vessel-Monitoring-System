import { z } from 'zod';
import { requestSchema } from '../../../core/middlewares/validation.middleware';

// Register VMS device body schema
const registerDeviceBodySchema = z.object({
  vmsDeviceId: z.string().min(1).max(50),
});

export const RegisterDeviceSchema = requestSchema(registerDeviceBodySchema);
export type RegisterDeviceBody = z.infer<typeof registerDeviceBodySchema>;
