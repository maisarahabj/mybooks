import { Router } from 'express';

import {
  createPhysicalLoan,
  preparePhysicalLoan,
  scanPhysicalCopy,
} from '../controllers/loan_controller.js';

const router = Router();

router.post('/physical/prepare', preparePhysicalLoan);
router.post('/physical/scan', scanPhysicalCopy);
router.post('/physical', createPhysicalLoan);

export default router;
