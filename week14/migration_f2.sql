-- INFOMAN1 Week 14 (F2) - Schema Migration for Vaccine Stock Workflow
-- Prerequisites: Run week13/schema.sql, week13/seed.sql, and week13/views.sql first.

USE vetclinic_f1;

ALTER TABLE vaccine
    ADD COLUMN stock_doses INT NOT NULL DEFAULT 10,
    ADD CONSTRAINT chk_vaccine_stock CHECK (stock_doses >= 0);

UPDATE vaccine
SET stock_doses = 10
WHERE id IN (1, 2, 3);
