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

## 4. Migration Strategy

- **Maintainer-Owned Forward SQL Migrations:** All schema changes (tables, constraints, indexes, views) are written as explicit, version-controlled SQL scripts (`week17/release/01_schema.sql`–`03_views.sql` for fresh installs, or forward `ALTER TABLE` / `CREATE TABLE IF NOT EXISTS` migration files like `week14/migration_f2.sql` and `week15/migration_f3.sql` for existing databases) and executed manually by the Schema Maintainer (`root`).
- **No Runtime Auto-DDL:** Spring Boot is locked to `spring.jpa.hibernate.ddl-auto=validate` in `release` mode and connects as least-privilege `vetclinic_app` (which has zero `CREATE`/`ALTER`/`DROP` grants), so application startups verify entity-to-schema compatibility and fail fast on drift instead of mutating tables silently.
- **Safe Rollout Workflow:** Before applying any future migration to production, take a logical `mysqldump` backup, rehearse the migration on a disposable restored database (e.g., `vetclinic_f5_restore`), run `.\mvnw.cmd clean verify`, and re-apply `04_access_control.sql` if new tables or views were added.

---

## 5. End-User Guide

### Supported Workflows by Role
- **Sign In & Sign Out:** Open `http://127.0.0.1:8080/` and sign in with your assigned clinic account (`staff_reader` for `READER` or `clinic_manager` for `MANAGER`). Click **Sign Out** when finished to invalidate the HTTP session (`POST /api/auth/logout`).
- **`READER` Role (`staff_reader`):** Read-only access to browse the Owners directory, Pets directory, Vaccine stock table, and Vaccination history; filter pets by species (`Dog`, `Cat`, or `Show All`); and look up individual Pet details by ID (`GET /api/pets/{id}`). All create/edit/delete forms are hidden in the UI and blocked server-side (`403 Forbidden`).
- **`MANAGER` Role (`clinic_manager`):** Full `READER` capabilities plus:
  - **Owners & Pets CRUD:** Create new owners and pets, update existing details (`PUT`/`PATCH`), and delete records that have no dependent child history (`204 No Content`).
  - **Administer Vaccine (Atomic Workflow):** Select an existing Pet, Vaccine, and administered date (`POST /api/vaccinations`). The server decrements `vaccine.stock_doses` by `1`, computes `next_due_date` (`+1 year`), and records the vaccination atomically.

### Validation & Error Behavior
- **Missing or Invalid Input (`400 Bad Request`):** Blank required fields, invalid emails, short phone numbers (`< 7` chars), or unsupported sort fields display clear validation messages while preserving form inputs so you can correct them without retyping everything.
- **Missing Record (`404 Not Found`):** Looking up or editing a non-existent owner or pet ID returns a clear `"not found"` message.
- **Conflict & Delete Guardrails (`409 Conflict`):** Duplicate owner phone/email, duplicate pet microchip numbers (even with leading/trailing spaces), duplicate `(pet, vaccine, administered_date)` vaccinations, zero remaining vaccine stock, or attempting to delete an owner who still has pets (or a pet with appointments/vaccination records) are blocked with an explanatory conflict message without corrupting data.
- **Session & Authorization (`401` / `403`):** Unauthenticated requests redirect/return `401 Authentication required`; unauthorized writes or missing CSRF tokens return `403 Forbidden`.

### User-Facing Limitations
- **No Self-Service Account Management:** Clinic user accounts (`clinic_user`) and password resets are provisioned by the maintainer via environment configuration or SQL—there is no public registration screen.
- **Read-Only Reference Tables in UI:** Appointments and Veterinarian schedules are seeded and queried through the `v_clinic_appointment_summary` report view (`vetclinic_report` / maintainer SQL) rather than edited in the browser UI.
- **Mobile Table Scrolling & Local Scope:** Forms stack cleanly on narrow (`375px`) screens, while wide multi-column data tables scroll horizontally. This release is configured for local/single-node clinic execution rather than multi-tenant cloud hosting.

---

## 6. Troubleshooting

- `Access denied` on startup: verify `DB_USERNAME`, `DB_PASSWORD`, and host (`127.0.0.1` vs `localhost`) in `SHOW GRANTS`.
- `Schema-validation: missing table` on startup: verify `01_schema.sql` ran on the same database named in `DB_URL`.
- View import `DEFINER` error: strip `/*!50013 DEFINER=... */` from the dump or run `03_views.sql` as the target maintainer.
