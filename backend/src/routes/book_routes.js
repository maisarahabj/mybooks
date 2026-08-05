import { Router } from 'express';

import {
  getBookDetails,
  searchBooks,
} from '../controllers/book_controller.js';

const router = Router();

router.get('/search', searchBooks);
router.get('/:bookId/details', getBookDetails);

export default router;
