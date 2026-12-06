-- INFOMAN1 Week 13 (F1) - Deterministic Fictional Seed Data
-- Run AFTER schema.sql. Inserts parent tables before child tables.

USE vetclinic_f1;

INSERT INTO owner (id, full_name, phone, email) VALUES
(1, 'Maria Santos', '09171234501', 'maria.santos@example.test'),
(2, 'Carlo Reyes', '09171234502', 'carlo.reyes@example.test'),
(3, 'Elena Mendoza', '09171234503', 'elena.mendoza@example.test'),
(4, 'Paolo Navarro', '09171234504', 'paolo.navarro@example.test');

INSERT INTO veterinarian (id, full_name, license_number, specialization) VALUES
(1, 'Dr. Nina Villanueva', 'VET-2026-101', 'Small Animal Medicine'),
(2, 'Dr. Marco Bautista', 'VET-2026-102', 'Veterinary Surgery'),
(3, 'Dr. Liza Soriano', 'VET-2026-103', 'Preventive Care');

INSERT INTO vaccine (id, name, manufacturer) VALUES
(1, 'Rabies Guard', 'BioPet Labs'),
(2, 'DHPPi 5-in-1', 'CanineShield'),
(3, 'FVRCP Core', 'FelineCare');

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
