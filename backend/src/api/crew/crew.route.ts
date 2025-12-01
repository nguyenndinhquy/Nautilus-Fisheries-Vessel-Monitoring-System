import { Router } from 'express';
import { validate } from '../../core/middlewares/validation.middleware';
import { createCrewSchema, updateCrewSchema, getCrewSchema, addCertificateSchema } from './crew.validation';
import * as crewController from './crew.controller';
import { authenticate, authorize } from '../../core/middlewares/auth.middleware';

const router = Router();

// All crew routes require authentication
router.use(authenticate);

// POST /crew - Create crew
// Allowed: Fleet Owner, Captain, Admin, Government
// Authorization enforced in service layer (checks vessel ownership/captain assignment)
router.post(
  '/',
  authorize(['fleet_owner', 'captain', 'admin', 'government']),
  validate(createCrewSchema),
  crewController.createCrew,
);

// GET /crew - Get all crew
// Allowed: Fleet Owner, Captain, Admin, Government
router.get(
  '/',
  authorize(['fleet_owner', 'captain', 'admin', 'government']),
  validate(getCrewSchema),
  crewController.getAllCrew,
);

// GET /crew/:id - Get crew by ID
// Allowed: Fleet Owner, Captain, Admin, Government
router.get(
  '/:id',
  authorize(['fleet_owner', 'captain', 'admin', 'government']),
  crewController.getCrewById,
);

// PUT /crew/:id - Update crew
// Allowed: Admin, Government
router.put(
  '/:id',
  authorize(['admin', 'government']),
  validate(updateCrewSchema),
  crewController.updateCrew,
);

// DELETE /crew/:id - Delete crew
// Allowed: Admin, Government
router.delete(
  '/:id',
  authorize(['admin', 'government']),
  crewController.deleteCrew,
);

// POST /crew/:id/certificate - Add certificate to crew
// Allowed: Fleet Owner, Captain, Admin, Government
router.post(
  '/:id/certificate',
  authorize(['fleet_owner', 'captain', 'admin', 'government']),
  validate(addCertificateSchema),
  crewController.addCertificate,
);

// GET /crew/:id/certificates - Get certificates for crew
// Allowed: Authenticated users
router.get(
  '/:id/certificates',
  crewController.getCertificates,
);

// GET /crew/:id/assignments - Get crew assignments (trips)
// Allowed: Authenticated users
router.get(
  '/:id/assignments',
  crewController.getCrewAssignments,
);

export default router;
