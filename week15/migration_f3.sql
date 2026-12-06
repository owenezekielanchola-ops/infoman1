-- INFOMAN1 Week 15 (F3) - Application User Table Migration
-- Run as Schema Maintainer (root) AFTER week13/schema.sql and week14/migration_f2.sql.

USE vetclinic_f1;

CREATE TABLE IF NOT EXISTS clinic_user (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL,
    password_hash VARCHAR(100) NOT NULL,
    role VARCHAR(20) NOT NULL,
    enabled BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT uk_clinic_user_username UNIQUE (username),
    CONSTRAINT chk_clinic_user_role CHECK (role IN ('READER', 'MANAGER'))
) ENGINE=InnoDB;
