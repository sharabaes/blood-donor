# AI-Assisted Blood Donor & Emergency Management System

A centralized full-stack platform for real-time blood emergency coordination, deterministic compatibility verification, donor geolocation matching, blood bank inventory management, and automated emergency notifications.

## System Architecture
- **Frontend**: React (Vite), Bootstrap 5, Lucide Icons, Axios, React Router DOM
- **Backend**: Node.js, Express.js REST API, JWT Authentication, Bcrypt Password Hashing
- **Database**: Real-Time Relational Database (MySQL 8.0+ / SQLite 3 engine)

## Directory Structure
```text
blood-donor/
├── frontend/        # React Single Page Application (Vite dev server)
├── backend/         # Express REST API Server & DB config
├── database/        # MySQL Schema (`schema.sql`) & Seed Data (`seed.sql`)
└── README.md
```

## Quick Start Guide

### 1. Database Configuration
Configure your database credentials in `backend/.env`:
```env
PORT=5000
NODE_ENV=development
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=root
DB_NAME=blood_emergency_db
JWT_SECRET=blood_emergency_super_secret_jwt_key_2026
JWT_EXPIRES_IN=7d
CORS_ORIGIN=http://localhost:5173
```

To automatically create and seed the database tables:
```bash
cd backend
npm run db:init
```
*(Note: If MySQL is not running on your machine, the application will automatically initialize and use the persistent SQLite database engine `data.sqlite` with all tables and data pre-populated).*

### 2. Backend Server
```bash
cd backend
npm install
npm run dev
```
Backend API will be live at `http://localhost:5000` with healthcheck at `http://localhost:5000/api/health`.

### 3. Frontend Client
```bash
cd frontend
npm install
npm run dev
```
Frontend portal will be accessible at `http://localhost:5173`.

## Default Administrative & System Credentials
- **Admin**: `admin@example.com` / `Password123!`
- **Hospital**: `hospital@example.com` / `Password123!`
- **Blood Bank**: `bloodbank@example.com` / `Password123!`
- **Donor**: `donor@example.com` / `Password123!`
