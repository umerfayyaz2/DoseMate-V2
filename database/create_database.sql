-- ============================================================================
-- DoseMate V2 — Database Schema Definition
-- Database Name: dosemate_v2
-- Character Set: utf8mb4 / utf8mb4_unicode_ci
-- Architecture: Single-user scoped healthcare medication tracker
--
-- STRICT SAFETY NOTICE:
-- This script defines the DDL schema for DoseMate V2.
-- DO NOT execute this script until Phase 3 approval.
-- Existing database 'dosemate_db' must remain completely untouched.
-- ============================================================================

CREATE DATABASE IF NOT EXISTS `dosemate_v2` 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE `dosemate_v2`;

-- ============================================================================
-- 1. Users Table
-- Persists user credentials, profile information, and IANA timezone.
-- ============================================================================
CREATE TABLE IF NOT EXISTS `users` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `full_name` VARCHAR(255) NOT NULL,
  `email` VARCHAR(255) NOT NULL,
  `password_hash` VARCHAR(255) NOT NULL,
  `date_of_birth` DATE DEFAULT NULL,
  `gender` VARCHAR(50) DEFAULT NULL,
  `country` VARCHAR(100) DEFAULT NULL,
  `timezone` VARCHAR(50) NOT NULL DEFAULT 'UTC',
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_users_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 2. Medicines Table
-- Stores user prescriptions with decimal dosage quantities (units_per_dose).
-- ============================================================================
CREATE TABLE IF NOT EXISTS `medicines` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `user_id` BIGINT NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `dosage` VARCHAR(100) NOT NULL,
  `dosage_unit` VARCHAR(50) NOT NULL,
  `medicine_type` VARCHAR(50) NOT NULL,
  `units_per_dose` DECIMAL(10,2) NOT NULL DEFAULT 1.00,
  `start_date` DATE NOT NULL,
  `end_date` DATE DEFAULT NULL,
  `ongoing` TINYINT(1) NOT NULL DEFAULT 0,
  `paused` TINYINT(1) NOT NULL DEFAULT 0,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`),
  KEY `idx_medicines_user_id` (`user_id`),
  CONSTRAINT `fk_medicines_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `chk_medicines_type` CHECK (`medicine_type` IN ('TABLET', 'CAPSULE', 'SYRUP', 'INJECTION', 'DROPS', 'CREAM'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 3. Medication Schedules Table
-- Recurring template defining daily dosing times and active days of the week.
-- ============================================================================
CREATE TABLE IF NOT EXISTS `medication_schedules` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `medicine_id` BIGINT NOT NULL,
  `frequency_type` VARCHAR(50) NOT NULL DEFAULT 'ONCE_DAILY',
  `times_per_day` INT NOT NULL DEFAULT 1,
  `dose_times` VARCHAR(255) NOT NULL,
  `selected_days` VARCHAR(255) NOT NULL DEFAULT 'EVERY_DAY',
  `duration_days` INT DEFAULT NULL,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`),
  KEY `idx_schedules_medicine_id` (`medicine_id`),
  CONSTRAINT `fk_schedules_medicine` FOREIGN KEY (`medicine_id`) REFERENCES `medicines` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 4. Dose Records Table
-- Tracks discrete dose occurrences with snapshot columns to preserve patient
-- history even if the primary medicine prescription is later deleted.
-- Timestamps are stored in UTC using DATETIME(6).
-- ============================================================================
CREATE TABLE IF NOT EXISTS `dose_records` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `medicine_id` BIGINT DEFAULT NULL,
  `user_id` BIGINT NOT NULL,
  `medicine_name` VARCHAR(255) NOT NULL DEFAULT '',
  `dosage` VARCHAR(100) NOT NULL DEFAULT '',
  `dosage_unit` VARCHAR(50) NOT NULL DEFAULT '',
  `medicine_type` VARCHAR(50) NOT NULL DEFAULT '',
  `units_per_dose` DECIMAL(10,2) NOT NULL DEFAULT 1.00,
  `scheduled_time` DATETIME(6) NOT NULL,
  `status` VARCHAR(20) NOT NULL DEFAULT 'PENDING',
  `taken_at` DATETIME(6) DEFAULT NULL,
  `acted_at` DATETIME(6) DEFAULT NULL,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`),
  KEY `idx_dose_records_medicine_id` (`medicine_id`),
  KEY `idx_dose_records_user_id` (`user_id`),
  KEY `idx_dose_records_scheduled_time` (`scheduled_time`),
  KEY `idx_dose_records_status` (`status`),
  KEY `idx_dose_records_user_scheduled` (`user_id`, `scheduled_time`),
  UNIQUE KEY `uq_dose_records_med_scheduled` (`medicine_id`, `scheduled_time`),
  CONSTRAINT `fk_dose_records_medicine` FOREIGN KEY (`medicine_id`) REFERENCES `medicines` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_dose_records_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `chk_dose_records_status` CHECK (`status` IN ('PENDING', 'TAKEN', 'SKIPPED', 'MISSED'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 5. Inventory Table
-- Tracks remaining medicine stock using DECIMAL(10,2) to support fractional units.
-- ============================================================================
CREATE TABLE IF NOT EXISTS `inventory` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `medicine_id` BIGINT NOT NULL,
  `current_quantity` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `unit` VARCHAR(50) NOT NULL,
  `low_stock_threshold` DECIMAL(10,2) NOT NULL DEFAULT 5.00,
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_inventory_medicine_id` (`medicine_id`),
  CONSTRAINT `fk_inventory_medicine` FOREIGN KEY (`medicine_id`) REFERENCES `medicines` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
