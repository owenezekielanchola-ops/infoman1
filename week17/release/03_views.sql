-- INFOMAN1 Week 17 (F5) Release - 03_views.sql
-- Run AFTER 01_schema.sql and 02_seed.sql as the authorized Maintainer.
-- Omits a hardcoded DEFINER clause for portability across target servers.

CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_clinic_appointment_summary AS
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
