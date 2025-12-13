import { Request, Response, NextFunction } from 'express';
import * as crewService from './crew.service';
import { CreateCrewBody, UpdateCrewBody, GetCrewQuery, AddCertificateBody } from './crew.validation';

/**
 * Create crew
 */
export const createCrew = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const payload = req.body as CreateCrewBody;
    const userId = req.user?.userId!;
    const userRole = req.user?.role!;
    const vesselId = payload.vesselId; // Optional vessel ID for authorization

    console.log('📁 [CREATE CREW] req.files:', req.files);
    console.log('📝 [CREATE CREW] req.body:', req.body);

    // Handle file uploads
    const files = req.files as { [fieldname: string]: Express.Multer.File[] };
    if (files?.photoFile?.[0]) {
      payload.photoUrl = `/uploads/${files.photoFile[0].filename}`;
      console.log('✅ Photo URL:', payload.photoUrl);
    }
    if (files?.idDocumentFile?.[0]) {
      payload.idDocumentUrl = `/uploads/${files.idDocumentFile[0].filename}`;
      console.log('✅ ID Document URL:', payload.idDocumentUrl);
    }

    const crew = await crewService.createCrew(payload, userId, userRole, vesselId);
    return res.status(201).json({ status: 'success', data: crew });
  } catch (err) {
    next(err);
  }
};

/**
 * Get crew by ID
 */
export const getCrewById = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const crew = await crewService.getCrewById(id);
    return res.json({ status: 'success', data: crew });
  } catch (err) {
    next(err);
  }
};

/**
 * Get all crew
 */
export const getAllCrew = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const query = req.query as unknown as GetCrewQuery;
    const result = await crewService.getAllCrew(query);
    return res.json({ 
      status: 'success', 
      data: result.items,
      pagination: {
        total: result.total,
        limit: result.limit,
        offset: result.offset
      }
    });
  } catch (err) {
    next(err);
  }
};

/** 
 * Update crew
 */
export const updateCrew = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const payload = req.body as UpdateCrewBody;
    const userId = req.user?.userId!;
    const userRole = req.user?.role!;

    // Handle file uploads
    const files = req.files as { [fieldname: string]: Express.Multer.File[] };
    if (files?.photoFile?.[0]) {
      payload.photoUrl = `/uploads/${files.photoFile[0].filename}`;
    }
    if (files?.idDocumentFile?.[0]) {
      payload.idDocumentUrl = `/uploads/${files.idDocumentFile[0].filename}`;
    }

    const crew = await crewService.updateCrew(id, payload, userId, userRole);
    return res.json({ status: 'success', data: crew });
  } catch (err) {
    next(err);
  }
};

/**
 * Delete crew
 */
export const deleteCrew = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const userRole = req.user?.role!;
    const userId = req.user?.userId!;

    const result = await crewService.deleteCrew(id, userRole, userId);
    return res.json({ status: 'success', data: result });
  } catch (err) {
    next(err);
  }
};

/**
 * Add certificate to crew
 */
export const addCertificate = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const payload = req.body as AddCertificateBody;
    const userId = req.user?.userId!;
    const userRole = req.user?.role!;

    const certificate = await crewService.addCertificate(id, payload, userId, userRole);
    return res.status(201).json({ status: 'success', data: certificate });
  } catch (err) {
    next(err);
  }
};

/**
 * Get certificates for crew
 */
export const getCertificates = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const certificates = await crewService.getCertificates(id);
    return res.json({ status: 'success', data: certificates });
  } catch (err) {
    next(err);
  }
};

/**
 * Get crew assignments
 */
export const getCrewAssignments = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { id } = req.params;
    const assignments = await crewService.getCrewAssignments(id);
    return res.json({ status: 'success', data: assignments });
  } catch (err) {
    next(err);
  }
};
