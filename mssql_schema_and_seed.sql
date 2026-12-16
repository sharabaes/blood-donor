-- ====================================================================
-- AI-Assisted Blood Donor & Emergency Management System
-- Microsoft SQL Server (T-SQL) Schema & Seed Script
-- Compatible with: SQL Server Management Studio 22 / 20 / 19 (SSMS) & MS SQL Server 2019+
-- ====================================================================

-- 1. Create Database if not exists
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'blood_emergency_db')
BEGIN
    CREATE DATABASE [blood_emergency_db];
END
GO

USE [blood_emergency_db];
GO

-- 2. Drop existing foreign keys and tables in reverse dependency order
IF OBJECT_ID(N'dbo.audit_logs', N'U') IS NOT NULL DROP TABLE dbo.audit_logs;
IF OBJECT_ID(N'dbo.donations', N'U') IS NOT NULL DROP TABLE dbo.donations;
IF OBJECT_ID(N'dbo.notifications', N'U') IS NOT NULL DROP TABLE dbo.notifications;
IF OBJECT_ID(N'dbo.donor_matches', N'U') IS NOT NULL DROP TABLE dbo.donor_matches;
IF OBJECT_ID(N'dbo.blood_requests', N'U') IS NOT NULL DROP TABLE dbo.blood_requests;
IF OBJECT_ID(N'dbo.blood_inventory', N'U') IS NOT NULL DROP TABLE dbo.blood_inventory;
IF OBJECT_ID(N'dbo.blood_banks', N'U') IS NOT NULL DROP TABLE dbo.blood_banks;
IF OBJECT_ID(N'dbo.hospitals', N'U') IS NOT NULL DROP TABLE dbo.hospitals;
IF OBJECT_ID(N'dbo.donor_profiles', N'U') IS NOT NULL DROP TABLE dbo.donor_profiles;
IF OBJECT_ID(N'dbo.users', N'U') IS NOT NULL DROP TABLE dbo.users;
GO

-- ====================================================================
-- 3. CREATE TABLES (With Safe MS SQL Server Multiple Cascade Constraints)
-- ====================================================================

-- 1. Users Table
CREATE TABLE dbo.users (
    id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(100) NOT NULL,
    email NVARCHAR(150) NOT NULL UNIQUE,
    phone NVARCHAR(20) NOT NULL,
    password_hash NVARCHAR(255) NOT NULL,
    role NVARCHAR(20) NOT NULL CHECK (role IN ('DONOR', 'HOSPITAL', 'BLOOD_BANK', 'ADMIN')),
    status NVARCHAR(20) DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'INACTIVE', 'PENDING', 'SUSPENDED')),
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2 DEFAULT GETDATE()
);
GO

-- 2. Donor Profiles Table
CREATE TABLE dbo.donor_profiles (
    id INT IDENTITY(1,1) PRIMARY KEY,
    user_id INT NOT NULL UNIQUE FOREIGN KEY REFERENCES dbo.users(id) ON DELETE CASCADE,
    blood_group NVARCHAR(5) NOT NULL CHECK (blood_group IN ('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-')),
    date_of_birth DATE NOT NULL,
    gender NVARCHAR(10) NOT NULL CHECK (gender IN ('MALE', 'FEMALE', 'OTHER')),
    address NVARCHAR(MAX) NOT NULL,
    city NVARCHAR(100) NOT NULL,
    latitude DECIMAL(10, 7) NOT NULL DEFAULT 13.0827000,
    longitude DECIMAL(10, 7) NOT NULL DEFAULT 80.2707000,
    last_donation_date DATE NULL,
    availability_status NVARCHAR(30) DEFAULT 'AVAILABLE' CHECK (availability_status IN ('AVAILABLE', 'UNAVAILABLE', 'TEMPORARILY_UNAVAILABLE')),
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2 DEFAULT GETDATE()
);
GO

-- 3. Hospitals Table
CREATE TABLE dbo.hospitals (
    id INT IDENTITY(1,1) PRIMARY KEY,
    user_id INT NOT NULL UNIQUE FOREIGN KEY REFERENCES dbo.users(id) ON DELETE CASCADE,
    hospital_name NVARCHAR(150) NOT NULL,
    registration_number NVARCHAR(50) NOT NULL UNIQUE,
    address NVARCHAR(MAX) NOT NULL,
    city NVARCHAR(100) NOT NULL,
    latitude DECIMAL(10, 7) NOT NULL DEFAULT 13.0827000,
    longitude DECIMAL(10, 7) NOT NULL DEFAULT 80.2707000,
    contact_number NVARCHAR(20) NOT NULL
);
GO

-- 4. Blood Banks Table
CREATE TABLE dbo.blood_banks (
    id INT IDENTITY(1,1) PRIMARY KEY,
    user_id INT NOT NULL UNIQUE FOREIGN KEY REFERENCES dbo.users(id) ON DELETE CASCADE,
    blood_bank_name NVARCHAR(150) NOT NULL,
    address NVARCHAR(MAX) NOT NULL,
    city NVARCHAR(100) NOT NULL,
    latitude DECIMAL(10, 7) NOT NULL DEFAULT 13.0827000,
    longitude DECIMAL(10, 7) NOT NULL DEFAULT 80.2707000,
    contact_number NVARCHAR(20) NOT NULL
);
GO

-- 5. Blood Inventory Table
CREATE TABLE dbo.blood_inventory (
    id INT IDENTITY(1,1) PRIMARY KEY,
    blood_bank_id INT NOT NULL FOREIGN KEY REFERENCES dbo.blood_banks(id) ON DELETE CASCADE,
    blood_group NVARCHAR(5) NOT NULL CHECK (blood_group IN ('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-')),
    component_type NVARCHAR(20) NOT NULL DEFAULT 'RBC' CHECK (component_type IN ('WHOLE_BLOOD', 'RBC', 'PLASMA', 'PLATELETS')),
    quantity INT NOT NULL DEFAULT 0,
    collection_date DATE NOT NULL,
    expiry_date DATE NOT NULL,
    status NVARCHAR(20) DEFAULT 'AVAILABLE' CHECK (status IN ('AVAILABLE', 'RESERVED', 'EXPIRED', 'DISCARDED')),
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2 DEFAULT GETDATE()
);
GO

-- 6. Blood Requests Table
CREATE TABLE dbo.blood_requests (
    id INT IDENTITY(1,1) PRIMARY KEY,
    hospital_id INT NOT NULL FOREIGN KEY REFERENCES dbo.hospitals(id) ON DELETE CASCADE,
    blood_group NVARCHAR(5) NOT NULL CHECK (blood_group IN ('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-')),
    component_type NVARCHAR(20) NOT NULL DEFAULT 'RBC' CHECK (component_type IN ('WHOLE_BLOOD', 'RBC', 'PLASMA', 'PLATELETS')),
    quantity_required INT NOT NULL DEFAULT 1,
    urgency NVARCHAR(20) NOT NULL DEFAULT 'HIGH' CHECK (urgency IN ('CRITICAL', 'HIGH', 'NORMAL')),
    patient_reference NVARCHAR(100) NULL,
    required_by DATETIME2 NOT NULL,
    location NVARCHAR(255) NOT NULL,
    latitude DECIMAL(10, 7) NOT NULL DEFAULT 13.0827000,
    longitude DECIMAL(10, 7) NOT NULL DEFAULT 80.2707000,
    status NVARCHAR(30) DEFAULT 'CREATED' CHECK (status IN ('CREATED', 'MATCHING', 'NOTIFIED', 'PARTIALLY_FULFILLED', 'FULFILLED', 'CANCELLED', 'EXPIRED')),
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2 DEFAULT GETDATE()
);
GO

-- 7. Donor Matches Table
CREATE TABLE dbo.donor_matches (
    id INT IDENTITY(1,1) PRIMARY KEY,
    request_id INT NOT NULL FOREIGN KEY REFERENCES dbo.blood_requests(id) ON DELETE CASCADE,
    donor_id INT NOT NULL FOREIGN KEY REFERENCES dbo.donor_profiles(id) ON DELETE NO ACTION,
    distance DECIMAL(8, 2) NOT NULL DEFAULT 0.00,
    compatibility_status BIT DEFAULT 1,
    match_score DECIMAL(5, 2) NOT NULL DEFAULT 0.00,
    response_status NVARCHAR(20) DEFAULT 'PENDING' CHECK (response_status IN ('PENDING', 'ACCEPTED', 'REJECTED', 'EXPIRED')),
    notified_at DATETIME2 DEFAULT GETDATE(),
    responded_at DATETIME2 NULL
);
GO

-- 8. Notifications Table
CREATE TABLE dbo.notifications (
    id INT IDENTITY(1,1) PRIMARY KEY,
    user_id INT NOT NULL FOREIGN KEY REFERENCES dbo.users(id) ON DELETE CASCADE,
    request_id INT NULL FOREIGN KEY REFERENCES dbo.blood_requests(id) ON DELETE NO ACTION,
    notification_type NVARCHAR(30) NOT NULL CHECK (notification_type IN ('EMERGENCY_REQUEST', 'DONOR_RESPONSE', 'EXPIRY_ALERT', 'LOW_STOCK_ALERT', 'SYSTEM')),
    title NVARCHAR(200) NOT NULL,
    message NVARCHAR(MAX) NOT NULL,
    status NVARCHAR(20) DEFAULT 'UNREAD' CHECK (status IN ('UNREAD', 'READ')),
    created_at DATETIME2 DEFAULT GETDATE()
);
GO

-- 9. Donations Table
CREATE TABLE dbo.donations (
    id INT IDENTITY(1,1) PRIMARY KEY,
    donor_id INT NOT NULL FOREIGN KEY REFERENCES dbo.donor_profiles(id) ON DELETE CASCADE,
    blood_bank_id INT NULL FOREIGN KEY REFERENCES dbo.blood_banks(id) ON DELETE NO ACTION,
    blood_group NVARCHAR(5) NOT NULL CHECK (blood_group IN ('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-')),
    donation_date DATE NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    notes NVARCHAR(MAX) NULL
);
GO

-- 10. Audit Logs Table
CREATE TABLE dbo.audit_logs (
    id INT IDENTITY(1,1) PRIMARY KEY,
    user_id INT NULL FOREIGN KEY REFERENCES dbo.users(id) ON DELETE NO ACTION,
    action NVARCHAR(100) NOT NULL,
    entity_type NVARCHAR(50) NOT NULL,
    entity_id INT NULL,
    created_at DATETIME2 DEFAULT GETDATE()
);
GO

-- 11. Donation Receipts Table (Hospital Confirmation & Admin Allocation)
CREATE TABLE dbo.donation_receipts (
    id INT IDENTITY(1,1) PRIMARY KEY,
    receipt_reference NVARCHAR(50) NOT NULL UNIQUE,
    request_id INT NOT NULL FOREIGN KEY REFERENCES dbo.blood_requests(id) ON DELETE CASCADE,
    donor_id INT NOT NULL FOREIGN KEY REFERENCES dbo.donor_profiles(id) ON DELETE NO ACTION,
    hospital_id INT NOT NULL FOREIGN KEY REFERENCES dbo.hospitals(id) ON DELETE NO ACTION,
    confirmed_blood_group NVARCHAR(10) NOT NULL,
    component_type NVARCHAR(50) NOT NULL DEFAULT 'RBC',
    units_received INT NOT NULL DEFAULT 1,
    confirmation_status NVARCHAR(50) NOT NULL DEFAULT 'CONFIRMED',
    confirmed_by_user_id INT NOT NULL FOREIGN KEY REFERENCES dbo.users(id) ON DELETE NO ACTION,
    confirmed_at DATETIME2 NOT NULL DEFAULT GETDATE(),
    remarks NVARCHAR(MAX) NULL,
    admin_review_status NVARCHAR(50) NOT NULL DEFAULT 'PENDING',
    destination_blood_bank_id INT NULL FOREIGN KEY REFERENCES dbo.blood_banks(id) ON DELETE NO ACTION,
    verified_blood_group NVARCHAR(10) NULL,
    verified_component NVARCHAR(50) NULL,
    verified_units INT NULL,
    admin_reviewed_by INT NULL FOREIGN KEY REFERENCES dbo.users(id) ON DELETE NO ACTION,
    admin_reviewed_at DATETIME2 NULL,
    inventory_added_at DATETIME2 NULL,
    admin_rejection_reason NVARCHAR(MAX) NULL,
    stock_transaction_id INT NULL,
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT uq_receipt_request_donor UNIQUE (request_id, donor_id)
);
GO

-- 12. Inventory Transactions Table (Ledger & Idempotent Stock Additions)
CREATE TABLE dbo.inventory_transactions (
    id INT IDENTITY(1,1) PRIMARY KEY,
    transaction_reference NVARCHAR(50) NOT NULL UNIQUE,
    blood_bank_id INT NOT NULL FOREIGN KEY REFERENCES dbo.blood_banks(id) ON DELETE CASCADE,
    donation_receipt_id INT NULL FOREIGN KEY REFERENCES dbo.donation_receipts(id) ON DELETE NO ACTION,
    request_id INT NULL FOREIGN KEY REFERENCES dbo.blood_requests(id) ON DELETE NO ACTION,
    blood_group NVARCHAR(10) NOT NULL,
    component_type NVARCHAR(50) NOT NULL DEFAULT 'RBC',
    units INT NOT NULL,
    transaction_type NVARCHAR(50) NOT NULL,
    previous_quantity INT NOT NULL DEFAULT 0,
    resulting_quantity INT NOT NULL DEFAULT 0,
    performed_by_user_id INT NOT NULL FOREIGN KEY REFERENCES dbo.users(id) ON DELETE NO ACTION,
    created_at DATETIME2 DEFAULT GETDATE(),
    remarks NVARCHAR(MAX) NULL
);
GO

-- 13. Request Events Table (Chronological 9-point workflow milestones)
CREATE TABLE dbo.request_events (
    id INT IDENTITY(1,1) PRIMARY KEY,
    request_id INT NOT NULL FOREIGN KEY REFERENCES dbo.blood_requests(id) ON DELETE CASCADE,
    donation_receipt_id INT NULL FOREIGN KEY REFERENCES dbo.donation_receipts(id) ON DELETE NO ACTION,
    event_type NVARCHAR(100) NOT NULL,
    previous_status NVARCHAR(50) NULL,
    new_status NVARCHAR(50) NULL,
    performed_by_user_id INT NULL FOREIGN KEY REFERENCES dbo.users(id) ON DELETE NO ACTION,
    role NVARCHAR(50) NULL,
    notes NVARCHAR(MAX) NULL,
    created_at DATETIME2 DEFAULT GETDATE()
);
GO


-- ====================================================================
-- 4. INSERT SEED DATA
-- ====================================================================

-- 1. Insert Users (Password for all: Password123!)
SET IDENTITY_INSERT dbo.users ON;
INSERT INTO dbo.users (id, name, email, phone, password_hash, role, status) VALUES
(1, N'System Administrator', N'admin@example.com', N'+91 98401 23456', N'$2a$10$cblyArG7qvXlTKkdwG2CUOYUdJyzB9NpV2upp8NH9Iuuwax/NC5AW', N'ADMIN', N'ACTIVE'),
(2, N'City General Hospital', N'hospital@example.com', N'+91 44 2836 0001', N'$2a$10$cblyArG7qvXlTKkdwG2CUOYUdJyzB9NpV2upp8NH9Iuuwax/NC5AW', N'HOSPITAL', N'ACTIVE'),
(3, N'Metro Central Blood Bank', N'bloodbank@example.com', N'+91 44 2836 0002', N'$2a$10$cblyArG7qvXlTKkdwG2CUOYUdJyzB9NpV2upp8NH9Iuuwax/NC5AW', N'BLOOD_BANK', N'ACTIVE'),
(4, N'John Doe (Universal Donor)', N'donor@example.com', N'+91 98410 98765', N'$2a$10$cblyArG7qvXlTKkdwG2CUOYUdJyzB9NpV2upp8NH9Iuuwax/NC5AW', N'DONOR', N'ACTIVE'),
(5, N'St. Jude Emergency Center', N'stjude@example.com', N'+91 44 2836 0003', N'$2a$10$cblyArG7qvXlTKkdwG2CUOYUdJyzB9NpV2upp8NH9Iuuwax/NC5AW', N'HOSPITAL', N'ACTIVE'),
(6, N'Red Cross Regional Blood Center', N'redcross@example.com', N'+91 44 2836 0004', N'$2a$10$cblyArG7qvXlTKkdwG2CUOYUdJyzB9NpV2upp8NH9Iuuwax/NC5AW', N'BLOOD_BANK', N'ACTIVE'),
(7, N'Sarah Jenkins', N'sarah.j@example.com', N'+91 98411 12345', N'$2a$10$cblyArG7qvXlTKkdwG2CUOYUdJyzB9NpV2upp8NH9Iuuwax/NC5AW', N'DONOR', N'ACTIVE'),
(8, N'Michael Chang', N'm.chang@example.com', N'+91 98412 23456', N'$2a$10$cblyArG7qvXlTKkdwG2CUOYUdJyzB9NpV2upp8NH9Iuuwax/NC5AW', N'DONOR', N'ACTIVE'),
(9, N'Priya Sharma', N'priya.s@example.com', N'+91 98413 34567', N'$2a$10$cblyArG7qvXlTKkdwG2CUOYUdJyzB9NpV2upp8NH9Iuuwax/NC5AW', N'DONOR', N'ACTIVE'),
(10, N'David Miller', N'd.miller@example.com', N'+91 98414 45678', N'$2a$10$cblyArG7qvXlTKkdwG2CUOYUdJyzB9NpV2upp8NH9Iuuwax/NC5AW', N'DONOR', N'ACTIVE'),
(11, N'Elena Rostova', N'e.rostova@example.com', N'+91 98415 56789', N'$2a$10$cblyArG7qvXlTKkdwG2CUOYUdJyzB9NpV2upp8NH9Iuuwax/NC5AW', N'DONOR', N'ACTIVE');
SET IDENTITY_INSERT dbo.users OFF;
GO

-- 2. Insert Donor Profiles
SET IDENTITY_INSERT dbo.donor_profiles ON;
INSERT INTO dbo.donor_profiles (id, user_id, blood_group, date_of_birth, gender, address, city, latitude, longitude, last_donation_date, availability_status) VALUES
(1, 4, N'O-', '1992-05-15', N'MALE', N'124 Park Road, T. Nagar', N'Chennai', 13.0418000, 80.2341000, '2026-04-10', N'AVAILABLE'),
(2, 7, N'A+', '1995-08-22', N'FEMALE', N'58 Anna Salai, Thousand Lights', N'Chennai', 13.0604000, 80.2496000, '2026-05-01', N'AVAILABLE'),
(3, 8, N'B+', '1990-11-03', N'MALE', N'12 Mount Road, Guindy', N'Chennai', 13.0067000, 80.2020000, '2026-01-15', N'AVAILABLE'),
(4, 9, N'AB+', '1998-03-30', N'FEMALE', N'89 Velachery Main Road', N'Chennai', 12.9759000, 80.2212000, '2026-06-20', N'UNAVAILABLE'),
(5, 10, N'O+', '1994-07-12', N'MALE', N'45 OMR IT Corridor, Sholinganallur', N'Chennai', 12.9010000, 80.2279000, '2026-02-14', N'AVAILABLE'),
(6, 11, N'A-', '1996-12-05', N'FEMALE', N'102 ECR Highway, Adyar', N'Chennai', 13.0012000, 80.2565000, '2026-03-11', N'TEMPORARILY_UNAVAILABLE');
SET IDENTITY_INSERT dbo.donor_profiles OFF;
GO

-- 3. Insert Hospitals
SET IDENTITY_INSERT dbo.hospitals ON;
INSERT INTO dbo.hospitals (id, user_id, hospital_name, registration_number, address, city, latitude, longitude, contact_number) VALUES
(1, 2, N'City General Hospital', N'HOSP-2026-001', N'100 Greams Road, Thousand Lights', N'Chennai', 13.0600000, 80.2500000, N'+91 44 2836 0001'),
(2, 5, N'St. Jude Emergency Trauma Center', N'HOSP-2026-002', N'45 Healthcare Boulevard, Kilpauk', N'Chennai', 13.0800000, 80.2400000, N'+91 44 2836 0003');
SET IDENTITY_INSERT dbo.hospitals OFF;
GO

-- 4. Insert Blood Banks
SET IDENTITY_INSERT dbo.blood_banks ON;
INSERT INTO dbo.blood_banks (id, user_id, blood_bank_name, address, city, latitude, longitude, contact_number) VALUES
(1, 3, N'Metro Central Blood Bank', N'75 LifeLine Road, Egmore', N'Chennai', 13.0750000, 80.2600000, N'+91 44 2836 0002'),
(2, 6, N'Red Cross Regional Blood Vault', N'30 Civic Center Square, George Town', N'Chennai', 13.0900000, 80.2800000, N'+91 44 2836 0004');
SET IDENTITY_INSERT dbo.blood_banks OFF;
GO

-- 5. Insert Blood Inventory
SET IDENTITY_INSERT dbo.blood_inventory ON;
INSERT INTO dbo.blood_inventory (id, blood_bank_id, blood_group, component_type, quantity, collection_date, expiry_date, status) VALUES
(1, 1, N'O-', N'RBC', 2, '2026-08-10', '2026-08-30', N'AVAILABLE'),
(2, 1, N'A+', N'RBC', 15, '2026-08-15', '2026-09-20', N'AVAILABLE'),
(3, 1, N'B+', N'PLASMA', 8, '2026-08-01', '2026-09-15', N'AVAILABLE'),
(4, 1, N'AB+', N'PLATELETS', 3, '2026-08-22', '2026-08-27', N'AVAILABLE'),
(5, 1, N'O+', N'WHOLE_BLOOD', 20, '2026-08-18', '2026-09-25', N'AVAILABLE'),
(6, 2, N'O-', N'WHOLE_BLOOD', 1, '2026-08-12', '2026-08-28', N'AVAILABLE'),
(7, 2, N'A-', N'RBC', 4, '2026-08-05', '2026-09-10', N'AVAILABLE'),
(8, 2, N'B-', N'RBC', 2, '2026-08-20', '2026-09-30', N'AVAILABLE');
SET IDENTITY_INSERT dbo.blood_inventory OFF;
GO

-- 6. Insert Blood Requests
SET IDENTITY_INSERT dbo.blood_requests ON;
INSERT INTO dbo.blood_requests (id, hospital_id, blood_group, component_type, quantity_required, urgency, patient_reference, required_by, location, latitude, longitude, status) VALUES
(1, 1, N'O-', N'RBC', 2, N'CRITICAL', N'PAT-EMG-9021', '2026-08-26 02:00:00', N'ICU Ward 3, Greams Road, Chennai', 13.0600000, 80.2500000, N'MATCHING'),
(2, 1, N'A+', N'RBC', 3, N'HIGH', N'PAT-SURG-4410', '2026-08-26 12:00:00', N'Operating Theater 2, Greams Road', 13.0600000, 80.2500000, N'NOTIFIED'),
(3, 2, N'B+', N'PLATELETS', 5, N'NORMAL', N'PAT-ONCO-1102', '2026-08-27 18:00:00', N'St. Jude Room 402, Kilpauk, Chennai', 13.0800000, 80.2400000, N'CREATED');
SET IDENTITY_INSERT dbo.blood_requests OFF;
GO

-- 7. Insert Donor Matches
SET IDENTITY_INSERT dbo.donor_matches ON;
INSERT INTO dbo.donor_matches (id, request_id, donor_id, distance, compatibility_status, match_score, response_status) VALUES
(1, 1, 1, 1.20, 1, 98.50, N'PENDING'),
(2, 2, 2, 3.40, 1, 92.00, N'ACCEPTED'),
(3, 2, 3, 2.10, 1, 89.50, N'PENDING');
SET IDENTITY_INSERT dbo.donor_matches OFF;
GO

-- 8. Insert Notifications
SET IDENTITY_INSERT dbo.notifications ON;
INSERT INTO dbo.notifications (id, user_id, request_id, notification_type, title, message, status) VALUES
(1, 4, 1, N'EMERGENCY_REQUEST', N'CRITICAL BLOOD EMERGENCY: O- Needed Immediately', N'City General Hospital requires 2 units of O- RBC blood for ICU Ward 3. Distance: ~1.2 km.', N'UNREAD'),
(2, 2, 2, N'DONOR_RESPONSE', N'Emergency Donor Accepted', N'Donor Sarah Jenkins (+91 98411 12345) accepted your request for OT 2.', N'READ'),
(3, 3, NULL, N'EXPIRY_ALERT', N'Inventory Expiry Warning', N'2 units of O- RBC at Metro Central Blood Bank expire in less than 5 days.', N'UNREAD');
SET IDENTITY_INSERT dbo.notifications OFF;
GO

-- 9. Insert Donations
SET IDENTITY_INSERT dbo.donations ON;
INSERT INTO dbo.donations (id, donor_id, blood_bank_id, blood_group, donation_date, quantity, notes) VALUES
(1, 1, 1, N'O-', '2026-04-10', 1, N'Regular voluntary donation at Metro Central Bank.'),
(2, 2, 1, N'A+', '2026-05-01', 1, N'Emergency response donation.'),
(3, 3, 2, N'B+', '2026-01-15', 1, N'Red Cross donation drive.');
SET IDENTITY_INSERT dbo.donations OFF;
GO

-- 10. Insert Audit Logs
SET IDENTITY_INSERT dbo.audit_logs ON;
INSERT INTO dbo.audit_logs (id, user_id, action, entity_type, entity_id) VALUES
(1, 1, N'SYSTEM_INITIALIZED', N'SYSTEM', 1),
(2, 2, N'CREATE_EMERGENCY_REQUEST', N'BLOOD_REQUEST', 1),
(3, 3, N'ADD_INVENTORY_STOCK', N'BLOOD_INVENTORY', 1);
SET IDENTITY_INSERT dbo.audit_logs OFF;
GO

-- ====================================================================
-- 5. VERIFICATION QUERIES (Displays all 10 tables & inserted data in SSMS)
-- ====================================================================

PRINT N'✅ Database and all 10 tables created and populated successfully!';
GO

PRINT N'--- 1. USERS ---';
SELECT * FROM dbo.users;
GO

PRINT N'--- 2. DONOR PROFILES ---';
SELECT * FROM dbo.donor_profiles;
GO

PRINT N'--- 3. HOSPITALS ---';
SELECT * FROM dbo.hospitals;
GO

PRINT N'--- 4. BLOOD BANKS ---';
SELECT * FROM dbo.blood_banks;
GO

PRINT N'--- 5. BLOOD INVENTORY ---';
SELECT * FROM dbo.blood_inventory;
GO

PRINT N'--- 6. BLOOD REQUESTS ---';
SELECT * FROM dbo.blood_requests;
GO

PRINT N'--- 7. DONOR MATCHES ---';
SELECT * FROM dbo.donor_matches;
GO

PRINT N'--- 8. NOTIFICATIONS ---';
SELECT * FROM dbo.notifications;
GO

PRINT N'--- 9. DONATIONS ---';
SELECT * FROM dbo.donations;
GO

PRINT N'--- 10. AUDIT LOGS ---';
SELECT * FROM dbo.audit_logs;
GO
