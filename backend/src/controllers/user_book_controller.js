import { pool } from '../config/database.js';

function readText(value) {
  return typeof value === 'string' ? value.trim() : '';
}

export async function getSavedBooks(req, res, next) {
  try {
    const userId = readText(req.params.userId);

    if (!userId) {
      return res.status(400).json({
        message: 'user_id is required.',
      });
    }

    const [rows] = await pool.execute(
      `SELECT
          sb.user_id,
          sb.book_id,
          sb.saved_at,
          b.title,
          b.author,
          b.genre,
          b.category,
          b.isbn,
          b.publisher,
          b.publication_date,
          b.binding_type,
          b.language_code,
          b.description,
          b.average_rating,
          b.cover_image_path
       FROM SAVED_BOOK AS sb
       INNER JOIN BOOK AS b
         ON b.book_id = sb.book_id
       WHERE sb.user_id = ?
       ORDER BY sb.saved_at DESC`,
      [userId],
    );

    return res.status(200).json({
      saved_books: rows,
    });
  } catch (error) {
    return next(error);
  }
}

export async function saveBook(req, res, next) {
  try {
    const userId = readText(req.params.userId);
    const bookId = readText(req.body?.book_id);

    if (!userId || !bookId) {
      return res.status(400).json({
        message: 'user_id and book_id are required.',
      });
    }

    await pool.execute(
      `INSERT INTO SAVED_BOOK (user_id, book_id, saved_at)
       VALUES (?, ?, CURRENT_TIMESTAMP)
       ON DUPLICATE KEY UPDATE saved_at = saved_at`,
      [userId, bookId],
    );

    const [rows] = await pool.execute(
      `SELECT user_id, book_id, saved_at
       FROM SAVED_BOOK
       WHERE user_id = ? AND book_id = ?
       LIMIT 1`,
      [userId, bookId],
    );

    return res.status(200).json({
      message: 'Book saved successfully.',
      saved_book: rows[0],
    });
  } catch (error) {
    if (error?.code === 'ER_NO_REFERENCED_ROW_2') {
      return res.status(404).json({
        message: 'The user or book does not exist.',
      });
    }

    return next(error);
  }
}

export async function removeSavedBook(req, res, next) {
  try {
    const userId = readText(req.params.userId);
    const bookId = readText(req.params.bookId);

    if (!userId || !bookId) {
      return res.status(400).json({
        message: 'user_id and book_id are required.',
      });
    }

    const [result] = await pool.execute(
      `DELETE FROM SAVED_BOOK
       WHERE user_id = ? AND book_id = ?`,
      [userId, bookId],
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        message: 'The book is not in this user’s Saved Books.',
      });
    }

    return res.status(200).json({
      message: 'Book removed from Saved Books.',
      user_id: userId,
      book_id: bookId,
    });
  } catch (error) {
    return next(error);
  }
}
