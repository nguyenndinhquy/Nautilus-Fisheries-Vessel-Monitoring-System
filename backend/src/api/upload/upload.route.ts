import { Router } from 'express';
import { upload } from '../../core/config/upload.config';
import { uploadFile } from './upload.controller';
import { authenticate } from '../../core/middlewares/auth.middleware';

const router = Router();

// All upload routes require authentication
router.use(authenticate);

// POST /api/upload - Upload single file
router.post('/', upload.single('file'), uploadFile);

export default router;
