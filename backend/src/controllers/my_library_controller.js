import { pool } from '../config/database.js';

function readText(value) {
  return typeof value === 'string' ? value.trim() : '';
}

export async function getMyLibrary(req, res, next) {
  try {
    const userId = readText(req.params.userId);

    if (!userId) {
      return res.status(400).json({
        message: 'user_id is required.',
      });
    }

    const [userRows] = await pool.execute(
      `SELECT user_id
       FROM APP_USER
       WHERE user_id = ?
       LIMIT 1`,
      [userId],
    );

    if (userRows.length === 0) {
      return res.status(404).json({
        message: 'The requested user was not found.',
      });
    }

    const [summaryRows] = await pool.execute(
      `SELECT
          (
            SELECT COUNT(*)
            FROM LOAN
            WHERE user_id = ?
              AND loan_status IN ('active', 'overdue')
          ) AS current_loans,
          (
            SELECT COUNT(*)
            FROM LOAN
            WHERE user_id = ?
              AND loan_status IN ('active', 'overdue')
              AND due_at >= CURRENT_TIMESTAMP
              AND due_at <= DATE_ADD(CURRENT_TIMESTAMP, INTERVAL 3 DAY)
          ) AS due_soon,
          (
            SELECT COALESCE(SUM(f.amount), 0)
            FROM FINE AS f
            INNER JOIN LOAN AS l
              ON l.loan_id = f.loan_id
            WHERE l.user_id = ?
              AND f.fine_status = 'pending'
          ) AS unpaid_fine`,
      [userId, userId, userId],
    );

    const [loanRows] = await pool.execute(
      `SELECT
          l.loan_id,
          l.user_id,
          l.loan_type,
          l.borrowed_at,
          l.due_at,
          l.returned_at,
          l.loan_status,
          l.renewal_count,
          b.book_id,
          b.title,
          b.author,
          b.isbn,
          b.cover_image_path,
          rp.progress_percentage,
          rp.last_position
       FROM LOAN AS l
       LEFT JOIN PHYSICAL_COPY AS pc
         ON pc.physical_copy_id = l.physical_copy_id
       LEFT JOIN DIGITAL_RESOURCE AS dr
         ON dr.digital_resource_id = l.digital_resource_id
       INNER JOIN BOOK AS b
         ON b.book_id = COALESCE(pc.book_id, dr.book_id)
       LEFT JOIN READING_PROGRESS AS rp
         ON rp.loan_id = l.loan_id
       WHERE l.user_id = ?
       ORDER BY
         CASE l.loan_status
           WHEN 'overdue' THEN 0
           WHEN 'active' THEN 1
           ELSE 2
         END,
         l.due_at ASC,
         l.borrowed_at DESC`,
      [userId],
    );

    const [fineRows] = await pool.execute(
      `SELECT
          f.fine_id,
          f.loan_id,
          f.amount,
          f.fine_reason,
          f.fine_status,
          f.issued_at,
          b.title AS book_title
       FROM FINE AS f
       INNER JOIN LOAN AS l
         ON l.loan_id = f.loan_id
       LEFT JOIN PHYSICAL_COPY AS pc
         ON pc.physical_copy_id = l.physical_copy_id
       LEFT JOIN DIGITAL_RESOURCE AS dr
         ON dr.digital_resource_id = l.digital_resource_id
       INNER JOIN BOOK AS b
         ON b.book_id = COALESCE(pc.book_id, dr.book_id)
       WHERE l.user_id = ?
       ORDER BY
         CASE f.fine_status
           WHEN 'pending' THEN 0
           ELSE 1
         END,
         f.issued_at DESC`,
      [userId],
    );

    return res.status(200).json({
      summary: summaryRows[0],
      loans: loanRows,
      fines: fineRows,
    });
  } catch (error) {
    return next(error);
  }
}
