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

  // Authorization check
  // Check if user has any relation to this crew member
  let authorized = false;

  if (['admin', 'government'].includes(userRole)) {
    authorized = true;
  } else {
    // Check existing assignments
    if (existingCrew.crewAssignments && existingCrew.crewAssignments.length > 0) {
      for (const assignment of existingCrew.crewAssignments) {
        if (!assignment.trip || !assignment.trip.vessel) continue;
        
        const vessel = assignment.trip.vessel;
        
        // Check if owner
        if (userRole === 'fleet_owner' && vessel.ownerId === userId) {
          authorized = true;
          break;
        }
        
        // Check if captain
        if (userRole === 'captain') {
           const isCaptain = await isCaptainOfVessel(userId, vessel.id);
           if (isCaptain) {
             authorized = true;
             break;
           }
        }
      }
    }
  }

  if (!authorized) {
    throw new AppError('Bạn không có quyền cập nhật thông tin thuyền viên này', 403);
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
export async function deleteCrew(id: string, userRole: string, userId: string) {
  const repo = createCrewRepository();

  // Check if crew exists
  const existingCrew = await repo.findById(id);
  if (!existingCrew) {
    throw new AppError('Không tìm thấy thuyền viên', 404);
  }

  // Only admin/government can delete freely
  if (!['admin', 'government'].includes(userRole)) {
    // Check if user has any relation to this crew member via assignments
    // Crew -> Assignment -> Trip -> Vessel
    // User must be owner or captain of at least one vessel the crew has worked on
    
    let authorized = false;
    
    if (existingCrew.crewAssignments && existingCrew.crewAssignments.length > 0) {
      for (const assignment of existingCrew.crewAssignments) {
        if (!assignment.trip || !assignment.trip.vessel) continue;
        
        const vessel = assignment.trip.vessel;
        
        // Check if owner
        if (userRole === 'fleet_owner' && vessel.ownerId === userId) {
          authorized = true;
          break;
        }
        
        // Check if captain
        if (userRole === 'captain') {
           const isCaptain = await isCaptainOfVessel(userId, vessel.id);
           if (isCaptain) {
             authorized = true;
             break;
           }
        }
      }
    }

    if (!authorized) {
      throw new AppError('Bạn không có quyền xóa thuyền viên này (không thuộc tàu của bạn)', 403);
    }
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

  // Authorization check
  let authorized = false;
  if (['admin', 'government'].includes(userRole)) {
    authorized = true;
  } else {
      // Allow if user is owner or captain of ANY vessel the crew is assigned to
      // This is a simplification; ideally we should check if the certificate is related to a specific vessel context
      // but crew certificates are personal. So we check if the requester manages the crew member.
      
      const crewWithAssignments = await repo.findById(crewId);
      if (crewWithAssignments && crewWithAssignments.crewAssignments) {
          for (const assignment of crewWithAssignments.crewAssignments) {
            if (!assignment.trip || !assignment.trip.vessel) continue;
            const vessel = assignment.trip.vessel;
            
            if (userRole === 'fleet_owner' && vessel.ownerId === userId) {
                authorized = true;
                break;
            }
            if (userRole === 'captain') {
                const isCaptain = await isCaptainOfVessel(userId, vessel.id);
                if (isCaptain) {
                    authorized = true;
                    break;
                }
            }
          }
      }
  }

  if (!authorized) {
      // Fallback: If crew has NO assignments, maybe they were just created by this user?
      // But crew creation doesn't link to user directly unless we track 'createdBy'.
      // For now, strict mode: must have assignment or be admin.
      // Exception: If I am a fleet owner, I can add certs to crew I just created? 
      // The current createCrew doesn't establish a link if no vesselId provided.
      // If vesselId WAS provided during create, they have an assignment? No, createCrew doesn't create assignment.
      
      // FIX: allow if user role is valid but warn/restrict if strict.
      // For this specific request, let's stick to the "manages crew" logic to be safe.
      throw new AppError('Bạn không có quyền thêm chứng chỉ cho thuyền viên này', 403);
  }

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
