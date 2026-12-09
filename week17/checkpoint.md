# INFOMAN1 — Week 17 (F5) Checkpoint

**Name:** Owen Ezekiel A. Anchola  
**Student ID:** 2511003  
**INFOMAN1 Folder:** https://github.com/owenezekielanchola-ops/infoman1/tree/main/week17  
**Matching WEBDEV2 Release Branch:** https://github.com/owenezekielanchola-ops/webdev2/tree/week17 (root application)

---

## 1. Release Bundle & Evidence Map

| Deliverable | File / Path | Verified Outcome |
|---|---|---|
| Clean Release SQL Bundle | `week17/release/` (`01_schema.sql`–`04_access_control.sql`, `EXECUTION_ORDER.md`) | Installed cleanly into `vetclinic_f5_source` |
| Backup & Restore Rehearsal | `week17/backup_sanitized.sql`, `restore_report.md`, `evidence/01_backup_restore_verification.txt` | Exported `vetclinic_f5_source`, restored to `vetclinic_f5_restore` (`4,4,3,3,4,3` rows), verified constraints & `vetclinic_app` restrictions |
| Packaged JAR UAT & Restart | `uat.md`, `evidence/02_restored_db_app_uat.txt` | `tasktracker-0.0.1-SNAPSHOT.jar` passed all scenarios (incl. report view & restart persistence) against `vetclinic_f5_restore` |
| Setup & Handoff | `setup.md`, `lecture.md` | Maintainer setup, migration strategy, End-User Guide, backup/restore steps, and zero secrets |

---

## 2. Requirement Matrix (R1–R6)

| Req ID | Scoped Requirement | Release SQL Artifact (`week17/release/`) | Connected Application Feature (`webdev2` `week17`) | Verification & UAT Evidence |
|---|---|---|---|---|
| **R1** | Register & manage Owners (`full_name`, unique `phone >= 7`, unique `email`, safe delete policy) | `01_schema.sql` (`owner`, `uk_owner_phone`, `uk_owner_email`, `chk_owner_phone_len`), `02_seed.sql`, `04_access_control.sql` | `OwnerController`, `OwnerService`, `OwnerRepository` (`/api/owners` CRUD + `409` delete guard) | `uat.md` (`UAT-1`, `UAT-2`, `UAT-3`, `UAT-5`), `evidence/02_restored_db_app_uat.txt` |
| **R2** | Register & manage Pets with unique `microchip_number` and valid `owner_id` FK | `01_schema.sql` (`pet`, `uk_pet_microchip`, `fk_pet_owner`), `02_seed.sql`, `04_access_control.sql` | `PetController`, `PetService`, `PetRepository` (`/api/pets` CRUD + trimmed duplicate check + `409` delete guard) | `uat.md` (`UAT-1`, `UAT-5`), `evidence/01_backup_restore_verification.txt` (`ERROR 1062`, `ERROR 1452`), `evidence/02_restored_db_app_uat.txt` |
| **R3** | Read and filter Pets in browser (`GET /api/pets`, species filter, detail lookup, role-protected) | `01_schema.sql` (`pet`, `clinic_user`), `02_seed.sql`, `04_access_control.sql` | `PetController`, `SecurityConfig`, `static/index.html`, `static/app.js` (`READER`/`MANAGER` auth + species filter + pagination) | `uat.md` (`UAT-3`, `UAT-5`), `evidence/02_restored_db_app_uat.txt` |
| **R4** | Schedule Appointments with valid `pet_id`/`vet_id` FKs, non-negative `fee`, and valid `status` | `01_schema.sql` (`veterinarian`, `appointment`, `chk_appointment_fee`, `chk_appointment_status`), `02_seed.sql` | `Appointment` & `Veterinarian` JPA entities (`ddl-auto=validate` verified against restored schema) | `evidence/01_backup_restore_verification.txt` (`4` appointments, `3` vets restored cleanly), `week16/verification.sql` |
| **R5** | Record Vaccinations atomically (decrement `vaccine.stock_doses`, compute `next_due_date`, reject duplicate `(pet_id, vaccine_id, administered_date)` with rollback) | `01_schema.sql` (`vaccine`, `chk_vaccine_stock`, `vaccination_record`, `uk_pet_vaccine_date`, `chk_vaccination_dates`), `02_seed.sql`, `04_access_control.sql` | `VaccinationController`, `VaccinationService.administerVaccine` (`@Transactional`), `VaccineRepository.decrementStockIfAvailable` | `uat.md` (`UAT-4`, `UAT-5`), `evidence/02_restored_db_app_uat.txt` (`10 -> 9` commit; duplicate `409` rollback keeps `9`) |
| **R6** | Query live joined Clinic Appointment Summary View with least-privilege reporting access | `03_views.sql` (`v_clinic_appointment_summary`), `04_access_control.sql` (`vetclinic_report` view-only `SELECT`) | `v_clinic_appointment_summary` read-only reporting workflow on restored target `vetclinic_f5_restore` | `uat.md` (`UAT-6`), `evidence/01_backup_restore_verification.txt`, `evidence/02_restored_db_app_uat.txt` |

---

## 3. Draft Week 18 Final Walkthrough Outline

| Chapter | Topic | Exact Test Data / Files to Show |
|---|---|---|
| 00:00–01:30 | Requirements, ERD & Clean Release Schema | `week17/release/01_schema.sql`, `02_seed.sql`, `03_views.sql` (`owner`, `pet`, `vaccine`, `vaccination_record`, `appointment`, `veterinarian`, `clinic_user`) |
| 01:30–03:00 | Live View & Reporting (`LEFT JOIN`, `EXPLAIN`) | `v_clinic_appointment_summary` (`Bantay`, `Luna`, `Max`, `Muning`), `week16/verification.sql` |
| 03:00–05:00 | Browser CRUD, Delete Guard & Atomic Workflow | Login as `clinic_manager`; create/edit Owner & Pet; `409` delete guard on Owner `#1`; administer `Rabies Guard` (`10 -> 9`) + duplicate `(1, 1, 2026-10-01)` `409` rollback |
| 05:00–06:30 | Security (`READER` vs `MANAGER`, CSRF, BCrypt) | Login as `staff_reader` (read-only UI & `403` direct API check), `clinic_user` `$2a$10$...` hashes |
| 06:30–08:30 | Least Privilege (`GRANT`/`REVOKE`) & Restore Proof | `vetclinic_app` (`ERROR 1142` on `CREATE TABLE`), `vetclinic_report` view-only & `REVOKE`/`GRANT`, `vetclinic_f5_restore` verification |

---

## 4. Known Limitations & Change Log

- **Known Limitations:** Local packaged release rehearsal used instead of paid cloud hosting; wide data tables scroll horizontally at `375px` width.
- **Change Log:** Added `week17/release/` portable SQL bundle, `backup_sanitized.sql`, `setup.md`, `restore_report.md`, `uat.md`, `checkpoint.md`, `lecture.md`, and `evidence/01`–`02`.
