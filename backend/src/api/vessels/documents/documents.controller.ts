import { Request, Response, NextFunction } from 'express';
import { UploadDocumentBody, ReviewDocumentBody, GetExpiringDocumentsQuery } from './documents.validation';
import * as documentsService from './documents.service';

/**
 * Upload document
 * POST /vessels/:vesselId/documents
 */
export const uploadDocument = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { vesselId } = req.params;
    const payload = req.body as UploadDocumentBody;

    // TODO: Get user ID from req.user after implementing auth middleware
    const submittedBy = '00000000-0000-0000-0000-000000000000'; // Placeholder

    const document = await documentsService.uploadDocument({
      vesselId,
      submittedBy,
      ...payload,
    });

    return res.status(201).json({ status: 'success', data: document });
  } catch (err) {
    next(err);
  }
};

/**
 * Get documents by vessel
 * GET /vessels/:vesselId/documents
 */
export const getDocumentsByVessel = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { vesselId } = req.params;
    const documents = await documentsService.getDocumentsByVessel(vesselId);

    return res.json({ status: 'success', data: documents });
  } catch (err) {
    next(err);
  }
};

/**
 * Approve document
 * PATCH /documents/:id/approve
 */
export const approveDocument = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const payload = req.body as ReviewDocumentBody;

    // TODO: Get user ID from req.user after implementing auth middleware
    const reviewedBy = '00000000-0000-0000-0000-000000000000'; // Placeholder

    const document = await documentsService.approveDocument(id, reviewedBy, payload.reviewNotes);

    return res.json({ status: 'success', data: document });
  } catch (err) {
    next(err);
  }
};

/**
 * Reject document
 * PATCH /documents/:id/reject
 */
export const rejectDocument = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const payload = req.body as ReviewDocumentBody;

    // TODO: Get user ID from req.user after implementing auth middleware
    const reviewedBy = '00000000-0000-0000-0000-000000000000'; // Placeholder

    const document = await documentsService.rejectDocument(id, reviewedBy, payload.reviewNotes);

    return res.json({ status: 'success', data: document });
  } catch (err) {
    next(err);
  }
};

/**
 * Get expiring documents
 * GET /documents/expiring
 */
export const getExpiringDocuments = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const query = req.query as unknown as GetExpiringDocumentsQuery;
    const documents = await documentsService.getExpiringDocuments(query.daysAhead || 30);

    return res.json({ status: 'success', data: documents });
  } catch (err) {
    next(err);
  }
};
