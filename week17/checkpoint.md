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
| Packaged JAR UAT & Restart | `uat.md`, `evidence/02_restored_db_app_uat.txt` | `tasktracker-0.0.1-SNAPSHOT.jar` passed all scenarios against `vetclinic_f5_restore` + restart persistence |
| Setup & Handoff | `setup.md`, `lecture.md` | Maintainer setup, env vars, restore steps, and zero secrets |

---

## 2. Draft Week 18 Final Walkthrough Outline

| Chapter | Topic | Exact Test Data / Files to Show |
|---|---|---|
| 00:00–01:30 | Requirements, ERD & Clean Release Schema | `week17/release/01_schema.sql`, `02_seed.sql`, `03_views.sql` (`owner`, `pet`, `vaccine`, `vaccination_record`, `appointment`, `veterinarian`, `clinic_user`) |
| 01:30–03:00 | Live View & Reporting (`LEFT JOIN`, `EXPLAIN`) | `v_clinic_appointment_summary` (`Bantay`, `Luna`, `Max`, `Muning`), `week16/verification.sql` |
| 03:00–05:00 | Browser CRUD, Delete Guard & Atomic Workflow | Login as `clinic_manager`; create/edit Owner & Pet; `409` delete guard on Owner `#1`; administer `Rabies Guard` (`10 -> 9`) + duplicate `(1, 1, 2026-10-01)` `409` rollback |
| 05:00–06:30 | Security (`READER` vs `MANAGER`, CSRF, BCrypt) | Login as `staff_reader` (read-only UI & `403` direct API check), `clinic_user` `$2a$10$...` hashes |
| 06:30–08:30 | Least Privilege (`GRANT`/`REVOKE`) & Restore Proof | `vetclinic_app` (`ERROR 1142` on `CREATE TABLE`), `vetclinic_report` view-only & `REVOKE`/`GRANT`, `vetclinic_f5_restore` verification |

---

## 3. Known Limitations & Change Log

- **Known Limitations:** Local packaged release rehearsal used instead of paid cloud hosting; wide data tables scroll horizontally at `375px` width.
- **Change Log:** Added `week17/release/` portable SQL bundle, `backup_sanitized.sql`, `setup.md`, `restore_report.md`, `uat.md`, `checkpoint.md`, `lecture.md`, and `evidence/01`–`02`.
