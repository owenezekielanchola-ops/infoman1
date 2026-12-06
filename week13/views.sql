-- INFOMAN1 Week 13 (F1) - Clinic Appointment Summary View
-- Run AFTER schema.sql and seed.sql.

USE vetclinic_f1;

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

-- Example query using the view
SELECT
    appointment_id,
    appointment_date,
    pet_name,
    species,
    owner_name,
    vet_name,
    status,
    fee
FROM v_clinic_appointment_summary
WHERE status = 'SCHEDULED'
ORDER BY appointment_date ASC;
