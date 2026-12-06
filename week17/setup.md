# INFOMAN1 — Week 17 (F5) Clean Database Setup & Backup/Restore Guide

**Maintainer Prerequisites:**
- MySQL Community Server `8.0.16+` (verified on `9.7.2`, InnoDB)
- Java `17+` (verified on OpenJDK `25` / target `17`)
- Clean checkout of `infoman1` (`week17/`) and `webdev2` (branch `week17`)

---

## 1. Clean Database Installation (Fresh Target)

1. Connect to MySQL as the Schema Maintainer (`root`) and create an empty database (e.g., `vetclinic_release`):
   ```sql
   CREATE DATABASE IF NOT EXISTS vetclinic_release CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
   ```
2. Install schema, seed data, and views in exact order (`week17/release/`):
   ```powershell
   mysql -h 127.0.0.1 -P 3307 -u root -p vetclinic_release < week17/release/01_schema.sql
   mysql -h 127.0.0.1 -P 3307 -u root -p vetclinic_release < week17/release/02_seed.sql
   mysql -h 127.0.0.1 -P 3307 -u root -p vetclinic_release < week17/release/03_views.sql
   ```
3. Copy `week17/release/04_access_control.sql` to a local file **outside Git**, replace `<TARGET_DB>` with `vetclinic_release` and replace `<LOCAL_APP_PASSWORD>` / `<LOCAL_REPORT_PASSWORD>` with strong generated passwords, then run:
   ```powershell
   mysql -h 127.0.0.1 -P 3307 -u root -p < local_access_control.sql
   ```

---

## 2. Application Configuration & Smoke Test

Set local environment variables (never commit real passwords) and run the packaged JAR from `webdev2` (`week17`):

```powershell
$env:SPRING_PROFILES_ACTIVE="release"
$env:DB_URL="jdbc:mysql://127.0.0.1:3307/vetclinic_release"
$env:DB_USERNAME="vetclinic_app"
$env:DB_PASSWORD="<local-app-password>"
$env:APP_READER_PASSWORD="<local-reader-password>"
$env:APP_MANAGER_PASSWORD="<local-manager-password>"

.\mvnw.cmd clean verify
java -jar target\tasktracker-0.0.1-SNAPSHOT.jar
```

Smoke check:
```powershell
curl http://127.0.0.1:8080/api/health
# Expected: {"status":"UP","database":"UP"}
```
Open `http://127.0.0.1:8080/` in a browser and sign in as `staff_reader` or `clinic_manager`.

---

## 3. Backup & Safe New-Target Restore Procedure

1. Freeze schema changes during export and dump only project tables/views (no `--create-db`, no `mysql` system DB):
   ```powershell
   mysqldump -h 127.0.0.1 -P 3307 -u root -p --single-transaction --no-tablespaces --no-create-db --set-gtid-purged=OFF vetclinic_f5_source > backup.sql
   ```
2. Inspect `backup.sql` (if restoring onto a server without the original `DEFINER` user, strip `/*!50013 DEFINER=... */` or import as the authorized maintainer; see `backup_sanitized.sql`).
3. Create a **new empty target database** (`vetclinic_f5_restore`) and import:
   ```powershell
   mysql -h 127.0.0.1 -P 3307 -u root -p -e "CREATE DATABASE vetclinic_f5_restore CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;"
   mysql -h 127.0.0.1 -P 3307 -u root -p vetclinic_f5_restore < backup.sql
   ```
4. Re-apply `release/04_access_control.sql` (with `<TARGET_DB>` = `vetclinic_f5_restore`) because ordinary database dumps do not recreate `mysql.user` grants.

---

## 4. Troubleshooting

- `Access denied` on startup: verify `DB_USERNAME`, `DB_PASSWORD`, and host (`127.0.0.1` vs `localhost`) in `SHOW GRANTS`.
- `Schema-validation: missing table` on startup: verify `01_schema.sql` ran on the same database named in `DB_URL`.
- View import `DEFINER` error: strip `/*!50013 DEFINER=... */` from the dump or run `03_views.sql` as the target maintainer.
