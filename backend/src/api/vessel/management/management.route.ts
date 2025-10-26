import { Router } from 'express';
import * as controller from './management.controller';
// import { validate } from '../../../core/middlewares/validation.middleware';
// import { createVesselSchema } from './management.validation';

const router = Router();

// router.post('/', validate(createVesselSchema), controller.createVessel);
// router.get('/', controller.getVessels);
// router.get('/:id', controller.getVesselById);
// router.put('/:id', controller.updateVessel);
// router.delete('/:id', controller.deleteVessel);

export default router;
