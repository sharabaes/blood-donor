-- ====================================================================
-- AI-Assisted Blood Donor & Emergency Management System Schema
-- Database: blood_emergency_db
-- Target: MySQL 8.0+
-- ====================================================================

CREATE DATABASE IF NOT EXISTS `blood_emergency_db` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `blood_emergency_db`;

-- Drop tables if exists in reverse dependency order
DROP TABLE IF EXISTS `audit_logs`;
DROP TABLE IF EXISTS `donations`;
DROP TABLE IF EXISTS `notifications`;
DROP TABLE IF EXISTS `donor_matches`;
DROP TABLE IF EXISTS `blood_requests`;
DROP TABLE IF EXISTS `blood_inventory`;
DROP TABLE IF EXISTS `blood_banks`;
DROP TABLE IF EXISTS `hospitals`;
DROP TABLE IF EXISTS `donor_profiles`;
DROP TABLE IF EXISTS `users`;

-- 1. Users Table
CREATE TABLE `users` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(100) NOT NULL,
  `email` VARCHAR(150) NOT NULL UNIQUE,
  `phone` VARCHAR(20) NOT NULL,
  `password_hash` VARCHAR(255) NOT NULL,
  `role` ENUM('DONOR', 'HOSPITAL', 'BLOOD_BANK', 'ADMIN') NOT NULL,
  `status` ENUM('ACTIVE', 'INACTIVE', 'PENDING', 'SUSPENDED') DEFAULT 'ACTIVE',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_users_role` (`role`),
  INDEX `idx_users_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. Donor Profiles Table
CREATE TABLE `donor_profiles` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `user_id` INT NOT NULL UNIQUE,
  `blood_group` ENUM('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-') NOT NULL,
  `date_of_birth` DATE NOT NULL,
  `gender` ENUM('MALE', 'FEMALE', 'OTHER') NOT NULL,
  `address` TEXT NOT NULL,
  `city` VARCHAR(100) NOT NULL,
  `latitude` DECIMAL(10, 7) NOT NULL DEFAULT 13.0827000,
  `longitude` DECIMAL(10, 7) NOT NULL DEFAULT 80.2707000,
  `last_donation_date` DATE DEFAULT NULL,
  `availability_status` ENUM('AVAILABLE', 'UNAVAILABLE', 'TEMPORARILY_UNAVAILABLE') DEFAULT 'AVAILABLE',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  INDEX `idx_donor_blood_group` (`blood_group`),
  INDEX `idx_donor_availability` (`availability_status`),
  INDEX `idx_donor_city` (`city`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. Hospitals Table
CREATE TABLE `hospitals` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `user_id` INT NOT NULL UNIQUE,
  `hospital_name` VARCHAR(150) NOT NULL,
  `registration_number` VARCHAR(50) NOT NULL UNIQUE,
  `address` TEXT NOT NULL,
  `city` VARCHAR(100) NOT NULL,
  `latitude` DECIMAL(10, 7) NOT NULL DEFAULT 13.0827000,
  `longitude` DECIMAL(10, 7) NOT NULL DEFAULT 80.2707000,
  `contact_number` VARCHAR(20) NOT NULL,
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. Blood Banks Table
CREATE TABLE `blood_banks` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `user_id` INT NOT NULL UNIQUE,
  `blood_bank_name` VARCHAR(150) NOT NULL,
  `address` TEXT NOT NULL,
  `city` VARCHAR(100) NOT NULL,
  `latitude` DECIMAL(10, 7) NOT NULL DEFAULT 13.0827000,
  `longitude` DECIMAL(10, 7) NOT NULL DEFAULT 80.2707000,
  `contact_number` VARCHAR(20) NOT NULL,
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. Blood Inventory Table
CREATE TABLE `blood_inventory` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `blood_bank_id` INT NOT NULL,
  `blood_group` ENUM('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-') NOT NULL,
  `component_type` ENUM('WHOLE_BLOOD', 'RBC', 'PLASMA', 'PLATELETS') NOT NULL DEFAULT 'RBC',
  `quantity` INT NOT NULL DEFAULT 0,
  `collection_date` DATE NOT NULL,
  `expiry_date` DATE NOT NULL,
  `status` ENUM('AVAILABLE', 'RESERVED', 'EXPIRED', 'DISCARDED') DEFAULT 'AVAILABLE',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`blood_bank_id`) REFERENCES `blood_banks`(`id`) ON DELETE CASCADE,
  INDEX `idx_inventory_blood_group` (`blood_group`),
  INDEX `idx_inventory_expiry` (`expiry_date`),
  INDEX `idx_inventory_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. Blood Requests Table
CREATE TABLE `blood_requests` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `hospital_id` INT NOT NULL,
  `blood_group` ENUM('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-') NOT NULL,
  `component_type` ENUM('WHOLE_BLOOD', 'RBC', 'PLASMA', 'PLATELETS') NOT NULL DEFAULT 'RBC',
  `quantity_required` INT NOT NULL DEFAULT 1,
  `urgency` ENUM('CRITICAL', 'HIGH', 'NORMAL') NOT NULL DEFAULT 'HIGH',
  `patient_reference` VARCHAR(100) DEFAULT NULL,
  `required_by` DATETIME NOT NULL,
  `location` VARCHAR(255) NOT NULL,
  `latitude` DECIMAL(10, 7) NOT NULL DEFAULT 13.0827000,
  `longitude` DECIMAL(10, 7) NOT NULL DEFAULT 80.2707000,
  `status` ENUM('CREATED', 'MATCHING', 'NOTIFIED', 'PARTIALLY_FULFILLED', 'FULFILLED', 'CANCELLED', 'EXPIRED') DEFAULT 'CREATED',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`hospital_id`) REFERENCES `hospitals`(`id`) ON DELETE CASCADE,
  INDEX `idx_requests_blood_group` (`blood_group`),
  INDEX `idx_requests_urgency` (`urgency`),
  INDEX `idx_requests_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. Donor Matches Table
CREATE TABLE `donor_matches` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `request_id` INT NOT NULL,
  `donor_id` INT NOT NULL,
  `distance` DECIMAL(8, 2) NOT NULL DEFAULT 0.00,
  `compatibility_status` BOOLEAN DEFAULT TRUE,
  `match_score` DECIMAL(5, 2) NOT NULL DEFAULT 0.00,
  `response_status` ENUM('PENDING', 'ACCEPTED', 'REJECTED', 'EXPIRED') DEFAULT 'PENDING',
  `notified_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `responded_at` TIMESTAMP NULL DEFAULT NULL,
  FOREIGN KEY (`request_id`) REFERENCES `blood_requests`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`donor_id`) REFERENCES `donor_profiles`(`id`) ON DELETE CASCADE,
  INDEX `idx_matches_request` (`request_id`),
  INDEX `idx_matches_donor` (`donor_id`),
  INDEX `idx_matches_status` (`response_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 8. Notifications Table
CREATE TABLE `notifications` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `user_id` INT NOT NULL,
  `request_id` INT DEFAULT NULL,
  `notification_type` ENUM('EMERGENCY_REQUEST', 'DONOR_RESPONSE', 'EXPIRY_ALERT', 'LOW_STOCK_ALERT', 'SYSTEM') NOT NULL,
  `title` VARCHAR(200) NOT NULL,
  `message` TEXT NOT NULL,
  `status` ENUM('UNREAD', 'READ') DEFAULT 'UNREAD',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`request_id`) REFERENCES `blood_requests`(`id`) ON DELETE SET NULL,
  INDEX `idx_notifications_user` (`user_id`),
  INDEX `idx_notifications_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 9. Donations Table
CREATE TABLE `donations` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `donor_id` INT NOT NULL,
  `blood_bank_id` INT DEFAULT NULL,
  `blood_group` ENUM('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-') NOT NULL,
  `donation_date` DATE NOT NULL,
  `quantity` INT NOT NULL DEFAULT 1,
  `notes` TEXT DEFAULT NULL,
  FOREIGN KEY (`donor_id`) REFERENCES `donor_profiles`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`blood_bank_id`) REFERENCES `blood_banks`(`id`) ON DELETE SET NULL,
  INDEX `idx_donations_donor` (`donor_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 10. Audit Logs Table
CREATE TABLE `audit_logs` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `user_id` INT DEFAULT NULL,
  `action` VARCHAR(100) NOT NULL,
  `entity_type` VARCHAR(50) NOT NULL,
  `entity_id` INT DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
