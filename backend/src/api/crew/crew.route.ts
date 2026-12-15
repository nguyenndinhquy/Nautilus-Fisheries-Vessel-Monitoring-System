import { Router } from 'express';
import { validate } from '../../core/middlewares/validation.middleware';
import { createCrewSchema, updateCrewSchema, getCrewSchema, addCertificateSchema } from './crew.validation';
import * as crewController from './crew.controller';
import { authenticate, authorize } from '../../core/middlewares/auth.middleware';
import { upload } from '../../core/config/upload.config';

const router = Router();

// All crew routes require authentication
router.use(authenticate);

/**
 * @openapi
 * /crew:
 *   post:
 *     tags:
 *       - Crew
 *     summary: Create crew member
 *     description: Create a new crew member with optional photo and ID document uploads
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         multipart/form-data:
 *           schema:
 *             type: object
 *             required:
 *               - fullName
 *             properties:
 *               fullName:
 *                 type: string
 *                 description: Full name of crew member
 *               citizenId:
 *                 type: string
 *                 description: Citizen ID number
 *               dateOfBirth:
 *                 type: string
 *                 format: date
 *               phone:
 *                 type: string
 *               address:
 *                 type: string
 *               roleOnVessel:
 *                 type: string
 *                 description: Role on vessel (e.g., Thuyền trưởng, Thủy thủ)
 *               certificationNumber:
 *                 type: string
 *               photoFile:
 *                 type: string
 *                 format: binary
 *                 description: Photo of crew member
 *               idDocumentFile:
 *                 type: string
 *                 format: binary
 *                 description: ID document scan
 *     responses:
 *       201:
 *         description: Crew member created successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: string
 *                   example: "success"
 *                 data:
 *                   $ref: '#/components/schemas/Crew'
 *       400:
 *         description: Validation error
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ValidationError'
 *       401:
 *         description: Unauthorized
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 */
router.post(
  '/',
  authorize(['fleet_owner', 'captain', 'admin', 'government']),
  upload.fields([
    { name: 'photoFile', maxCount: 1 },
    { name: 'idDocumentFile', maxCount: 1 }
  ]),
  validate(createCrewSchema),
  crewController.createCrew,
);

/**
 * @openapi
 * /crew:
 *   get:
 *     tags:
 *       - Crew
 *     summary: Get all crew members
 *     description: Retrieve list of crew members with optional filters
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: query
 *         name: vesselId
 *         schema:
 *           type: string
 *           format: uuid
 *         description: Filter by vessel ID
 *       - in: query
 *         name: roleOnVessel
 *         schema:
 *           type: string
 *         description: Filter by role
 *       - in: query
 *         name: page
 *         schema:
 *           type: integer
 *           default: 1
 *         description: Page number
 *       - in: query
 *         name: limit
 *         schema:
 *           type: integer
 *           default: 10
 *         description: Items per page
 *     responses:
 *       200:
 *         description: Crew members retrieved successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: string
 *                   example: "success"
 *                 data:
 *                   type: array
 *                   items:
 *                     $ref: '#/components/schemas/Crew'
 *                 pagination:
 *                   type: object
 *                   properties:
 *                     page:
 *                       type: integer
 *                     limit:
 *                       type: integer
 *                     total:
 *                       type: integer
 *       401:
 *         description: Unauthorized
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 */
router.get(
  '/',
  authorize(['fleet_owner', 'captain', 'admin', 'government']),
  validate(getCrewSchema),
  crewController.getAllCrew,
);

/**
 * @openapi
 * /crew/{id}:
 *   get:
 *     tags:
 *       - Crew
 *     summary: Get crew member by ID
 *     description: Retrieve detailed information of a specific crew member
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: string
 *           format: uuid
 *         description: Crew member ID
 *     responses:
 *       200:
 *         description: Crew member retrieved successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: string
 *                   example: "success"
 *                 data:
 *                   $ref: '#/components/schemas/Crew'
 *       404:
 *         description: Crew member not found
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 *       401:
 *         description: Unauthorized
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 */
router.get(
  '/:id',
  authorize(['fleet_owner', 'captain', 'admin', 'government']),
  crewController.getCrewById,
);

/**
 * @openapi
 * /crew/{id}:
 *   put:
 *     tags:
 *       - Crew
 *     summary: Update crew member
 *     description: Update crew member information with optional new photo/document uploads
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: string
 *           format: uuid
 *         description: Crew member ID
 *     requestBody:
 *       required: true
 *       content:
 *         multipart/form-data:
 *           schema:
 *             type: object
 *             properties:
 *               fullName:
 *                 type: string
 *               citizenId:
 *                 type: string
 *               dateOfBirth:
 *                 type: string
 *                 format: date
 *               phone:
 *                 type: string
 *               address:
 *                 type: string
 *               roleOnVessel:
 *                 type: string
 *               certificationNumber:
 *                 type: string
 *               photoFile:
 *                 type: string
 *                 format: binary
 *               idDocumentFile:
 *                 type: string
 *                 format: binary
 *     responses:
 *       200:
 *         description: Crew member updated successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: string
 *                   example: "success"
 *                 data:
 *                   $ref: '#/components/schemas/Crew'
 *       404:
 *         description: Crew member not found
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 *       401:
 *         description: Unauthorized
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 */
router.put(
  '/:id',
  authorize(['admin', 'government', 'fleet_owner', 'captain']),
  upload.fields([
    { name: 'photoFile', maxCount: 1 },
    { name: 'idDocumentFile', maxCount: 1 }
  ]),
  validate(updateCrewSchema),
  crewController.updateCrew,
);

/**
 * @openapi
 * /crew/{id}:
 *   delete:
 *     tags:
 *       - Crew
 *     summary: Delete crew member
 *     description: Delete a crew member (Admin/Government only)
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: string
 *           format: uuid
 *         description: Crew member ID
 *     responses:
 *       200:
 *         description: Crew member deleted successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: string
 *                   example: "success"
 *                 message:
 *                   type: string
 *                   example: "Crew member deleted successfully"
 *       404:
 *         description: Crew member not found
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 *       401:
 *         description: Unauthorized
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 *       403:
 *         description: Forbidden - Admin/Government only
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 */
router.delete(
  '/:id',
  authorize(['admin', 'government']),
  crewController.deleteCrew,
);

/**
 * @openapi
 * /crew/{id}/certificate:
 *   post:
 *     tags:
 *       - Crew
 *     summary: Add certificate to crew member
 *     description: Add a new certificate/license to a crew member
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: string
 *           format: uuid
 *         description: Crew member ID
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required:
 *               - certificateType
 *             properties:
 *               certificateType:
 *                 type: string
 *                 description: Type of certificate (e.g., Bằng thuyền trưởng, Chứng chỉ an toàn)
 *               certificateNumber:
 *                 type: string
 *               issueDate:
 *                 type: string
 *                 format: date
 *               expiryDate:
 *                 type: string
 *                 format: date
 *               issuingAuthority:
 *                 type: string
 *               documentUrl:
 *                 type: string
 *           example:
 *             certificateType: "Bằng thuyền trưởng hạng 3"
 *             certificateNumber: "BT-12345"
 *             issueDate: "2023-01-15"
 *             expiryDate: "2028-01-15"
 *             issuingAuthority: "Cục Hàng hải Việt Nam"
 *     responses:
 *       201:
 *         description: Certificate added successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: string
 *                   example: "success"
 *                 data:
 *                   $ref: '#/components/schemas/CrewCertificate'
 *       404:
 *         description: Crew member not found
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 *       401:
 *         description: Unauthorized
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 */
router.post(
  '/:id/certificate',
  authorize(['fleet_owner', 'captain', 'admin', 'government']),
  validate(addCertificateSchema),
  crewController.addCertificate,
);

/**
 * @openapi
 * /crew/{id}/certificates:
 *   get:
 *     tags:
 *       - Crew
 *     summary: Get crew member certificates
 *     description: Retrieve all certificates for a specific crew member
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: string
 *           format: uuid
 *         description: Crew member ID
 *     responses:
 *       200:
 *         description: Certificates retrieved successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: string
 *                   example: "success"
 *                 data:
 *                   type: array
 *                   items:
 *                     $ref: '#/components/schemas/CrewCertificate'
 *       404:
 *         description: Crew member not found
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 *       401:
 *         description: Unauthorized
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 */
router.get(
  '/:id/certificates',
  crewController.getCertificates,
);

/**
 * @openapi
 * /crew/{id}/assignments:
 *   get:
 *     tags:
 *       - Crew
 *     summary: Get crew assignments
 *     description: Retrieve trip assignments for a specific crew member
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: string
 *           format: uuid
 *         description: Crew member ID
 *     responses:
 *       200:
 *         description: Assignments retrieved successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: string
 *                   example: "success"
 *                 data:
 *                   type: array
 *                   items:
 *                     type: object
 *                     properties:
 *                       tripId:
 *                         type: string
 *                         format: uuid
 *                       role:
 *                         type: string
 *                       joinDate:
 *                         type: string
 *                         format: date
 *                       leaveDate:
 *                         type: string
 *                         format: date
 *       404:
 *         description: Crew member not found
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 *       401:
 *         description: Unauthorized
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/ErrorResponse'
 */
router.get(
  '/:id/assignments',
  crewController.getCrewAssignments,
);

export default router;
