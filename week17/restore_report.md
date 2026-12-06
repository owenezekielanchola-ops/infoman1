# INFOMAN1 — Week 17 (F5) Backup & Restore Rehearsal Report

- **Source Database:** `vetclinic_f5_source` (cleanly built from `release/01_schema.sql`–`04_access_control.sql` with synthetic data)
- **Restore Target Database:** `vetclinic_f5_restore` (newly created empty target; source left untouched)
- **MySQL Server / `mysqldump` Client Versions:** MySQL `9.7.2` (`mysqldump Ver 9.7.2`)
- **Sanitized Reference Dump:** `week17/backup_sanitized.sql` (generated with `DEFINER` clauses stripped and fictional seed data only)
- **Evidence Logs:** `evidence/01_backup_restore_verification.txt` and `evidence/02_restored_db_app_uat.txt`

---

## 1. Executed Commands (Secrets Omitted)

```powershell
# Backup source database without CREATE DATABASE / USE statements
mysqldump -h 127.0.0.1 -P 3307 -u root -p --single-transaction --no-tablespaces --no-create-db --set-gtid-purged=OFF vetclinic_f5_source > f5_backup.sql

# Import into new empty target database
mysql -h 127.0.0.1 -P 3307 -u root -p -e "CREATE DATABASE vetclinic_f5_restore CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;"
mysql -h 127.0.0.1 -P 3307 -u root -p vetclinic_f5_restore < f5_backup.sql

# Re-apply sanitized least-privilege grants for vetclinic_f5_restore
mysql -h 127.0.0.1 -P 3307 -u root -p < local_access_control_restore.sql
```

---

## 2. Post-Restore Verification (`vetclinic_f5_restore`)

| Check | Expected | Actual Result (`evidence/01_backup_restore_verification.txt`) |
|---|---|---|
| Table & View Presence | 7 tables + `v_clinic_appointment_summary` | All 8 objects present in `vetclinic_f5_restore` |
| Restored Row Counts | `owner=4`, `pet=4`, `veterinarian=3`, `vaccine=3`, `appointment=4`, `vaccination_record=3` | Exact match (`4, 4, 3, 3, 4, 3`) |
| View Output | 4 joined rows (`Bantay`, `Luna`, `Max`, `Muning`) | Returned all 4 rows cleanly |
| Constraints | Reject duplicate `MC-1001` & invalid `owner_id=999` | `ERROR 1062` & `ERROR 1452` verified |
| Runtime Privileges | `vetclinic_app` restricted (`CREATE TABLE` denied) | `SHOW GRANTS` scoped to table DML; `CREATE TABLE` denied (`ERROR 1142`) |
| Packaged App Connection | `tasktracker-0.0.1-SNAPSHOT.jar` runs CRUD + vaccine workflow on `vetclinic_f5_restore` | Passed all 6 scenarios + restart persistence (`evidence/02_restored_db_app_uat.txt`) |
