import { pool } from '../config/database.js';

function readText(value) {
  return typeof value === 'string' ? value.trim() : '';
}

function normalize(value) {
  return String(value ?? '')
    .toLowerCase()
    .normalize('NFKD')
    .replace(/[^a-z0-9]+/g, ' ')
    .trim();
}

function levenshtein(left, right) {
  const a = normalize(left);
  const b = normalize(right);

  if (a === b) return 0;
  if (!a) return b.length;
  if (!b) return a.length;

  const previous = Array.from({ length: b.length + 1 }, (_, index) => index);

  for (let i = 1; i <= a.length; i += 1) {
    const current = [i];

    for (let j = 1; j <= b.length; j += 1) {
      const insertion = current[j - 1] + 1;
      const deletion = previous[j] + 1;
      const substitution = previous[j - 1] + (a[i - 1] === b[j - 1] ? 0 : 1);
      current[j] = Math.min(insertion, deletion, substitution);
    }

    previous.splice(0, previous.length, ...current);
  }

  return previous[b.length];
}

function fuzzyTokenScore(query, book) {
  const queryText = normalize(query);
  const title = normalize(book.title);
  const author = normalize(book.author);
  const isbn = normalize(book.isbn);
  const publisher = normalize(book.publisher);
  const haystack = `${title} ${author} ${isbn} ${publisher}`;

  if (title === queryText) return 0;
  if (title.startsWith(queryText)) return 1;
  if (title.includes(queryText)) return 2;
  if (author.includes(queryText)) return 3;
  if (isbn.includes(queryText) || publisher.includes(queryText)) return 4;

  const queryTokens = queryText.split(' ').filter(Boolean);
  const targetTokens = haystack.split(' ').filter(Boolean);

  let totalDistance = 0;

  for (const queryToken of queryTokens) {
    let bestDistance = Number.POSITIVE_INFINITY;

    for (const targetToken of targetTokens) {
      bestDistance = Math.min(
        bestDistance,
        levenshtein(queryToken, targetToken),
      );
    }

    const maximumDistance = Math.max(1, Math.floor(queryToken.length * 0.35));
    if (bestDistance > maximumDistance) {
      return Number.POSITIVE_INFINITY;
    }

    totalDistance += bestDistance;
  }

  return 10 + totalDistance;
}

export async function getBookDetails(req, res, next) {
  try {
    const bookId = readText(req.params.bookId);
    const userId = readText(req.query.userId);

    if (!bookId) {
      return res.status(400).json({ message: 'book_id is required.' });
    }

    const savedPromise = userId
      ? pool.execute(
          `SELECT EXISTS(
              SELECT 1
              FROM SAVED_BOOK
              WHERE user_id = ? AND book_id = ?
           ) AS is_saved`,
          [userId, bookId],
        )
      : Promise.resolve([[], []]);

    const activeLoanPromise = userId
      ? pool.execute(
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
           FROM LOAN l
           LEFT JOIN PHYSICAL_COPY pc
             ON pc.physical_copy_id = l.physical_copy_id
           LEFT JOIN DIGITAL_RESOURCE dr
             ON dr.digital_resource_id = l.digital_resource_id
           WHERE l.user_id = ?
             AND l.loan_status IN ('active', 'overdue')
             AND (pc.book_id = ? OR dr.book_id = ?)
           ORDER BY l.due_at ASC
           LIMIT 1`,
          [userId, bookId, bookId],
        )
      : Promise.resolve([[], []]);

    const [
      bookResult,
      inventoryResult,
      shelfResult,
      digitalResult,
      savedResult,
      activeLoanResult,
    ] = await Promise.all([
      pool.execute(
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
         WHERE book_id = ?
         LIMIT 1`,
        [bookId],
      ),
      pool.execute(
        `SELECT
            b.book_id,
            b.title,
            b.category,
            COUNT(pc.physical_copy_id) AS total_copies,
            COALESCE(SUM(pc.copy_status = 'available'), 0) AS available_copies,
            COALESCE(SUM(pc.copy_status = 'on_loan'), 0) AS on_loan_copies,
            COALESCE(SUM(pc.copy_status = 'maintenance'), 0) AS maintenance_copies,
            COALESCE(SUM(pc.copy_status = 'damaged'), 0) AS damaged_copies,
            COALESCE(SUM(pc.copy_status = 'lost'), 0) AS lost_copies
         FROM BOOK b
         LEFT JOIN PHYSICAL_COPY pc ON pc.book_id = b.book_id
         WHERE b.book_id = ?
         GROUP BY b.book_id, b.title, b.category`,
        [bookId],
      ),
      pool.execute(
        `SELECT
            s.shelf_id,
            s.shelf_code,
            s.section_name,
            s.floor_number
         FROM PHYSICAL_COPY pc
         INNER JOIN SHELF s ON s.shelf_id = pc.shelf_id
         WHERE pc.book_id = ?
         GROUP BY
            s.shelf_id,
            s.shelf_code,
            s.section_name,
            s.floor_number
         ORDER BY COUNT(*) DESC, s.shelf_code ASC
         LIMIT 1`,
        [bookId],
      ),
      pool.execute(
        `SELECT
            digital_resource_id,
            book_id,
            resource_type,
            file_format,
            resource_path,
            licence_limit,
            resource_status
         FROM DIGITAL_RESOURCE
         WHERE book_id = ?
           AND resource_status = 'active'
         LIMIT 1`,
        [bookId],
      ),
      savedPromise,
      activeLoanPromise,
    ]);

    const [bookRows] = bookResult;
    const [inventoryRows] = inventoryResult;
    const [shelfRows] = shelfResult;
    const [digitalRows] = digitalResult;
    const [savedRows] = savedResult;
    const [activeLoanRows] = activeLoanResult;

    if (bookRows.length === 0) {
      return res.status(404).json({ message: 'Book not found.' });
    }

    return res.status(200).json({
      book: bookRows[0],
      inventory: inventoryRows[0] ?? null,
      shelf: shelfRows[0] ?? null,
      digital_resource: digitalRows[0] ?? null,
      is_saved: Boolean(savedRows[0]?.is_saved ?? false),
      active_loan: activeLoanRows[0] ?? null,
    });
  } catch (error) {
    return next(error);
  }
}

export async function searchBooks(req, res, next) {
  try {
    const query = readText(req.query.q);

    if (query.length < 2) {
      return res.status(200).json({ books: [] });
    }

    const [rows] = await pool.query(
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
       FROM BOOK`,
    );

    const books = rows
      .map((book) => ({ book, score: fuzzyTokenScore(query, book) }))
      .filter((entry) => Number.isFinite(entry.score))
      .sort((left, right) =>
        left.score === right.score
          ? left.book.title.localeCompare(right.book.title)
          : left.score - right.score,
      )
      .slice(0, 8)
      .map((entry) => entry.book);

    return res.status(200).json({ books });
  } catch (error) {
    return next(error);
  }
}
