# INFOMAN1 — Week 15 (F3) Checkpoint

**Name:** Owen Ezekiel A. Anchola  
**Student ID:** 2511003  
**INFOMAN1 Folder:** https://github.com/owenezekielanchola-ops/infoman1/tree/main/week15  
**Connected WEBDEV2 Branch:** https://github.com/owenezekielanchola-ops/webdev2/tree/week15 (application at branch root)

---

## 1. Prerequisites, Schema Ownership & Runtime Config

- **Prior SQL Dependencies (run in order as Schema Maintainer `root`):**
  1. `week13/schema.sql`, `week13/seed.sql`, `week13/views.sql`
  2. `week14/migration_f2.sql`
  3. `week15/migration_f3.sql` (adds `clinic_user` table with `uk_clinic_user_username` and `chk_clinic_user_role`)
  4. Local copy of `week15/access_control.sql` with `<LOCAL_APP_PASSWORD>` and `<LOCAL_REPORT_PASSWORD>` replaced outside Git.
- **Schema / Migration Ownership:** Owned by local Schema Maintainer (`root`). Spring Boot runs with `spring.jpa.hibernate.ddl-auto=validate`, so the runtime user `vetclinic_app` never needs `CREATE`, `ALTER`, or `DROP`.
- **Runtime Configuration Variable Names (placeholders in `webdev2/.env.example`, no secrets in Git):**
  - `DB_URL` (`jdbc:mysql://127.0.0.1:3307/vetclinic_f1`)
  - `DB_USERNAME` (`vetclinic_app`)
  - `DB_PASSWORD` (local runtime password)
  - `APP_READER_PASSWORD`, `APP_MANAGER_PASSWORD` (used locally by `ClinicUserProvisioner` to hash test accounts with BCrypt)

---

## 2. Allowed & Denied Operations Evidence Table

| Identity | Operation Tested | Expected | Actual Result | Evidence |
|---|---|---|---|---|
| `vetclinic_app@127.0.0.1` | `SELECT USER(), CURRENT_USER(), DATABASE(); SHOW GRANTS;` | Table-level grants only, no `CREATE`/`ALTER`/`DROP` | Verified table-level grants on 8 objects | `evidence/01_grants_denials_revoke_restore.txt` |
| `vetclinic_app@127.0.0.1` | Spring Boot `MANAGER` `POST` + `DELETE` on `/api/owners` | Succeeds without `root` | `201` (count `5`) and `204` (count `4`) | `evidence/02_runtime_app_crud_as_restricted_user.txt` |
| `vetclinic_app@127.0.0.1` | `CREATE TABLE unauthorized_test (id INT);` | Denied | `ERROR 1142 (42000): CREATE command denied` | `evidence/01_grants_denials_revoke_restore.txt` |
| `vetclinic_app@127.0.0.1` | `DELETE FROM vaccination_record WHERE id = 1;` | Denied | `ERROR 1142 (42000): DELETE command denied` | `evidence/01_grants_denials_revoke_restore.txt` |
| `vetclinic_report@127.0.0.1` | `SELECT ... FROM v_clinic_appointment_summary` | Succeeds (4 rows) | Returned 4 joined appointment rows | `evidence/01_grants_denials_revoke_restore.txt` |
| `vetclinic_report@127.0.0.1` | `SELECT ... FROM owner` / `INSERT INTO owner ...` | Denied | `ERROR 1142 (42000): SELECT/INSERT command denied` | `evidence/01_grants_denials_revoke_restore.txt` |
| `vetclinic_report@127.0.0.1` | `REVOKE SELECT` on view -> reconnect -> `SELECT` -> restore `GRANT SELECT` | Denied after revoke; succeeds after restore | `ERROR 1044` after revoke; 4 rows restored after re-grant | `evidence/01_grants_denials_revoke_restore.txt` |

---

## 3. Known Defects & Change Log

- **Known Defects / Next Week:** Automated JUnit/MockMvc security integration suite and browser acceptance test matrix are scheduled for **Week 16 (F4)**.
- **Change Log:** Added `week15/migration_f3.sql`, sanitized `week15/access_control.sql`, `week15/lecture.md`, `week15/checkpoint.md`, and `week15/evidence/` proving runtime least-privilege CRUD, DDL/delete denials, report view isolation, and `REVOKE`/`GRANT` recovery.
