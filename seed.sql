-- ====================================================================
-- AI-Assisted Blood Donor & Emergency Management System Seed Data
-- Database: blood_emergency_db
-- ====================================================================

USE `blood_emergency_db`;

-- Disable Foreign Key checks for clean insertion
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE `audit_logs`;
TRUNCATE TABLE `donations`;
TRUNCATE TABLE `notifications`;
TRUNCATE TABLE `donor_matches`;
TRUNCATE TABLE `blood_requests`;
TRUNCATE TABLE `blood_inventory`;
TRUNCATE TABLE `blood_banks`;
TRUNCATE TABLE `hospitals`;
TRUNCATE TABLE `donor_profiles`;
TRUNCATE TABLE `users`;
SET FOREIGN_KEY_CHECKS = 1;

-- Password for all seed users: Password123!
-- Hash: $2a$10$cblyArG7qvXlTKkdwG2CUOYUdJyzB9NpV2upp8NH9Iuuwax/NC5AW

-- 1. Seed Users (Admin, Hospitals, Blood Banks, Donors) - Indian Mobile & Landline Numbers
INSERT INTO `users` (`id`, `name`, `email`, `phone`, `password_hash`, `role`, `status`) VALUES
(1, 'System Administrator', 'admin@example.com', '+91 98401 23456', '$2a$10$cblyArG7qvXlTKkdwG2CUOYUdJyzB9NpV2upp8NH9Iuuwax/NC5AW', 'ADMIN', 'ACTIVE'),
(2, 'City General Hospital', 'hospital@example.com', '+91 44 2836 0001', '$2a$10$cblyArG7qvXlTKkdwG2CUOYUdJyzB9NpV2upp8NH9Iuuwax/NC5AW', 'HOSPITAL', 'ACTIVE'),
(3, 'Metro Central Blood Bank', 'bloodbank@example.com', '+91 44 2836 0002', '$2a$10$cblyArG7qvXlTKkdwG2CUOYUdJyzB9NpV2upp8NH9Iuuwax/NC5AW', 'BLOOD_BANK', 'ACTIVE'),
(4, 'John Doe (Universal Donor)', 'donor@example.com', '+91 98410 98765', '$2a$10$cblyArG7qvXlTKkdwG2CUOYUdJyzB9NpV2upp8NH9Iuuwax/NC5AW', 'DONOR', 'ACTIVE'),
(5, 'St. Jude Emergency Center', 'stjude@example.com', '+91 44 2836 0003', '$2a$10$cblyArG7qvXlTKkdwG2CUOYUdJyzB9NpV2upp8NH9Iuuwax/NC5AW', 'HOSPITAL', 'ACTIVE'),
(6, 'Red Cross Regional Blood Center', 'redcross@example.com', '+91 44 2836 0004', '$2a$10$cblyArG7qvXlTKkdwG2CUOYUdJyzB9NpV2upp8NH9Iuuwax/NC5AW', 'BLOOD_BANK', 'ACTIVE'),
(7, 'Sarah Jenkins', 'sarah.j@example.com', '+91 98411 12345', '$2a$10$cblyArG7qvXlTKkdwG2CUOYUdJyzB9NpV2upp8NH9Iuuwax/NC5AW', 'DONOR', 'ACTIVE'),
(8, 'Michael Chang', 'm.chang@example.com', '+91 98412 23456', '$2a$10$cblyArG7qvXlTKkdwG2CUOYUdJyzB9NpV2upp8NH9Iuuwax/NC5AW', 'DONOR', 'ACTIVE'),
(9, 'Priya Sharma', 'priya.s@example.com', '+91 98413 34567', '$2a$10$cblyArG7qvXlTKkdwG2CUOYUdJyzB9NpV2upp8NH9Iuuwax/NC5AW', 'DONOR', 'ACTIVE'),
(10, 'David Miller', 'd.miller@example.com', '+91 98414 45678', '$2a$10$cblyArG7qvXlTKkdwG2CUOYUdJyzB9NpV2upp8NH9Iuuwax/NC5AW', 'DONOR', 'ACTIVE'),
(11, 'Elena Rostova', 'e.rostova@example.com', '+91 98415 56789', '$2a$10$cblyArG7qvXlTKkdwG2CUOYUdJyzB9NpV2upp8NH9Iuuwax/NC5AW', 'DONOR', 'ACTIVE');

-- 2. Seed Donor Profiles (Indian Addresses & Cities)
INSERT INTO `donor_profiles` (`id`, `user_id`, `blood_group`, `date_of_birth`, `gender`, `address`, `city`, `latitude`, `longitude`, `last_donation_date`, `availability_status`) VALUES
(1, 4, 'O-', '1992-05-15', 'MALE', '124 Park Road, T. Nagar', 'Chennai', 13.0418000, 80.2341000, '2026-04-10', 'AVAILABLE'),
(2, 7, 'A+', '1995-08-22', 'FEMALE', '58 Anna Salai, Thousand Lights', 'Chennai', 13.0604000, 80.2496000, '2026-05-01', 'AVAILABLE'),
(3, 8, 'B+', '1990-11-03', 'MALE', '12 Mount Road, Guindy', 'Chennai', 13.0067000, 80.2020000, '2026-01-15', 'AVAILABLE'),
(4, 9, 'AB+', '1998-03-30', 'FEMALE', '89 Velachery Main Road', 'Chennai', 12.9759000, 80.2212000, '2026-06-20', 'UNAVAILABLE'),
(5, 10, 'O+', '1994-07-12', 'MALE', '45 OMR IT Corridor, Sholinganallur', 'Chennai', 12.9010000, 80.2279000, '2026-02-14', 'AVAILABLE'),
(6, 11, 'A-', '1996-12-05', 'FEMALE', '102 ECR Highway, Adyar', 'Chennai', 13.0012000, 80.2565000, '2026-03-11', 'TEMPORARILY_UNAVAILABLE');

-- 3. Seed Hospitals
INSERT INTO `hospitals` (`id`, `user_id`, `hospital_name`, `registration_number`, `address`, `city`, `latitude`, `longitude`, `contact_number`) VALUES
(1, 2, 'City General Hospital', 'HOSP-2026-001', '100 Greams Road, Thousand Lights', 'Chennai', 13.0600000, 80.2500000, '+91 44 2836 0001'),
(2, 5, 'St. Jude Emergency Trauma Center', 'HOSP-2026-002', '45 Healthcare Boulevard, Kilpauk', 'Chennai', 13.0800000, 80.2400000, '+91 44 2836 0003');

-- 4. Seed Blood Banks
INSERT INTO `blood_banks` (`id`, `user_id`, `blood_bank_name`, `address`, `city`, `latitude`, `longitude`, `contact_number`) VALUES
(1, 3, 'Metro Central Blood Bank', '75 LifeLine Road, Egmore', 'Chennai', 13.0750000, 80.2600000, '+91 44 2836 0002'),
(2, 6, 'Red Cross Regional Blood Vault', '30 Civic Center Square, George Town', 'Chennai', 13.0900000, 80.2800000, '+91 44 2836 0004');

-- 5. Seed Blood Inventory (Includes Expiring Soon & Low Stock items)
INSERT INTO `blood_inventory` (`id`, `blood_bank_id`, `blood_group`, `component_type`, `quantity`, `collection_date`, `expiry_date`, `status`) VALUES
(1, 1, 'O-', 'RBC', 2, '2026-08-10', '2026-08-30', 'AVAILABLE'), -- Expiring soon
(2, 1, 'A+', 'RBC', 15, '2026-08-15', '2026-09-20', 'AVAILABLE'),
(3, 1, 'B+', 'PLASMA', 8, '2026-08-01', '2026-09-15', 'AVAILABLE'),
(4, 1, 'AB+', 'PLATELETS', 3, '2026-08-22', '2026-08-27', 'AVAILABLE'), -- Low stock & Expiring
(5, 1, 'O+', 'WHOLE_BLOOD', 20, '2026-08-18', '2026-09-25', 'AVAILABLE'),
(6, 2, 'O-', 'WHOLE_BLOOD', 1, '2026-08-12', '2026-08-28', 'AVAILABLE'), -- Critical low stock
(7, 2, 'A-', 'RBC', 4, '2026-08-05', '2026-09-10', 'AVAILABLE'),
(8, 2, 'B-', 'RBC', 2, '2026-08-20', '2026-09-30', 'AVAILABLE');

-- 6. Seed Blood Requests (Emergency Requests)
INSERT INTO `blood_requests` (`id`, `hospital_id`, `blood_group`, `component_type`, `quantity_required`, `urgency`, `patient_reference`, `required_by`, `location`, `latitude`, `longitude`, `status`) VALUES
(1, 1, 'O-', 'RBC', 2, 'CRITICAL', 'PAT-EMG-9021', '2026-08-26 02:00:00', 'ICU Ward 3, Greams Road, Chennai', 13.0600000, 80.2500000, 'MATCHING'),
(2, 1, 'A+', 'RBC', 3, 'HIGH', 'PAT-SURG-4410', '2026-08-26 12:00:00', 'Operating Theater 2, Greams Road', 13.0600000, 80.2500000, 'NOTIFIED'),
(3, 2, 'B+', 'PLATELETS', 5, 'NORMAL', 'PAT-ONCO-1102', '2026-08-27 18:00:00', 'St. Jude Room 402, Kilpauk, Chennai', 13.0800000, 80.2400000, 'CREATED');

-- 7. Seed Donor Matches
INSERT INTO `donor_matches` (`id`, `request_id`, `donor_id`, `distance`, `compatibility_status`, `match_score`, `response_status`) VALUES
(1, 1, 1, 1.20, 1, 98.50, 'PENDING'),
(2, 2, 2, 3.40, 1, 92.00, 'ACCEPTED'),
(3, 2, 3, 2.10, 1, 89.50, 'PENDING');

-- 8. Seed Notifications
INSERT INTO `notifications` (`id`, `user_id`, `request_id`, `notification_type`, `title`, `message`, `status`) VALUES
(1, 4, 1, 'EMERGENCY_REQUEST', 'CRITICAL BLOOD EMERGENCY: O- Needed Immediately', 'City General Hospital requires 2 units of O- RBC blood for ICU Ward 3. Distance: ~1.2 km.', 'UNREAD'),
(2, 2, 2, 'DONOR_RESPONSE', 'Emergency Donor Accepted', 'Donor Sarah Jenkins (+91 98411 12345) accepted your request for OT 2.', 'READ'),
(3, 3, NULL, 'EXPIRY_ALERT', 'Inventory Expiry Warning', '2 units of O- RBC at Metro Central Blood Bank expire in less than 5 days.', 'UNREAD');

-- 9. Seed Donation Records
INSERT INTO `donations` (`id`, `donor_id`, `blood_bank_id`, `blood_group`, `donation_date`, `quantity`, `notes`) VALUES
(1, 1, 1, 'O-', '2026-04-10', 1, 'Regular voluntary donation at Metro Central Bank.'),
(2, 2, 1, 'A+', '2026-05-01', 1, 'Emergency response donation.'),
(3, 3, 2, 'B+', '2026-01-15', 1, 'Red Cross donation drive.');

-- 10. Seed Audit Logs
INSERT INTO `audit_logs` (`id`, `user_id`, `action`, `entity_type`, `entity_id`) VALUES
(1, 1, 'SYSTEM_INITIALIZED', 'SYSTEM', 1),
(2, 2, 'CREATE_EMERGENCY_REQUEST', 'BLOOD_REQUEST', 1),
(3, 3, 'ADD_INVENTORY_STOCK', 'BLOOD_INVENTORY', 1);
