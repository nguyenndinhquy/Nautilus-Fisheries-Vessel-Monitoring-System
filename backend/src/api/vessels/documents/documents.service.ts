import * as documentsRepo from './documents.repository';
import AppError from '../../../core/errors/AppError';
import prisma from '../../../core/config/db.config';

interface UploadDocumentInput {
  vesselId: string;
  tripId?: string;
  documentType: string;
  documentNumber?: string;
  fileUrl?: string;
  fileName?: string;
  fileSizeBytes?: number;
  mimeType?: string;
  submittedBy: string;
  expiryDate?: string;
}

/**
 * Upload document
 */
export async function uploadDocument(data: UploadDocumentInput) {
  // Verify vessel exists
  const vessel = await prisma.vessel.findUnique({
    where: { id: data.vesselId },
  });

  if (!vessel) {
    throw new AppError('Không tìm thấy tàu', 404);
  }

  // Verify trip exists if tripId provided
  if (data.tripId) {
    const trip = await prisma.trip.findUnique({
      where: { id: data.tripId },
    });

    if (!trip) {
      throw new AppError('Không tìm thấy chuyến đi', 404);
    }

    if (trip.vesselId !== data.vesselId) {
      throw new AppError('Chuyến đi không thuộc về tàu này', 400);
    }
  }

  const document = await documentsRepo.createDocument({
    vesselId: data.vesselId,
    tripId: data.tripId,
    documentType: data.documentType,
    documentNumber: data.documentNumber,
    fileUrl: data.fileUrl,
    fileName: data.fileName,
    fileSizeBytes: data.fileSizeBytes,
    mimeType: data.mimeType,
    submittedBy: data.submittedBy,
    expiryDate: data.expiryDate ? new Date(data.expiryDate) : undefined,
  });

  return document;
}

/**
 * Get documents by vessel
 */
export async function getDocumentsByVessel(vesselId: string) {
  // Verify vessel exists
  const vessel = await prisma.vessel.findUnique({
    where: { id: vesselId },
  });

  if (!vessel) {
    throw new AppError('Không tìm thấy tàu', 404);
  }

  const documents = await documentsRepo.getDocumentsByVessel(vesselId);
  return documents;
}

/**
 * Approve document
 */
export async function approveDocument(documentId: string, reviewedBy: string, reviewNotes?: string) {
  const existingDoc = await documentsRepo.getDocumentById(documentId);

  if (!existingDoc) {
    throw new AppError('Không tìm thấy tài liệu', 404);
  }

  if (existingDoc.status !== 'pending') {
    throw new AppError(`Tài liệu đã được ${existingDoc.status === 'approved' ? 'phê duyệt' : 'từ chối'}`, 400);
  }

  const document = await documentsRepo.updateDocumentStatus({
    documentId,
    status: 'approved',
    reviewedBy,
    reviewNotes,
  });

  return document;
}

/**
 * Reject document
 */
export async function rejectDocument(documentId: string, reviewedBy: string, reviewNotes?: string) {
  const existingDoc = await documentsRepo.getDocumentById(documentId);

  if (!existingDoc) {
    throw new AppError('Không tìm thấy tài liệu', 404);
  }

  if (existingDoc.status !== 'pending') {
    throw new AppError(`Tài liệu đã được ${existingDoc.status === 'approved' ? 'phê duyệt' : 'từ chối'}`, 400);
  }

  const document = await documentsRepo.updateDocumentStatus({
    documentId,
    status: 'rejected',
    reviewedBy,
    reviewNotes,
  });

  return document;
}

/**
 * Get expiring documents
 */
export async function getExpiringDocuments(daysAhead: number = 30) {
  const documents = await documentsRepo.getExpiringDocuments(daysAhead);
  return documents;
}
