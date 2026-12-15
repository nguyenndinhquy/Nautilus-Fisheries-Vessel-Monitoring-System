import { Request, Response } from 'express';
import { GenerateReportSchema } from './compliance.validation';
import { generateComplianceReport, getLatestComplianceSummary } from './compliance.service';
import AppError from '../../core/errors/AppError';
import { logInfo, logError } from '../../core/utils/logger.util';

/**
 * POST /api/reports/compliance/generate
 * Generate compliance report for a vessel
 * Authorization: Admin or Government only
 */
export async function generateReport(req: Request, res: Response) {
  try {
    const userId = req.user?.userId;

    if (!userId) {
      throw new AppError('User not authenticated', 401);
    }

    // Validate request body
    const validationResult = GenerateReportSchema.safeParse(req.body);

    if (!validationResult.success) {
      const errors = validationResult.error.issues.map((err: any) => ({
        field: err.path.join('.'),
        message: err.message,
      }));

      return res.status(400).json({
        success: false,
        error: 'Validation failed',
        details: errors,
      });
    }

    const { vesselId, reportPeriodStart, reportPeriodEnd } = validationResult.data;

    logInfo(`Generating compliance report`, {
      userId,
      vesselId,
      reportPeriodStart,
      reportPeriodEnd,
    });

    // Generate report
    const report = await generateComplianceReport(
      userId,
      vesselId,
      reportPeriodStart,
      reportPeriodEnd
    );

    return res.status(200).json({
      success: true,
      report: {
        id: report.id,
        vesselId: report.vesselId,
        vessel: report.vessel,
        reportPeriodStart: report.reportPeriodStart,
        reportPeriodEnd: report.reportPeriodEnd,
        totalTrips: report.totalTrips,
        totalViolations: report.totalViolations,
        boundaryComplianceRate: report.boundaryComplianceRate,
        logbookComplianceRate: report.logbookComplianceRate,
        vmsUptimeRate: report.vmsUptimeRate,
        overallScore: report.overallScore,
        status: report.status,
        generatedAt: report.generatedAt,
      },
      message: 'Compliance report generated successfully',
    });
  } catch (error) {
    logError('Failed to generate compliance report', error instanceof Error ? error : undefined, {
      userId: req.user?.userId,
      vesselId: req.body?.vesselId,
    });

    if (error instanceof AppError) {
      return res.status(error.statusCode).json({
        success: false,
        error: error.message,
      });
    }

    return res.status(500).json({
      success: false,
      error: 'Internal server error while generating compliance report',
      message: error instanceof Error ? error.message : 'Unknown error',
    });
  }
}

/**
 * GET /api/vessels/:vesselId/compliance/summary
 * Get latest compliance summary for a vessel
 * Authorization: Vessel owner, assigned captain, admin, or government
 */
export async function getComplianceSummary(req: Request, res: Response) {
  try {
    const userId = req.user?.userId;
    const { vesselId } = req.params;

    if (!userId) {
      throw new AppError('User not authenticated', 401);
    }

    if (!vesselId) {
      throw new AppError('Vessel ID is required', 400);
    }

    logInfo(`Fetching compliance summary`, {
      userId,
      vesselId,
    });

    // Get latest compliance summary
    const summary = await getLatestComplianceSummary(vesselId, userId);

    if (!summary) {
      return res.status(200).json({
        success: true,
        summary: null,
        message: 'No compliance reports found for this vessel',
      });
    }

    return res.status(200).json({
      success: true,
      summary: {
        id: summary.id,
        vesselId: summary.vesselId,
        vessel: summary.vessel,
        reportPeriodStart: summary.reportPeriodStart,
        reportPeriodEnd: summary.reportPeriodEnd,
        totalTrips: summary.totalTrips,
        totalViolations: summary.totalViolations,
        boundaryComplianceRate: summary.boundaryComplianceRate,
        logbookComplianceRate: summary.logbookComplianceRate,
        vmsUptimeRate: summary.vmsUptimeRate,
        overallScore: summary.overallScore,
        status: summary.status,
        generatedAt: summary.generatedAt,
      },
    });
  } catch (error) {
    logError('Failed to get compliance summary', error instanceof Error ? error : undefined, {
      userId: req.user?.userId,
      vesselId: req.params?.vesselId,
    });

    if (error instanceof AppError) {
      return res.status(error.statusCode).json({
        success: false,
        error: error.message,
      });
    }

    return res.status(500).json({
      success: false,
      error: 'Failed to retrieve compliance summary',
    });
  }
}
