import { Request, Response, NextFunction } from 'express';
import * as dashboardService from './dashboard.service';

/**
 * Get dashboard statistics
 * GET /api/dashboard?vesselId={id}
 */
export const getDashboardStats = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { vesselId } = req.query;
    const userId = req.user?.userId!;
    const userRole = req.user?.role!;

    if (!vesselId || typeof vesselId !== 'string') {
      return res.status(400).json({ 
        status: 'error',
        message: 'vesselId query parameter is required' 
      });
    }

    const stats = await dashboardService.getDashboardStats(vesselId, userId, userRole);
    return res.json({ status: 'success', data: stats });
  } catch (err) {
    next(err);
  }
};
