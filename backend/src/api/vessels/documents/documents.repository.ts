import prisma from '../../../core/config/db.config';
import { DocumentStatus } from '@prisma/client';

interface CreateDocumentParams {
  vesselId: string;
  tripId?: string;
  documentType: string;
  documentNumber?: string;
  fileUrl?: string;
  fileName?: string;
  fileSizeBytes?: number;
  mimeType?: string;
  submittedBy: string;
  expiryDate?: Date;
}

interface UpdateDocumentStatusParams {
  documentId: string;
  status: DocumentStatus;
  reviewedBy: string;
  reviewNotes?: string;
}

/**
 * Create document record
 */
export async function createDocument(params: CreateDocumentParams) {
  return prisma.document.create({
    data: {
      vesselId: params.vesselId,
      tripId: params.tripId,
      documentType: params.documentType,
      documentNumber: params.documentNumber,
      fileUrl: (params.fileUrl ?? null) as any,
      fileName: params.fileName,
      fileSizeBytes: params.fileSizeBytes ? BigInt(params.fileSizeBytes) : undefined,
      mimeType: params.mimeType,
      submittedBy: params.submittedBy,
      expiryDate: params.expiryDate,
      status: 'pending',
    },
    include: {
      vessel: {
        select: {
          vesselCode: true,
          vesselName: true,
        },
      },
      submitter: {
        select: {
          username: true,
          email: true,
        },
      },
    },
  });
}

/**
 * Get document by ID
 */
export async function getDocumentById(documentId: string) {
  return prisma.document.findUnique({
    where: { id: documentId },
    include: {
      vessel: {
        select: {
          vesselCode: true,
          vesselName: true,
        },
      },
      trip: {
        select: {
          tripCode: true,
        },
      },
      submitter: {
        select: {
          username: true,
          email: true,
        },
      },
      reviewer: {
        select: {
          username: true,
          email: true,
        },
      },
    },
  });
}

/**
 * Get all documents for a vessel
 */
export async function getDocumentsByVessel(vesselId: string) {
  return prisma.document.findMany({
    where: { vesselId },
    orderBy: {
      submittedAt: 'desc',
    },
    include: {
      submitter: {
        select: {
          username: true,
        },
      },
      reviewer: {
        select: {
          username: true,
        },
      },
    },
  });
}

/**
 * Update document status (approve/reject)
 */
export async function updateDocumentStatus(params: UpdateDocumentStatusParams) {
  return prisma.document.update({
    where: { id: params.documentId },
    data: {
      status: params.status,
      reviewedBy: params.reviewedBy,
      reviewedAt: new Date(),
      reviewNotes: params.reviewNotes,
    },
    include: {
      vessel: {
        select: {
          vesselCode: true,
          vesselName: true,
        },
      },
      reviewer: {
        select: {
          username: true,
        },
      },
    },
  });
}

/**
 * Get expiring documents (within N days)
 */
export async function getExpiringDocuments(daysAhead: number = 30) {
  const today = new Date();
  const futureDate = new Date();
  futureDate.setDate(today.getDate() + daysAhead);

  return prisma.document.findMany({
    where: {
      expiryDate: {
        gte: today,
        lte: futureDate,
      },
      status: {
        in: ['approved', 'pending'],
      },
    },
    orderBy: {
      expiryDate: 'asc',
    },
    include: {
      vessel: {
        select: {
          vesselCode: true,
          vesselName: true,
          owner: {
            select: {
              username: true,
              email: true,
              phone: true,
            },
          },
        },
      },
    },
  });
}

/**
 * Get documents by status
 */
export async function getDocumentsByStatus(status: DocumentStatus) {
  return prisma.document.findMany({
    where: { status },
    orderBy: {
      submittedAt: 'desc',
    },
    include: {
      vessel: {
        select: {
          vesselCode: true,
          vesselName: true,
        },
      },
      submitter: {
        select: {
          username: true,
        },
      },
    },
  });
}
