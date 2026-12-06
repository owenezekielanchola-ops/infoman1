# INFOMAN1 — Week 18 Final Clean Setup & Restore Guide

**Target Versions:** MySQL `8.0.16+` (verified `9.7.2`, InnoDB) | Java `17+` | `webdev2` branch `finals`

---

## 1. Clean Database Installation

1. Connect as the Schema Maintainer (`root`) and create a clean database:
   ```sql
   CREATE DATABASE IF NOT EXISTS vetclinic_release CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
   ```
2. Run the release scripts in exact order (`week18/release/`):
   ```powershell
   mysql -h 127.0.0.1 -P 3307 -u root -p vetclinic_release < week18/release/01_schema.sql
   mysql -h 127.0.0.1 -P 3307 -u root -p vetclinic_release < week18/release/02_seed.sql
   mysql -h 127.0.0.1 -P 3307 -u root -p vetclinic_release < week18/release/03_views.sql
   ```
3. Copy `week18/release/04_access_control.sql` **outside Git**, replace `<TARGET_DB>` with `vetclinic_release` and replace `<LOCAL_APP_PASSWORD>` / `<LOCAL_REPORT_PASSWORD>` with strong generated passwords, then run:
   ```powershell
   mysql -h 127.0.0.1 -P 3307 -u root -p < local_access_control.sql
   ```

---

## 2. Build, Run & Smoke Check (`webdev2` `finals`)

```powershell
git -C C:\Users\Owen\Documents\webdev2 switch finals
$env:SPRING_PROFILES_ACTIVE="release"
$env:DB_URL="jdbc:mysql://127.0.0.1:3307/vetclinic_release"
$env:DB_USERNAME="vetclinic_app"
$env:DB_PASSWORD="<local-app-password>"
$env:APP_READER_PASSWORD="<local-reader-password>"
$env:APP_MANAGER_PASSWORD="<local-manager-password>"

.\mvnw.cmd clean verify
java -jar target\tasktracker-0.0.1-SNAPSHOT.jar
```
Verify: `GET http://127.0.0.1:8080/api/health` returns `200 OK` (`{"status":"UP","database":"UP"}`).

---

## 3. Safe Backup & New-Target Restore

1. Export only application tables/views from the source DB (no `--create-db`, freeze DDL):
   ```powershell
   mysqldump -h 127.0.0.1 -P 3307 -u root -p --single-transaction --no-tablespaces --no-create-db --set-gtid-purged=OFF vetclinic_f5_source > backup.sql
   ```
2. Strip any source-specific `/*!50013 DEFINER=... */` clause if importing on another server (`backup_sanitized.sql`), then import into a **new empty target database** (`vetclinic_f5_restore`):
   ```powershell
   mysql -h 127.0.0.1 -P 3307 -u root -p -e "CREATE DATABASE vetclinic_f5_restore CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;"
   mysql -h 127.0.0.1 -P 3307 -u root -p vetclinic_f5_restore < backup.sql
   ```
3. Re-apply `release/04_access_control.sql` on `vetclinic_f5_restore` so `vetclinic_app` and `vetclinic_report` retain least-privilege grants.
