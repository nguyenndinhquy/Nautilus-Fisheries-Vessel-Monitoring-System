import { Router } from 'express';
import * as reportsController from './reports.controller';
import { authenticate } from '../../core/middlewares/auth.middleware';

const router = Router();

// All routes require authentication
router.use(authenticate);

/**
 * GET /api/reports/catch-by-species
 * Get catch distribution by species for visualization
 * Query params: vesselId (required), year (optional, defaults to current year)
 */
router.get('/catch-by-species', reportsController.getCatchBySpecies);

export default router;
