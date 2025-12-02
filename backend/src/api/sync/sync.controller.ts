import { Request, Response } from 'express';
import { SyncPushPayloadSchema } from './sync.validation';
import { processSyncPush, getSyncHistory } from './sync.service';
import AppError from '../../core/errors/AppError';
import { logInfo, logError } from '../../core/utils/logger.util';

/**
 * POST /api/sync/push
 * Push batch data from mobile app to server
 */
export async function pushSync(req: Request, res: Response) {
  try {
    const userId = req.user?.userId;

    if (!userId) {
      throw new AppError('User not authenticated', 401);
    }

    // Validate payload
    const validationResult = SyncPushPayloadSchema.safeParse(req.body);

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

    const payload = validationResult.data;

    logInfo(`Sync push started for vessel ${payload.vesselId} by user ${userId}`, {
      userId,
      vesselId: payload.vesselId,
      fishingLogsCount: payload.data.fishingLogs?.length || 0,
      vmsPositionsCount: payload.data.vmsPositions?.length || 0,
    });

    // Process sync
    const result = await processSyncPush(userId, payload);

    logInfo(`Sync push completed for vessel ${payload.vesselId}`, {
      userId,
      vesselId: payload.vesselId,
      syncLogId: result.syncLogId,
      recordsProcessed: result.totalRecords,
      duration: result.duration,
    });

    return res.status(200).json({
      success: true,
      syncLogId: result.syncLogId,
      recordsProcessed: result.totalRecords,
      fishingLogsCount: result.fishingLogsCount,
      vmsPositionsCount: result.vmsPositionsCount,
      duration: result.duration,
      message: 'Sync completed successfully',
    });
  } catch (error) {
    logError('Sync push failed', error instanceof Error ? error : undefined, {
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
      error: 'Internal server error during sync',
      message: error instanceof Error ? error.message : 'Unknown error',
    });
  }
}

/**
 * GET /api/sync/logs/:vesselId
 * Get sync history for a vessel
 */
export async function getSyncLogs(req: Request, res: Response) {
  try {
    const userId = req.user?.userId;
    const { vesselId } = req.params;
    const limit = parseInt(req.query.limit as string) || 20;

    if (!userId) {
      throw new AppError('User not authenticated', 401);
    }

    if (!vesselId) {
      throw new AppError('Vessel ID is required', 400);
    }

    const syncLogs = await getSyncHistory(vesselId, userId, limit);

    return res.status(200).json({
      success: true,
      data: syncLogs,
      count: syncLogs.length,
    });
  } catch (error) {
    logError('Failed to get sync logs', error instanceof Error ? error : undefined, {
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
      error: 'Failed to retrieve sync logs',
    });
  }
}
