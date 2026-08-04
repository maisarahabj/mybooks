import { pool } from '../config/database.js';

function readRequiredString(body, key) {
  const value = body?.[key];
  const text = typeof value === 'string' ? value.trim() : '';
  return text;
}

function sendUser(res, statusCode, message, user) {
  return res.status(statusCode).json({ message, user });
}

export async function login(req, res, next) {
  try {
    const email = readRequiredString(req.body, 'email').toLowerCase();
    const password = readRequiredString(req.body, 'password');

    if (!email || !password) {
      return res.status(400).json({
        message: 'Email and password are required.',
      });
    }

    const [rows] = await pool.execute(
      `SELECT
          user_id,
          student_id,
          full_name,
          email,
          account_status,
          profile_image_path,
          created_at
       FROM APP_USER
       WHERE LOWER(email) = LOWER(?)
         AND password = ?
       LIMIT 1`,
      [email, password],
    );

    if (rows.length === 0) {
      return res.status(401).json({
        message: 'The email or password is incorrect.',
      });
    }

    const user = rows[0];

    if (user.account_status !== 'active') {
      return res.status(403).json({
        message: 'This account is not active.',
      });
    }

    return sendUser(res, 200, 'Sign in successful.', user);
  } catch (error) {
    return next(error);
  }
}

export async function register(req, res, next) {
  let connection;

  try {
    const fullName = readRequiredString(req.body, 'full_name');
    const studentId = readRequiredString(req.body, 'student_id');
    const email = readRequiredString(req.body, 'email').toLowerCase();
    const password = readRequiredString(req.body, 'password');

    if (!fullName || !studentId || !email || !password) {
      return res.status(400).json({
        message: 'Full name, student ID, email and password are required.',
      });
    }

    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
      return res.status(400).json({ message: 'Enter a valid email address.' });
    }

    if (password.length < 6) {
      return res.status(400).json({
        message: 'Password must contain at least 6 characters.',
      });
    }

    connection = await pool.getConnection();
    await connection.beginTransaction();

    const [duplicates] = await connection.execute(
      `SELECT user_id
       FROM APP_USER
       WHERE LOWER(email) = LOWER(?)
          OR student_id = ?
       LIMIT 1
       FOR UPDATE`,
      [email, studentId],
    );

    if (duplicates.length > 0) {
      await connection.rollback();
      return res.status(409).json({
        message: 'That email or student ID is already registered.',
      });
    }

    const [lastUsers] = await connection.query(
      `SELECT user_id
       FROM APP_USER
       WHERE user_id REGEXP '^USR[0-9]+$'
       ORDER BY CAST(SUBSTRING(user_id, 4) AS UNSIGNED) DESC
       LIMIT 1
       FOR UPDATE`,
    );

    const lastNumber =
      lastUsers.length === 0
        ? 0
        : Number.parseInt(lastUsers[0].user_id.substring(3), 10);
    const nextNumber = Number.isFinite(lastNumber) ? lastNumber + 1 : 1;
    const userId = `USR${String(nextNumber).padStart(3, '0')}`;

    await connection.execute(
      `INSERT INTO APP_USER (
          user_id,
          student_id,
          full_name,
          email,
          account_status,
          profile_image_path,
          created_at,
          password
       ) VALUES (?, ?, ?, ?, 'active', NULL, CURRENT_TIMESTAMP, ?)`,
      [userId, studentId, fullName, email, password],
    );

    const [createdUsers] = await connection.execute(
      `SELECT
          user_id,
          student_id,
          full_name,
          email,
          account_status,
          profile_image_path,
          created_at
       FROM APP_USER
       WHERE user_id = ?
       LIMIT 1`,
      [userId],
    );

    await connection.commit();

    return sendUser(
      res,
      201,
      'Account created successfully.',
      createdUsers[0],
    );
  } catch (error) {
    if (connection) {
      await connection.rollback();
    }

    if (error?.code === 'ER_DUP_ENTRY') {
      return res.status(409).json({
        message: 'That email or student ID is already registered.',
      });
    }

    return next(error);
  } finally {
    connection?.release();
  }
}
