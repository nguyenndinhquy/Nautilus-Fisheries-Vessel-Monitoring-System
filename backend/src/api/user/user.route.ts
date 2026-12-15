import { Router } from 'express';
import { validate } from '../../core/middlewares/validation.middleware';
import { updateUserSchema, createUserSchema, getUsersSchema } from './user.validation';
import * as userController from './user.controller';
import { authenticate, authorize } from '../../core/middlewares/auth.middleware';

const router = Router();

/*Protected*/
router.get('/me', authenticate, (req, res, next) => userController.getProfile(req, res, next));

router.patch('/me', authenticate, validate(updateUserSchema), (req, res, next) =>
  userController.updateProfile(req, res, next),
);

/*Management (Admin/Gov/FleetOwner)*/
router.get(
  '/',
  authenticate,
  authorize(['admin', 'government', 'fleet_owner']),
  validate(getUsersSchema),
  (req, res, next) => userController.getUsers(req, res, next),
);

router.post(
  '/',
  authenticate,
  authorize(['admin', 'government']),
  validate(createUserSchema),
  (req, res, next) => userController.createUser(req, res, next),
);

export default router;
