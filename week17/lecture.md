# INFOMAN1 — Week 17 (F5): Reproducible Database Release and Handoff

**Name:** Owen Ezekiel A. Anchola  
**Student ID:** 2511003  
**INFOMAN1 Folder:** `week17/`  
**WEBDEV2 Branch:** `week17`

---

## 1. Release & Architecture

In our release setup, the vanilla JS frontend sends HTTP requests to the Spring Boot JAR, which runs parameterized JPA queries against MySQL through the restricted `vetclinic_app` account. Schema scripts (`release/01_schema.sql` through `04_access_control.sql`) are installed by the maintainer before startup, while Spring Boot stays on `ddl-auto=validate` so runtime and schema ownership never mix.

---

## 2. Backup & Recovery

A backup only counts after you prove it restores cleanly, so I exported our synthetic `vetclinic_f5_source` database with `mysqldump --single-transaction --no-tablespaces` and imported it into a brand-new empty `vetclinic_f5_restore` database without touching the original. Using `--single-transaction` keeps InnoDB rows consistent during the snapshot if schema DDL is frozen, and after restoring I checked row counts, view output, constraints, and an app write because a dump alone doesn't prove integrity (`restore_report.md`, `evidence/01_backup_restore_verification.txt`).

---

## 3. Portability & Security

Because a normal database dump does not recreate MySQL users or `GRANT` rules, I re-applied our sanitized `access_control.sql` template on the restore target so `vetclinic_app` stays restricted instead of switching to root. We also excluded `--create-db`/`USE` statements targeting the source DB and handled the view's `DEFINER` cleanly under the authorized maintainer so the dump imports into any new database name without leaking secrets (`backup_sanitized.sql`).

---

## 4. UAT & Final Defence

During the restore rehearsal, we caught that `mysqldump` did not preserve user grants and wrote a source `DEFINER` on the view, so stripping `DEFINER` in `backup_sanitized.sql` and re-running `04_access_control.sql` on `vetclinic_f5_restore` let the packaged JAR pass all UAT and restart persistence checks (`evidence/02_restored_db_app_uat.txt`). For Week 18's final walkthrough, I will cover the clean schema, `v_clinic_appointment_summary` report, `MANAGER` CRUD and atomic rollback, `READER` vs CSRF security, and the `vetclinic_f5_restore` least-privilege check (`checkpoint.md`).
