import { pool } from '../config/database.js';

function readText(value) {
  return typeof value === 'string' ? value.trim() : '';
}

async function findExistingLoan(executor, userId, bookId, { forUpdate = false } = {}) {
  const lockClause = forUpdate ? ' FOR UPDATE' : '';

  const [rows] = await executor.execute(
    `SELECT
        l.loan_id,
        l.user_id,
        l.physical_copy_id,
        l.digital_resource_id,
        l.loan_type,
        l.borrowed_at,
        l.due_at,
        l.returned_at,
        l.loan_status,
        l.renewal_count
     FROM LOAN AS l
     LEFT JOIN PHYSICAL_COPY AS pc
       ON pc.physical_copy_id = l.physical_copy_id
     LEFT JOIN DIGITAL_RESOURCE AS dr
       ON dr.digital_resource_id = l.digital_resource_id
     WHERE l.user_id = ?
       AND l.loan_status IN ('active', 'overdue')
       AND (pc.book_id = ? OR dr.book_id = ?)
     ORDER BY l.borrowed_at DESC
     LIMIT 1${lockClause}`,
    [userId, bookId, bookId],
  );

  return rows[0] ?? null;
}

async function createNextLoanId(connection) {
  const [rows] = await connection.query(
    `SELECT loan_id
     FROM LOAN
     WHERE loan_id REGEXP '^LN[0-9]+$'
     ORDER BY CAST(SUBSTRING(loan_id, 3) AS UNSIGNED) DESC
     LIMIT 1
     FOR UPDATE`,
  );

  const lastNumber =
    rows.length === 0
      ? 0
      : Number.parseInt(String(rows[0].loan_id).substring(2), 10);

  const nextNumber = Number.isFinite(lastNumber) ? lastNumber + 1 : 1;
  return `LN${String(nextNumber).padStart(3, '0')}`;
}

/**
 * Simulates the result of scanning a physical-copy QR code.
 *
 * The Flutter screen already knows the selected BOOK ISBN. This endpoint
 * resolves one exact, available PHYSICAL_COPY row and returns its unique
 * qr_code for the dummy scanner demonstration.
 */
export async function preparePhysicalLoan(req, res, next) {
  try {
    const userId = readText(req.body?.user_id);
    const bookId = readText(req.body?.book_id);

    if (!userId || !bookId) {
      return res.status(400).json({
        message: 'user_id and book_id are required.',
      });
    }

    const [[userRows], [bookRows]] = await Promise.all([
      pool.execute(
        `SELECT user_id
         FROM APP_USER
         WHERE user_id = ?
           AND account_status = 'active'
         LIMIT 1`,
        [userId],
      ),
      pool.execute(
        `SELECT book_id
         FROM BOOK
         WHERE book_id = ?
         LIMIT 1`,
        [bookId],
      ),
    ]);

    if (userRows.length === 0) {
      return res.status(404).json({
        message: 'The signed-in user was not found or is not active.',
      });
    }

    if (bookRows.length === 0) {
      return res.status(404).json({ message: 'Book not found.' });
    }

    const existingLoan = await findExistingLoan(pool, userId, bookId);

    if (existingLoan != null) {
      return res.status(200).json({
        status: 'already_borrowed',
        active_loan: existingLoan,
      });
    }

    const [copyRows] = await pool.execute(
      `SELECT
          physical_copy_id,
          book_id,
          shelf_id,
          qr_code,
          copy_status,
          acquired_date
       FROM PHYSICAL_COPY
       WHERE book_id = ?
         AND copy_status = 'available'
       ORDER BY physical_copy_id ASC
       LIMIT 1`,
      [bookId],
    );

    if (copyRows.length === 0) {
      return res.status(409).json({
        message: 'No physical copy of this book is currently available.',
      });
    }

    return res.status(200).json({
      status: 'ready',
      physical_copy: copyRows[0],
    });
  } catch (error) {
    return next(error);
  }
}

/**
 * Simulates scanning one exact physical-copy QR code.
 *
 * This endpoint is used when the QR scanner is opened directly from the
 * bottom navigation, where there is no preselected Book Details record.
 */
export async function scanPhysicalCopy(req, res, next) {
  try {
    const userId = readText(req.body?.user_id);
    const qrCode = readText(req.body?.qr_code);

    if (!userId || !qrCode) {
      return res.status(400).json({
        message: 'user_id and qr_code are required.',
      });
    }

    const [userRows] = await pool.execute(
      `SELECT user_id
       FROM APP_USER
       WHERE user_id = ?
         AND account_status = 'active'
       LIMIT 1`,
      [userId],
    );

    if (userRows.length === 0) {
      return res.status(404).json({
        message: 'The signed-in user was not found or is not active.',
      });
    }

    const [copyRows] = await pool.execute(
      `SELECT
          physical_copy_id,
          book_id,
          shelf_id,
          qr_code,
          copy_status,
          acquired_date
       FROM PHYSICAL_COPY
       WHERE qr_code = ?
       LIMIT 1`,
      [qrCode],
    );

    if (copyRows.length === 0) {
      return res.status(404).json({
        message: 'The scanned QR code does not match a physical copy.',
      });
    }

    const copy = copyRows[0];
    const existingLoan = await findExistingLoan(
      pool,
      userId,
      copy.book_id,
    );

    if (existingLoan != null) {
      return res.status(200).json({
        status: 'already_borrowed',
        book_id: copy.book_id,
        physical_copy: copy,
        active_loan: existingLoan,
      });
    }

    if (copy.copy_status !== 'available') {
      return res.status(409).json({
        message: 'This physical copy is not currently available.',
        code: 'COPY_NOT_AVAILABLE',
        book_id: copy.book_id,
        physical_copy: copy,
      });
    }

    return res.status(200).json({
      status: 'ready',
      book_id: copy.book_id,
      physical_copy: copy,
    });
  } catch (error) {
    return next(error);
  }
}

/**
 * Creates the physical loan and marks the exact physical copy as on_loan.
 * Both writes occur in one transaction so they cannot become inconsistent.
 */
export async function createPhysicalLoan(req, res, next) {
  let connection;

  try {
    const userId = readText(req.body?.user_id);
    const physicalCopyId = readText(req.body?.physical_copy_id);

    if (!userId || !physicalCopyId) {
      return res.status(400).json({
        message: 'user_id and physical_copy_id are required.',
      });
    }

    connection = await pool.getConnection();
    await connection.beginTransaction();

    const [userRows] = await connection.execute(
      `SELECT user_id
       FROM APP_USER
       WHERE user_id = ?
         AND account_status = 'active'
       LIMIT 1
       FOR UPDATE`,
      [userId],
    );

    if (userRows.length === 0) {
      await connection.rollback();
      return res.status(404).json({
        message: 'The signed-in user was not found or is not active.',
      });
    }

    const [copyRows] = await connection.execute(
      `SELECT
          pc.physical_copy_id,
          pc.book_id,
          pc.shelf_id,
          pc.qr_code,
          pc.copy_status,
          pc.acquired_date,
          b.title,
          b.author,
          b.isbn,
          b.cover_image_path
       FROM PHYSICAL_COPY AS pc
       INNER JOIN BOOK AS b
         ON b.book_id = pc.book_id
       WHERE pc.physical_copy_id = ?
       LIMIT 1
       FOR UPDATE`,
      [physicalCopyId],
    );

    if (copyRows.length === 0) {
      await connection.rollback();
      return res.status(404).json({
        message: 'The scanned physical copy was not found.',
      });
    }

    const copy = copyRows[0];

    const existingLoan = await findExistingLoan(
      connection,
      userId,
      copy.book_id,
      { forUpdate: true },
    );

    if (existingLoan != null) {
      await connection.rollback();
      return res.status(409).json({
        message: 'This book is already in your borrowed books.',
        code: 'BOOK_ALREADY_BORROWED',
        active_loan: existingLoan,
      });
    }

    if (copy.copy_status !== 'available') {
      await connection.rollback();
      return res.status(409).json({
        message: 'This physical copy is no longer available.',
        code: 'COPY_NOT_AVAILABLE',
      });
    }

    const loanId = await createNextLoanId(connection);

    await connection.execute(
      `INSERT INTO LOAN (
          loan_id,
          user_id,
          physical_copy_id,
          digital_resource_id,
          loan_type,
          borrowed_at,
          due_at,
          returned_at,
          loan_status,
          renewal_count
       ) VALUES (
          ?,
          ?,
          ?,
          NULL,
          'physical',
          CURRENT_TIMESTAMP,
          DATE_ADD(CURRENT_TIMESTAMP, INTERVAL 14 DAY),
          NULL,
          'active',
          0
       )`,
      [loanId, userId, physicalCopyId],
    );

    await connection.execute(
      `UPDATE PHYSICAL_COPY
       SET copy_status = 'on_loan'
       WHERE physical_copy_id = ?`,
      [physicalCopyId],
    );

    const [loanRows] = await connection.execute(
      `SELECT
          loan_id,
          user_id,
          physical_copy_id,
          digital_resource_id,
          loan_type,
          borrowed_at,
          due_at,
          returned_at,
          loan_status,
          renewal_count
       FROM LOAN
       WHERE loan_id = ?
       LIMIT 1`,
      [loanId],
    );

    await connection.commit();

    return res.status(201).json({
      message: 'Physical book borrowed successfully.',
      loan: loanRows[0],
      physical_copy: {
        physical_copy_id: copy.physical_copy_id,
        book_id: copy.book_id,
        shelf_id: copy.shelf_id,
        qr_code: copy.qr_code,
        copy_status: 'on_loan',
        acquired_date: copy.acquired_date,
      },
      book: {
        book_id: copy.book_id,
        title: copy.title,
        author: copy.author,
        isbn: copy.isbn,
        cover_image_path: copy.cover_image_path,
      },
    });
  } catch (error) {
    if (connection != null) {
      try {
        await connection.rollback();
      } catch (rollbackError) {
        console.error('Loan rollback failed:', rollbackError);
      }
    }

    return next(error);
  } finally {
    connection?.release();
  }
}
