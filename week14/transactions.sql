-- INFOMAN1 Week 14 (F2) - Executable Transaction, Rollback, and Savepoint Proof
-- Prerequisites: MySQL 8.0.16+ (InnoDB). Uses a disposable test database (vetclinic_f2_test)
-- so development data in vetclinic_f1 is preserved.
-- Invocation: mysql --force -h 127.0.0.1 -P 3307 -u root -p -t < week14/transactions.sql
--   (--force allows Scenario 2's deliberate duplicate INSERT to emit ERROR 1062 and
--    continue straight into ROLLBACK and Scenario 3.)

DROP DATABASE IF EXISTS vetclinic_f2_test;
CREATE DATABASE vetclinic_f2_test CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE vetclinic_f2_test;

CREATE TABLE owner (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(120) NOT NULL,
    CONSTRAINT uk_owner_phone UNIQUE (phone),
    CONSTRAINT uk_owner_email UNIQUE (email)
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

CREATE TABLE vaccine (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    manufacturer VARCHAR(100) NOT NULL,
    stock_doses INT NOT NULL DEFAULT 10,
    CONSTRAINT uk_vaccine_name UNIQUE (name),
    CONSTRAINT chk_vaccine_stock CHECK (stock_doses >= 0)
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

INSERT INTO owner (id, full_name, phone, email) VALUES
(1, 'Maria Santos', '09171234501', 'maria.santos@example.test'),
(2, 'Carlo Reyes', '09171234502', 'carlo.reyes@example.test');

INSERT INTO pet (id, microchip_number, name, species, breed, owner_id) VALUES
(1, 'MC-1001', 'Bantay', 'Dog', 'Aspin', 1),
(2, 'MC-1002', 'Luna', 'Cat', 'Siamese', 2);

INSERT INTO vaccine (id, name, manufacturer, stock_doses) VALUES
(1, 'Rabies Guard', 'BioPet Labs', 10),
(2, 'DHPPi 5-in-1', 'CanineShield', 5),
(3, 'FVRCP Core', 'FelineCare', 1);

INSERT INTO vaccination_record (id, pet_id, vaccine_id, administered_date, next_due_date) VALUES
(1, 1, 1, '2026-10-01', '2027-10-01');

-- ============================================================================
-- SCENARIO 1: Successful Atomic Commit
-- Expected BEFORE: vaccine id=2 stock_doses=5; vaccination_record has 1 row (id=1).
-- Expected AFTER:  vaccine id=2 stock_doses=4 (ROW_COUNT()=1); vaccination_record
--                  has 2 rows (id=1 and new id=2 for pet_id=1, vaccine_id=2, 2026-11-25),
--                  confirmed durable from a second separate MySQL connection.
-- ============================================================================
SELECT '--- SCENARIO 1 BEFORE ---' AS step, CONNECTION_ID() AS conn_id;
SELECT id, name, stock_doses FROM vaccine WHERE id = 2;
SELECT id, pet_id, vaccine_id, administered_date FROM vaccination_record ORDER BY id;

START TRANSACTION;
SELECT id, stock_doses FROM vaccine WHERE id = 2 FOR UPDATE;
UPDATE vaccine SET stock_doses = stock_doses - 1 WHERE id = 2 AND stock_doses > 0;
SELECT ROW_COUNT() AS changed_rows;
INSERT INTO vaccination_record (pet_id, vaccine_id, administered_date, next_due_date)
VALUES (1, 2, '2026-11-25', '2027-11-25');
COMMIT;

SELECT '--- SCENARIO 1 AFTER COMMIT (SAME CONNECTION) ---' AS step, CONNECTION_ID() AS conn_id;
SELECT id, name, stock_doses FROM vaccine WHERE id = 2;
SELECT id, pet_id, vaccine_id, administered_date FROM vaccination_record ORDER BY id;

-- ============================================================================
-- SCENARIO 2: Controlled Post-Write Failure & Full Rollback
-- Expected BEFORE: vaccine id=1 stock_doses=10; vaccination_record count=2.
-- Inside TX:       first write updates vaccine id=1 (10 -> 9); second write hits
--                  unique constraint uk_pet_vaccine_date (1, 1, '2026-10-01') -> ERROR 1062.
-- Expected AFTER:  ROLLBACK restores vaccine id=1 stock_doses=10; count remains 2.
-- ============================================================================
SELECT '--- SCENARIO 2 BEFORE ---' AS step;
SELECT id, name, stock_doses FROM vaccine WHERE id = 1;
SELECT COUNT(*) AS record_count FROM vaccination_record;

START TRANSACTION;
SELECT id, stock_doses FROM vaccine WHERE id = 1 FOR UPDATE;
UPDATE vaccine SET stock_doses = stock_doses - 1 WHERE id = 1 AND stock_doses > 0;
SELECT id, stock_doses AS in_tx_before_failure FROM vaccine WHERE id = 1;
-- Deliberate post-write failure (expected ERROR 1062 on uk_pet_vaccine_date when run with --force):
INSERT INTO vaccination_record (pet_id, vaccine_id, administered_date, next_due_date)
VALUES (1, 1, '2026-10-01', '2027-10-01');
ROLLBACK;

SELECT '--- SCENARIO 2 AFTER ROLLBACK ---' AS step;
SELECT id, name, stock_doses FROM vaccine WHERE id = 1;
SELECT COUNT(*) AS record_count FROM vaccination_record;

-- ============================================================================
-- SCENARIO 3: Savepoint (Partial Rollback vs Full Rollback)
-- Expected BEFORE:         vaccine id=3 stock_doses=1; vaccination_record has 2 rows (id=1,2).
-- Inside TX after write 2: vaccine id=3 stock_doses=0; vaccination_record has 3 rows (id=1,2,3).
-- After ROLLBACK TO SP:    vaccine id=3 stock_doses=0 (kept); vaccination_record back to 2 rows (id=1,2).
-- After full ROLLBACK:     vaccine id=3 stock_doses=1 (restored); vaccination_record stays 2 rows (id=1,2).
-- ============================================================================
SELECT '--- SCENARIO 3 BEFORE ---' AS step;
SELECT id, name, stock_doses FROM vaccine WHERE id = 3;
SELECT id, pet_id, vaccine_id, administered_date FROM vaccination_record ORDER BY id;

START TRANSACTION;
UPDATE vaccine SET stock_doses = stock_doses - 1 WHERE id = 3 AND stock_doses > 0;
SAVEPOINT after_stock_deduction;

INSERT INTO vaccination_record (pet_id, vaccine_id, administered_date, next_due_date)
VALUES (2, 3, '2026-11-26', '2027-11-26');

SELECT '--- INSIDE TX AFTER SECOND WRITE ---' AS step;
SELECT id, stock_doses FROM vaccine WHERE id = 3;
SELECT id, pet_id, vaccine_id, administered_date FROM vaccination_record ORDER BY id;

ROLLBACK TO SAVEPOINT after_stock_deduction;

SELECT '--- AFTER ROLLBACK TO SAVEPOINT (stock=0 still pending, insert undone) ---' AS step;
SELECT id, stock_doses FROM vaccine WHERE id = 3;
SELECT id, pet_id, vaccine_id, administered_date FROM vaccination_record ORDER BY id;

ROLLBACK;

SELECT '--- AFTER FULL ROLLBACK (stock restored to 1) ---' AS step;
SELECT id, stock_doses FROM vaccine WHERE id = 3;
SELECT id, pet_id, vaccine_id, administered_date FROM vaccination_record ORDER BY id;
