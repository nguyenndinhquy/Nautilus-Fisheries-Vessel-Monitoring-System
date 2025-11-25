import { Router } from 'express';
import { validate } from '../../../core/middlewares/validation.middleware';
import { UploadDocumentSchema, ReviewDocumentSchema, GetExpiringDocumentsSchema } from './documents.validation';
import * as documentsController from './documents.controller';

const router = Router({ mergeParams: true });

// POST /vessels/:vesselId/documents - Upload document
router.post('/', validate(UploadDocumentSchema), documentsController.uploadDocument);

// GET /vessels/:vesselId/documents - Get all documents for vessel
router.get('/', documentsController.getDocumentsByVessel);

// PATCH /documents/:id/approve - Approve document
router.patch('/:id/approve', validate(ReviewDocumentSchema), documentsController.approveDocument);

// PATCH /documents/:id/reject - Reject document
router.patch('/:id/reject', validate(ReviewDocumentSchema), documentsController.rejectDocument);

// GET /documents/expiring - Get expiring documents
router.get('/expiring', validate(GetExpiringDocumentsSchema), documentsController.getExpiringDocuments);

export default router;
