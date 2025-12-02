import { z } from 'zod';

/**
 * Validation schema for generating compliance report
 */
export const GenerateReportSchema = z
  .object({
    vesselId: z.string().uuid('Invalid vessel ID'),
    reportPeriodStart: z.string().datetime('Invalid start date format'),
    reportPeriodEnd: z.string().datetime('Invalid end date format'),
  })
  .refine(
    (data) => {
      const start = new Date(data.reportPeriodStart);
      const end = new Date(data.reportPeriodEnd);
      return end > start;
    },
    {
      message: 'End date must be after start date',
      path: ['reportPeriodEnd'],
    }
  )
  .refine(
    (data) => {
      const start = new Date(data.reportPeriodStart);
      const end = new Date(data.reportPeriodEnd);
      const diffInDays = (end.getTime() - start.getTime()) / (1000 * 60 * 60 * 24);
      return diffInDays <= 365;
    },
    {
      message: 'Report period cannot exceed 1 year',
      path: ['reportPeriodEnd'],
    }
  );

export type GenerateReportInput = z.infer<typeof GenerateReportSchema>;
