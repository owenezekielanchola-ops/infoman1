# INFOMAN1 — Week 18 Final Test Matrix

| # | Area | Test / Check | Actual Verified Result | Evidence File |
|---|---|---|---|---|
| 1 | Clean Schema & Seed | `release/01_schema.sql`–`04_access_control.sql` on empty DB | 7 InnoDB tables + `v_clinic_appointment_summary`, deterministic counts (`4,4,3,3,4,3`) | `evidence/01_backup_restore_verification.txt` |
| 2 | Constraints | Duplicate `MC-1001`, invalid `owner_id=999`, negative `stock_doses=-1` | `ERROR 1062`, `ERROR 1452`, `ERROR 3819` | `evidence/03_report_and_explain_verification.txt` |
| 3 | Views & Reporting | `v_clinic_appointment_summary` (`SCHEDULED` sum=`2200.00`), `LEFT JOIN` counts (`0` and `2`), `EXPLAIN` | Exact expected rows & totals; `PRIMARY` index lookups confirmed | `evidence/03_report_and_explain_verification.txt` |
| 4 | Two-Resource CRUD | `Owner` & `Pet` Create/Read/`PUT`/`PATCH`/Delete (`201`/`200`/`204`) + `400`/`404`/`409` | Persisted across reload & JAR restart | `evidence/02_restored_db_app_uat.txt` |
| 5 | Atomic Workflow | `POST /api/vaccinations` commit (`10 -> 9`) + duplicate `(1, 1, 2026-10-01)` rollback (`409`, stock stays `9`) | Zero partial persistence in MySQL | `evidence/02_restored_db_app_uat.txt` |
| 6 | SQL Savepoint | `START TRANSACTION` -> `SAVEPOINT after_stock_deduction` -> `ROLLBACK TO SAVEPOINT` -> `ROLLBACK` | Post-savepoint insert undone while pre-savepoint stock stayed pending until full rollback | `evidence/04_sql_savepoint_proof.txt` |
| 7 | Least Privilege | `vetclinic_app` (`CREATE TABLE` / `DELETE vaccination_record` denied), `vetclinic_report` (`owner` denied, `REVOKE`/`GRANT` view) | `ERROR 1142` / `ERROR 1044` verified in separate sessions | `evidence/05_grants_denials_revoke_restore.txt` |
| 8 | Backup & Restore | `mysqldump` from `vetclinic_f5_source` -> restore into `vetclinic_f5_restore` -> run packaged JAR + restart | Counts, view, constraints, grants, and JAR persistence verified | `evidence/01_backup_restore_verification.txt`, `02_restored_db_app_uat.txt` |
