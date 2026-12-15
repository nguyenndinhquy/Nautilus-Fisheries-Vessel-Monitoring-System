import { Router } from 'express';
import * as speciesController from './species.controller';
import { authenticate } from '../../../core/middlewares/auth.middleware';

const router = Router();

/**
 * @route GET /api/species
 * @desc Get all species (master data for dropdown)
 * @access Public (no auth needed for master data)
 */
router.get('/', speciesController.getAllSpecies);

/**
 * @route GET /api/species/:code
 * @desc Get species by code
 * @access Public
 */
router.get('/:code', speciesController.getSpeciesByCode);

export default router;
