import { createCrewRepository } from './crew.repository';
import { isCaptainOfVessel } from '../../core/middlewares/captain-auth.middleware';
import AppError from '../../core/errors/AppError';
import prisma from '../../core/config/db.config';

export interface CreateCrewBody {
  fullName: string;
  citizenId?: string;
  dateOfBirth?: Date | string;
  phone?: string;
  address?: string;
  roleOnVessel?: string;
  certificationNumber?: string;
  photoUrl?: string;
  idDocumentUrl?: string;
}

export interface UpdateCrewBody extends Partial<CreateCrewBody> {}

export interface AddCertificateBody {
  certificateType: string;
  certificateNumber?: string;
  issueDate?: Date | string;
  expiryDate?: Date | string;
  issuingAuthority?: string;
  documentUrl?: string;
}

/**
 * Check if user can manage crew
 * Returns true if user is vessel owner, captain, or admin/government
 */
async function canManageCrew(userId: string, vesselId: string | undefined, userRole: string): Promise<boolean> {
  // Admin and government always have access
  if (['admin', 'government'].includes(userRole)) {
    return true;
  }

  // If no vesselId provided, only admin/gov can manage
  if (!vesselId) {
    return false;
  }

  // Check if user is vessel owner
  const vessel = await prisma.vessel.findUnique({
    where: { id: vesselId },
  });

  if (!vessel) {
    throw new AppError('Không tìm thấy tàu', 404);
  }

  if (vessel.ownerId === userId) {
    return true;
  }

  // Check if user is assigned captain
  const isCaptain = await isCaptainOfVessel(userId, vesselId);
  return isCaptain;
}

/**
 * Create crew member
 */
export async function createCrew(data: CreateCrewBody, userId: string, userRole: string, vesselId?: string) {
  const repo = createCrewRepository();

  // Authorization check
  const canManage = await canManageCrew(userId, vesselId, userRole);
  if (!canManage) {
    throw new AppError('Bạn không có quyền tạo thuyền viên', 403);
  }

  // Check if citizenId already exists
  if (data.citizenId) {
    const existing = await prisma.crew.findUnique({
      where: { citizenId: data.citizenId },
    });

    if (existing) {
      throw new AppError(`Thuyền viên với CCCD ${data.citizenId} đã tồn tại`, 409);
    }
  }

  const crew = await repo.create({
    fullName: data.fullName,
    citizenId: data.citizenId,
    dateOfBirth: data.dateOfBirth ? new Date(data.dateOfBirth) : undefined,
    phone: data.phone,
    address: data.address,
    roleOnVessel: data.roleOnVessel,
    certificationNumber: data.certificationNumber,
    photoUrl: data.photoUrl,
    idDocumentUrl: data.idDocumentUrl,
  });

  return crew;
}

/**
 * Get crew by ID
 */
export async function getCrewById(id: string) {
  const repo = createCrewRepository();
  const crew = await repo.findById(id);

  if (!crew) {
    throw new AppError('Không tìm thấy thuyền viên', 404);
  }

  return crew;
}

/**
 * Get all crew members
 */
export async function getAllCrew(query: { search?: string; limit?: number; offset?: number }) {
  const repo = createCrewRepository();
  const crew = await repo.findAll(query);
  const total = await repo.count(query);

  return {
    items: crew,
    total,
    limit: query.limit || 20,
    offset: query.offset || 0,
  };
}

/**
 * Update crew member
 */
export async function updateCrew(id: string, data: UpdateCrewBody, userId: string, userRole: string) {
  const repo = createCrewRepository();

  // Check if crew exists
  const existingCrew = await repo.findById(id);
  if (!existingCrew) {
    throw new AppError('Không tìm thấy thuyền viên', 404);
  }

  // Admin/government can always update
  // TODO: Could add createdBy tracking to allow creator to update
  if (!['admin', 'government'].includes(userRole)) {
    throw new AppError('Bạn không có quyền cập nhật thuyền viên', 403);
  }

  const updateData: any = {};
  if (data.fullName !== undefined) updateData.fullName = data.fullName;
  if (data.citizenId !== undefined) updateData.citizenId = data.citizenId;
  if (data.dateOfBirth !== undefined) updateData.dateOfBirth = new Date(data.dateOfBirth);
  if (data.phone !== undefined) updateData.phone = data.phone;
  if (data.address !== undefined) updateData.address = data.address;
  if (data.roleOnVessel !== undefined) updateData.roleOnVessel = data.roleOnVessel;
  if (data.certificationNumber !== undefined) updateData.certificationNumber = data.certificationNumber;
  if (data.photoUrl !== undefined) updateData.photoUrl = data.photoUrl;
  if (data.idDocumentUrl !== undefined) updateData.idDocumentUrl = data.idDocumentUrl;

  const updatedCrew = await repo.update(id, updateData);
  return updatedCrew;
}

/**
 * Delete crew member
 */
export async function deleteCrew(id: string, userRole: string) {
  const repo = createCrewRepository();

  // Check if crew exists
  const existingCrew = await repo.findById(id);
  if (!existingCrew) {
    throw new AppError('Không tìm thấy thuyền viên', 404);
  }

  // Only admin/government can delete
  if (!['admin', 'government'].includes(userRole)) {
    throw new AppError('Bạn không có quyền xóa thuyền viên', 403);
  }

  await repo.delete(id);
  return { message: 'Xóa thuyền viên thành công' };
}

/**
 * Add certificate to crew
 */
export async function addCertificate(crewId: string, data: AddCertificateBody, userId: string, userRole: string) {
  const repo = createCrewRepository();

  // Verify crew exists
  const crew = await repo.findById(crewId);
  if (!crew) {
    throw new AppError('Không tìm thấy thuyền viên', 404);
  }

  //  Authorization check (admin/gov or owner/captain)
  // For simplicity, allowing authenticated users for now
  // TODO: Add vessel-based authorization if needed

  const certificate = await repo.addCertificate({
    crewId,
    certificateType: data.certificateType,
    certificateNumber: data.certificateNumber,
    issueDate: data.issueDate ? new Date(data.issueDate) : undefined,
    expiryDate: data.expiryDate ? new Date(data.expiryDate) : undefined,
    issuingAuthority: data.issuingAuthority,
    documentUrl: data.documentUrl,
    status: 'valid',
  });

  return certificate;
}

/**
 * Get certificates for crew
 */
export async function getCertificates(crewId: string) {
  const repo = createCrewRepository();

  // Verify crew exists
  const crew = await repo.findById(crewId);
  if (!crew) {
    throw new AppError('Không tìm thấy thuyền viên', 404);
  }

  const certificates = await repo.getCertificates(crewId);
  return certificates;
}

/**
 * Get crew assignments (trips)
 */
export async function getCrewAssignments(crewId: string) {
  const repo = createCrewRepository();

  // Verify crew exists
  const crew = await repo.findById(crewId);
  if (!crew) {
    throw new AppError('Không tìm thấy thuyền viên', 404);
  }

  const assignments = await repo.getAssignments(crewId);
  return assignments;
}
