import { Router } from 'express';
import managementRoutes from './management/management.route';
import trackingRoutes from './tracking/tracking.route';
import documentRoutes from './documents/documents.route';

const router = Router();

router.use('/management', managementRoutes);
router.use('/tracking', trackingRoutes);
router.use('/documents', documentRoutes);

export default router;
