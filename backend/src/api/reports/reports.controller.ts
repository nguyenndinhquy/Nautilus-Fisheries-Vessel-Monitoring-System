import { Request, Response, NextFunction } from 'express';
import * as reportsService from './reports.service';

/**
 * Get catch distribution by species
 * GET /api/reports/catch-by-species?vesselId={id}&year={yyyy}
 */
export const getCatchBySpecies = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { vesselId, year } = req.query;

    if (!vesselId || typeof vesselId !== 'string') {
      return res.status(400).json({
        status: 'error',
        message: 'vesselId query parameter is required',
      });
    }

    const yearNum = year ? parseInt(year as string, 10) : undefined;
    if (year && isNaN(yearNum!)) {
      return res.status(400).json({
        status: 'error',
        message: 'year must be a valid number',
      });
    }

    const data = await reportsService.getCatchBySpecies(vesselId, yearNum);
    return res.json({ status: 'success', data });
  } catch (err) {
    next(err);
  }
};
