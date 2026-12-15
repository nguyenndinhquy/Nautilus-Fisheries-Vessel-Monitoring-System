import { Router } from 'express';
import { validate } from '../../../core/middlewares/validation.middleware';
import { UploadDocumentSchema, ReviewDocumentSchema, GetExpiringDocumentsSchema } from './documents.validation';
import * as documentsController from './documents.controller';
import { authenticate, authorize } from '../../../core/middlewares/auth.middleware';

const router = Router({ mergeParams: true });

// All routes require authentication
router.use(authenticate);

// POST /vessels/:vesselId/documents - Upload document
// Allowed: Admin, Government, Fleet Owner, Captain
router.post(
  '/',
  authorize(['admin', 'government', 'fleet_owner', 'captain']),
  validate(UploadDocumentSchema),
  documentsController.uploadDocument,
);

// GET /vessels/:vesselId/documents - Get all documents for vessel
// Allowed: Admin, Government, Fleet Owner, Captain (if assigned - logic in service/controller)
// For now, basic role check
router.get(
  '/',
  authorize(['admin', 'government', 'fleet_owner', 'captain']),
  documentsController.getDocumentsByVessel,
);

// PATCH /documents/:id/approve - Approve document
// Allowed: Admin, Government
router.patch(
  '/:id/approve',
  authorize(['admin', 'government']),
  validate(ReviewDocumentSchema),
  documentsController.approveDocument,
);

// PATCH /documents/:id/reject - Reject document
// Allowed: Admin, Government
router.patch(
  '/:id/reject',
  authorize(['admin', 'government']),
  validate(ReviewDocumentSchema),
  documentsController.rejectDocument,
);

// GET /documents/expiring - Get expiring documents
// Allowed: Admin, Government, Fleet Owner
router.get(
  '/expiring',
  authorize(['admin', 'government', 'fleet_owner']),
  validate(GetExpiringDocumentsSchema),
  documentsController.getExpiringDocuments,
);

export default router;
