-- INFOMAN1 Week 17 (F5) Release - 01_schema.sql
-- Run as Schema Maintainer against an empty target database (e.g. mysql target_db < 01_schema.sql).
-- Target: MySQL 8.0.16+ (InnoDB)

CREATE TABLE IF NOT EXISTS owner (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(120) NOT NULL,
    CONSTRAINT uk_owner_phone UNIQUE (phone),
    CONSTRAINT uk_owner_email UNIQUE (email),
    CONSTRAINT chk_owner_phone_len CHECK (CHAR_LENGTH(TRIM(phone)) >= 7)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS veterinarian (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    license_number VARCHAR(50) NOT NULL,
    specialization VARCHAR(100) NOT NULL,
    CONSTRAINT uk_vet_license UNIQUE (license_number)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS vaccine (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    manufacturer VARCHAR(100) NOT NULL,
    stock_doses INT NOT NULL DEFAULT 10,
    CONSTRAINT uk_vaccine_name UNIQUE (name),
    CONSTRAINT chk_vaccine_stock CHECK (stock_doses >= 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS pet (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    microchip_number VARCHAR(50) NOT NULL,
    name VARCHAR(100) NOT NULL,
    species VARCHAR(50) NOT NULL,
    breed VARCHAR(80) NULL,
    owner_id BIGINT NOT NULL,
    CONSTRAINT uk_pet_microchip UNIQUE (microchip_number),
    CONSTRAINT fk_pet_owner FOREIGN KEY (owner_id) REFERENCES owner(id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS appointment (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    appointment_date DATETIME NOT NULL,
    reason VARCHAR(255) NOT NULL,
    fee DECIMAL(10, 2) NOT NULL DEFAULT 500.00,
    status VARCHAR(20) NOT NULL DEFAULT 'SCHEDULED',
    pet_id BIGINT NOT NULL,
    vet_id BIGINT NOT NULL,
    CONSTRAINT fk_appointment_pet FOREIGN KEY (pet_id) REFERENCES pet(id),
    CONSTRAINT fk_appointment_vet FOREIGN KEY (vet_id) REFERENCES veterinarian(id),
    CONSTRAINT chk_appointment_fee CHECK (fee >= 0.00),
    CONSTRAINT chk_appointment_status CHECK (status IN ('SCHEDULED', 'COMPLETED', 'CANCELLED'))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS vaccination_record (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    pet_id BIGINT NOT NULL,
    vaccine_id BIGINT NOT NULL,
    administered_date DATE NOT NULL,
    next_due_date DATE NULL,
    CONSTRAINT uk_pet_vaccine_date UNIQUE (pet_id, vaccine_id, administered_date),
    CONSTRAINT fk_vaccination_pet FOREIGN KEY (pet_id) REFERENCES pet(id),
    CONSTRAINT fk_vaccination_vaccine FOREIGN KEY (vaccine_id) REFERENCES vaccine(id),
    CONSTRAINT chk_vaccination_dates CHECK (next_due_date IS NULL OR next_due_date >= administered_date)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS clinic_user (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL,
    password_hash VARCHAR(100) NOT NULL,
    role VARCHAR(20) NOT NULL,
    enabled BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT uk_clinic_user_username UNIQUE (username),
    CONSTRAINT chk_clinic_user_role CHECK (role IN ('READER', 'MANAGER'))
) ENGINE=InnoDB;
