import { pool } from "../config/database.js";

function readRequiredText(value) {
  return typeof value === "string" ? value.trim() : "";
}

export async function getExploreHeader(req, res, next) {
  try {
    const userId = readRequiredText(req.params.userId);

    if (!userId) {
      return res.status(400).json({
        message: "user_id is required.",
      });
    }

    const [[userRows], [borrowedRows], [savedRows]] = await Promise.all([
      pool.execute(
        `SELECT
            user_id,
            full_name,
            student_id,
            profile_image_path
         FROM APP_USER
         WHERE user_id = ?
         LIMIT 1`,
        [userId]
      ),

      pool.execute(
        `SELECT COUNT(*) AS total_books_borrowed
   FROM LOAN
   WHERE user_id = ?
     AND loan_status IN ('active', 'overdue')`,
        [userId]
      ),

      pool.execute(
        `SELECT COUNT(*) AS total_books_saved
         FROM SAVED_BOOK
         WHERE user_id = ?`,
        [userId]
      ),
    ]);

    if (userRows.length === 0) {
      return res.status(404).json({
        message: "User not found.",
      });
    }

    return res.status(200).json({
      user_id: userRows[0].user_id,
      full_name: userRows[0].full_name,
      student_id: userRows[0].student_id,
      profile_image_path: userRows[0].profile_image_path,
      books_borrowed: Number(borrowedRows[0].total_books_borrowed ?? 0),
      books_saved: Number(savedRows[0].total_books_saved ?? 0),
    });
  } catch (error) {
    return next(error);
  }
}

export async function getBooksByGenre(req, res, next) {
  try {
    const genre = readRequiredText(req.query.genre);

    if (!genre) {
      return res.status(400).json({
        message: "genre is required.",
      });
    }

    const [rows] = await pool.execute(
      `SELECT
          book_id,
          title,
          author,
          genre,
          category,
          isbn,
          publisher,
          publication_date,
          binding_type,
          language_code,
          description,
          average_rating,
          cover_image_path
       FROM BOOK
       WHERE genre = ?
       ORDER BY category ASC, title ASC`,
      [genre]
    );

    return res.status(200).json({
      genre,
      books: rows,
    });
  } catch (error) {
    return next(error);
  }
}
