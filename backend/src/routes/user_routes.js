import { Router } from 'express';

import { getMyLibrary } from '../controllers/my_library_controller.js';
import {
  getSavedBooks,
  removeSavedBook,
  saveBook,
} from '../controllers/user_book_controller.js';

const router = Router();

router.get('/:userId/my-library', getMyLibrary);
router.get('/:userId/saved-books', getSavedBooks);
router.post('/:userId/saved-books', saveBook);
router.delete('/:userId/saved-books/:bookId', removeSavedBook);

export default router;
