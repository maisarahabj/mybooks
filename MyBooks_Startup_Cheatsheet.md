rayam.malik@student.unimy.edu.my
Uni123!

cd /Users/maisarahabjalil/MSE/mybooks_app/backend
npm run dev

# MyBooks Startup Cheatsheet

Use this whenever you reopen the project.

## System Overview

Your system has three separate running parts:

```text
Flutter frontend
      ↓ HTTP
Node.js backend
      ↓ SQL
MySQL Server
```

MySQL Workbench is only a database management interface. Workbench does not need to remain open, but the MySQL Server must be running.

---

## 1. Open the MyBooks Project

In VS Code:

```text
File → Open Folder
```

Open:

```text
/Users/maisarahabjalil/MSE/mybooks_app
```

Your important project structure should look like:

```text
mybooks_app/
├── lib/                  Flutter frontend
├── android/
├── ios/
├── pubspec.yaml
├── backend/              Node.js backend
│   ├── package.json
│   ├── package-lock.json
│   ├── .env
│   ├── node_modules/
│   └── src/
└── database/             SQL scripts and backups
```

---

## 2. Verify That MySQL Is Available

You do not need to recreate the tables. They are already stored in MySQL Server.

Open MySQL Workbench and connect to:

```text
Local instance 3306
```

Run:

```sql
USE mybooks_db;

SELECT DATABASE();

SHOW TABLES;
```

You should see tables such as:

```text
APP_USER
BOOK
SHELF
PHYSICAL_COPY
DIGITAL_RESOURCE
SAVED_BOOK
LOAN
READING_PROGRESS
FINE
NOTIFICATION
```

You can verify the records with:

```sql
SELECT COUNT(*) AS total_books FROM BOOK;
SELECT COUNT(*) AS total_users FROM APP_USER;
SELECT COUNT(*) AS total_loans FROM LOAN;
```

Expected values based on your current database:

```text
BOOK       60
APP_USER    1
LOAN        8
```

You can also test the login account:

```sql
SELECT
    user_id,
    student_id,
    full_name,
    email,
    account_status
FROM APP_USER;
```

You should have:

```text
USR001
M791
Rayam Malik
rayam.malik@student.unimy.edu.my
active
```

Once you confirm the database, Workbench can be closed. Closing Workbench does not remove the database.

---

## 3. Verify Node.js Is Installed

Node.js itself is not installed inside the `backend` folder. Node.js is installed on your Mac.

The `backend` folder contains your Node project and its packages.

Open a VS Code terminal and run:

```bash
node --version
npm --version
```

You should see version numbers, for example:

```text
v22.x.x
10.x.x
```

Also check where Node and npm are installed:

```bash
which node
which npm
```

You should receive paths similar to:

```text
/usr/local/bin/node
/usr/local/bin/npm
```

or:

```text
/opt/homebrew/bin/node
/opt/homebrew/bin/npm
```

If these commands return version numbers and paths, Node.js is installed correctly.

---

## 4. Verify the Backend Folder

Move into the backend folder:

```bash
cd /Users/maisarahabjalil/MSE/mybooks_app/backend
```

Confirm that you are in the correct folder:

```bash
pwd
```

Expected output:

```text
/Users/maisarahabjalil/MSE/mybooks_app/backend
```

List its files:

```bash
ls
```

You should see something similar to:

```text
package.json
package-lock.json
node_modules
src
```

Because `.env` is a hidden file, use:

```bash
ls -la
```

You should also see:

```text
.env
.env.example
```

The key distinction is:

```text
Node.js                         Installed on your Mac
backend/package.json            Defines the backend project
backend/node_modules/           Contains installed backend packages
backend/src/                    Contains the Express server code
backend/.env                    Contains database connection settings
```

---

## 5. Verify the `.env` Database Settings

Your `backend/.env` should contain:

```env
PORT=3000

DB_HOST=127.0.0.1
DB_PORT=3306
DB_USER=root
DB_PASSWORD=YOUR_ACTUAL_MYSQL_PASSWORD
DB_NAME=mybooks_db
```

Do not share or commit your real `.env` password.

Your `.gitignore` should include:

```gitignore
backend/.env
backend/node_modules/
```

---

## 6. Install Backend Packages When Necessary

Normally, you only need to run this after:

- downloading or cloning the project;
- deleting `node_modules`;
- changing `package.json`;
- pulling changes that added a dependency.

Run:

```bash
cd /Users/maisarahabjalil/MSE/mybooks_app/backend
npm install
```

You do not need to run `npm install` every day if `node_modules` already exists and the dependencies have not changed.

Check the installed packages with:

```bash
npm ls --depth=0
```

You should see packages such as:

```text
cors
dotenv
express
mysql2
```

---

## 7. Start the Node.js Backend

You normally need to run this every time you want Flutter and the backend to communicate:

```bash
cd /Users/maisarahabjalil/MSE/mybooks_app/backend
npm run dev
```

You should see:

```text
MyBooks API running on http://127.0.0.1:3000
```

Keep this terminal open.

The command starts a temporary Node.js process. When you close the terminal, press `Control + C`, restart your Mac, or stop VS Code, the backend stops.

The database remains saved, but the API server is no longer listening for Flutter requests.

The distinction is:

```text
MySQL database:
Persists after programs are closed.

Node.js backend:
Must be started as a running process.

Flutter app:
Must also be running to display the frontend.
```

Therefore, during development, use two terminals.

### Terminal 1: Backend

```bash
cd /Users/maisarahabjalil/MSE/mybooks_app/backend
npm run dev
```

Leave it running.

### Terminal 2: Flutter

```bash
cd /Users/maisarahabjalil/MSE/mybooks_app
flutter run
```

Leave both running while testing the application.

---

## 8. Verify the Backend-to-Database Connection

After starting `npm run dev`, open another terminal and run:

```bash
curl http://127.0.0.1:3000/api/health
```

A successful response should resemble:

```json
{
  "status": "ok",
  "database": "connected",
  "total_books": 60
}
```

This proves:

```text
Terminal
   ↓
Node.js API
   ↓
MySQL Server
   ↓
mybooks_db.BOOK
```

Do not start debugging Flutter until this health check works.

---

## 9. Test the Login Endpoint

Use:

```bash
curl -X POST http://127.0.0.1:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "rayam.malik@student.unimy.edu.my",
    "password": "Uni123!"
  }'
```

A successful response should resemble:

```json
{
  "message": "Sign in successful.",
  "user": {
    "user_id": "USR001",
    "student_id": "M791",
    "full_name": "Rayam Malik",
    "email": "rayam.malik@student.unimy.edu.my",
    "account_status": "active",
    "profile_image_path": "assets/images/profiles/rayam_malik.png"
  }
}
```

This test proves the entire backend authentication flow:

```text
curl request
      ↓
POST /api/auth/login
      ↓
Node.js authentication controller
      ↓
APP_USER table
      ↓
JSON response
```

Once this works, Flutter should be able to use the same endpoint.

---

## 10. Start Flutter

In a separate terminal:

```bash
cd /Users/maisarahabjalil/MSE/mybooks_app
flutter run
```

For your iOS Simulator, Flutter should call:

```text
http://127.0.0.1:3000/api
```

For an Android emulator, Flutter should call:

```text
http://10.0.2.2:3000/api
```

Do not use `127.0.0.1` from the Android emulator because, in that environment, it refers to the emulator itself rather than your Mac.

---

# Everyday Startup Sequence

This is the compact version to follow each time.

## Terminal 1 — Start Backend

```bash
cd /Users/maisarahabjalil/MSE/mybooks_app/backend
npm run dev
```

## Terminal 2 — Verify Backend

```bash
curl http://127.0.0.1:3000/api/health
```

Optional login test:

```bash
curl -X POST http://127.0.0.1:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "rayam.malik@student.unimy.edu.my",
    "password": "Uni123!"
  }'
```

## Terminal 3 — Start Flutter

```bash
cd /Users/maisarahabjalil/MSE/mybooks_app
flutter run
```

---

# When You Finish Working

Stop Flutter using:

```text
Control + C
```

Stop the Node.js backend using:

```text
Control + C
```

You do not need to save the database again. MySQL has already stored the tables and committed records.

---

# Error Diagnosis Guide

## `npm: command not found`

Node.js is not installed correctly or its path is unavailable:

```bash
node --version
npm --version
which node
which npm
```

## `Missing script: dev`

You ran the command from the wrong folder.

Correct it:

```bash
cd /Users/maisarahabjalil/MSE/mybooks_app/backend
npm run dev
```

## `ECONNREFUSED 127.0.0.1:3306`

Node.js cannot reach MySQL Server. Confirm that MySQL Server is running and that Workbench can connect.

## `ER_ACCESS_DENIED_ERROR`

The MySQL username or password in `backend/.env` is incorrect.

## `Unknown database 'mybooks_db'`

The `DB_NAME` value is incorrect or the schema does not exist.

## `EADDRINUSE: address already in use :::3000`

Another Node process is already using port `3000`. This may mean the backend is already running in another terminal.

Test it:

```bash
curl http://127.0.0.1:3000/api/health
```

To identify the process:

```bash
lsof -i :3000
```

## Curl Says It Cannot Connect to Port 3000

The backend is not running. Start it:

```bash
cd /Users/maisarahabjalil/MSE/mybooks_app/backend
npm run dev
```

## Curl Works, but Flutter Cannot Connect

The backend and MySQL are functioning. The problem is then likely one of these:

- incorrect Flutter API address;
- Android internet permission;
- Android cleartext HTTP setting;
- iOS local HTTP setting;
- physical-device network address.

---

# Main Rule to Remember

```text
MySQL Server must be available.
Node.js must be running with npm run dev.
Flutter must be running separately.
Workbench does not need to stay open.
```
