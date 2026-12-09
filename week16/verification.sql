-- INFOMAN1 Week 16 (F4) - Report Verification, Constraint Checks, and EXPLAIN Plan
-- Runs against a disposable test database (vetclinic_f4_test) so vetclinic_f1 is untouched.
-- Target: MySQL 8.0.16+ (InnoDB)
-- Invocation: mysql --force -h 127.0.0.1 -P 3307 -u root -p -t < week16/verification.sql
--   (--force prints the 3 expected constraint errors at the end without aborting;
--    vetclinic_f4_test remains fully built and seeded for Step 2 Maven tests.)

DROP DATABASE IF EXISTS vetclinic_f4_test;
CREATE DATABASE vetclinic_f4_test CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE vetclinic_f4_test;

CREATE TABLE owner (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(120) NOT NULL,
    CONSTRAINT uk_owner_phone UNIQUE (phone),
    CONSTRAINT uk_owner_email UNIQUE (email),
    CONSTRAINT chk_owner_phone_len CHECK (CHAR_LENGTH(TRIM(phone)) >= 7)
) ENGINE=InnoDB;

CREATE TABLE veterinarian (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    license_number VARCHAR(50) NOT NULL,
    specialization VARCHAR(100) NOT NULL,
    CONSTRAINT uk_vet_license UNIQUE (license_number)
) ENGINE=InnoDB;

CREATE TABLE vaccine (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    manufacturer VARCHAR(100) NOT NULL,
    stock_doses INT NOT NULL DEFAULT 10,
    CONSTRAINT uk_vaccine_name UNIQUE (name),
    CONSTRAINT chk_vaccine_stock CHECK (stock_doses >= 0)
) ENGINE=InnoDB;

CREATE TABLE pet (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    microchip_number VARCHAR(50) NOT NULL,
    name VARCHAR(100) NOT NULL,
    species VARCHAR(50) NOT NULL,
    breed VARCHAR(80) NULL,
    owner_id BIGINT NOT NULL,
    CONSTRAINT uk_pet_microchip UNIQUE (microchip_number),
    CONSTRAINT fk_pet_owner FOREIGN KEY (owner_id) REFERENCES owner(id)
) ENGINE=InnoDB;

CREATE TABLE appointment (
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

CREATE TABLE vaccination_record (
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

CREATE TABLE clinic_user (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL,
    password_hash VARCHAR(100) NOT NULL,
    role VARCHAR(20) NOT NULL,
    enabled BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT uk_clinic_user_username UNIQUE (username),
    CONSTRAINT chk_clinic_user_role CHECK (role IN ('READER', 'MANAGER'))
) ENGINE=InnoDB;

CREATE OR REPLACE VIEW v_clinic_appointment_summary AS
SELECT
    a.id AS appointment_id,
    a.appointment_date,
    a.reason,
    a.fee,
    a.status,
    p.id AS pet_id,
    p.microchip_number,
    p.name AS pet_name,
    p.species,
    o.id AS owner_id,
    o.full_name AS owner_name,
    o.phone AS owner_phone,
    v.id AS vet_id,
    v.full_name AS vet_name,
    v.specialization AS vet_specialization
FROM appointment a
JOIN pet p ON p.id = a.pet_id
JOIN owner o ON o.id = p.owner_id
JOIN veterinarian v ON v.id = a.vet_id;

-- Deterministic seed (Owner 1 has 2 pets; Owner 4 has 0 pets)
INSERT INTO owner (id, full_name, phone, email) VALUES
(1, 'Maria Santos', '09171234501', 'maria.santos@example.test'),
(2, 'Carlo Reyes', '09171234502', 'carlo.reyes@example.test'),
(3, 'Elena Mendoza', '09171234503', 'elena.mendoza@example.test'),
(4, 'Paolo Navarro', '09171234504', 'paolo.navarro@example.test');

INSERT INTO veterinarian (id, full_name, license_number, specialization) VALUES
(1, 'Dr. Nina Villanueva', 'VET-2026-101', 'Small Animal Medicine'),
(2, 'Dr. Marco Bautista', 'VET-2026-102', 'Veterinary Surgery'),
(3, 'Dr. Liza Soriano', 'VET-2026-103', 'Preventive Care');

INSERT INTO vaccine (id, name, manufacturer, stock_doses) VALUES
(1, 'Rabies Guard', 'BioPet Labs', 10),
(2, 'DHPPi 5-in-1', 'CanineShield', 10),
(3, 'FVRCP Core', 'FelineCare', 10);

INSERT INTO pet (id, microchip_number, name, species, breed, owner_id) VALUES
(1, 'MC-1001', 'Bantay', 'Dog', 'Aspin', 1),
(2, 'MC-1002', 'Luna', 'Cat', 'Siamese', 2),
(3, 'MC-1003', 'Max', 'Dog', 'Golden Retriever', 1),
(4, 'MC-1004', 'Muning', 'Cat', 'Puspin', 3);

INSERT INTO appointment (id, appointment_date, reason, fee, status, pet_id, vet_id) VALUES
(1, '2026-11-18 09:30:00', 'Annual wellness checkup', 650.00, 'SCHEDULED', 1, 1),
(2, '2026-11-18 11:00:00', 'Skin allergy consultation', 800.00, 'SCHEDULED', 2, 3),
(3, '2026-11-19 14:00:00', 'Post-surgery follow-up', 500.00, 'COMPLETED', 3, 2),
(4, '2026-11-20 10:15:00', 'Dental cleaning assessment', 750.00, 'SCHEDULED', 4, 1);

INSERT INTO vaccination_record (id, pet_id, vaccine_id, administered_date, next_due_date) VALUES
(1, 1, 1, '2026-10-01', '2027-10-01'),
(2, 2, 3, '2026-10-05', '2027-10-05'),
(3, 3, 2, '2026-10-12', '2027-10-12');

-- 1. Report verification: LEFT JOIN preserves Owner 4 (0 pets) vs Owner 1 (2 pets)
SELECT
    o.id AS owner_id,
    o.full_name,
    COUNT(p.id) AS total_pets,
    COUNT(CASE WHEN p.species = 'Dog' THEN 1 END) AS dog_count
FROM owner o
LEFT JOIN pet p ON p.owner_id = o.id
GROUP BY o.id, o.full_name
ORDER BY o.id;

-- Contrast: putting child filter in ON keeps Owner 4 with 0 dogs
SELECT
    o.id AS owner_id,
    o.full_name,
    COUNT(p.id) AS dog_count_left_join_on
FROM owner o
LEFT JOIN pet p ON p.owner_id = o.id AND p.species = 'Dog'
GROUP BY o.id, o.full_name
ORDER BY o.id;

-- 2. View report verification (exact expected rows and total scheduled fees = 2200.00)
SELECT appointment_id, pet_name, owner_name, vet_name, status, fee
FROM v_clinic_appointment_summary
WHERE status = 'SCHEDULED'
ORDER BY appointment_id;

SELECT SUM(fee) AS total_scheduled_fees
FROM v_clinic_appointment_summary
WHERE status = 'SCHEDULED';

-- 3. EXPLAIN FORMAT=TREE on joined summary view and species filter
EXPLAIN FORMAT=TREE
SELECT appointment_id, pet_name, owner_name, vet_name, status, fee
FROM v_clinic_appointment_summary
WHERE status = 'SCHEDULED'
ORDER BY appointment_id;

EXPLAIN FORMAT=TREE
SELECT id, microchip_number, name, species, owner_id
FROM pet
WHERE species = 'Dog'
ORDER BY id;

-- 4. Constraint Rejection Tests (run script with --force to observe all 3 expected errors)
-- TC-06: Duplicate UNIQUE microchip_number ('MC-1001') -> Expected ERROR 1062
SELECT '--- TC-06: Duplicate UNIQUE microchip (expected ERROR 1062) ---' AS constraint_check;
INSERT INTO pet (microchip_number, name, species, breed, owner_id)
VALUES ('MC-1001', 'DuplicatePet', 'Dog', 'Aspin', 1);

-- TC-07: Invalid FOREIGN KEY owner_id (999) -> Expected ERROR 1452
SELECT '--- TC-07: Invalid FK owner_id=999 (expected ERROR 1452) ---' AS constraint_check;
INSERT INTO pet (microchip_number, name, species, breed, owner_id)
VALUES ('MC-9999', 'OrphanPet', 'Cat', 'Puspin', 999);

-- TC-14: Negative vaccine stock CHECK constraint -> Expected ERROR 3819
SELECT '--- TC-14: Negative vaccine stock_doses=-1 (expected ERROR 3819) ---' AS constraint_check;
UPDATE vaccine SET stock_doses = -1 WHERE id = 1;
