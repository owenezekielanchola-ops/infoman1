# INFOMAN1 — Week 13 (F1) Checkpoint

**Name:** Owen Ezekiel A. Anchola  
**Student ID:** 2511003  
**INFOMAN1 Repository & Folder:** https://github.com/owenezekielanchola-ops/infoman1/tree/main/week13  
**WEBDEV2 Repository & Branch:** https://github.com/owenezekielanchola-ops/webdev2/tree/week13 (application at branch root)

---

## 1. Environment & Configuration Summary

- **MySQL Server Version:** `9.7.2` (InnoDB engine, enforced `CHECK` constraints, port `3307`)
- **Database Name:** `vetclinic_f1`
- **Schema Ownership:** Managed manually by SQL scripts in `week13/` (`schema.sql`, `seed.sql`, `views.sql`). Hibernate DDL auto-generation is disabled via `spring.jpa.hibernate.ddl-auto=validate` in `webdev2` (`src/main/resources/application.properties`).
- **Configuration Variable Names (no secrets committed):**
  - `DB_URL` (placeholder example: `jdbc:mysql://127.0.0.1:3307/vetclinic_f1`)
  - `DB_USERNAME` (placeholder example: `vetclinic_app`)
  - `DB_PASSWORD` (stored locally in environment variables / `.env`, excluded from Git)

---

## 2. Execution Order & Setup Commands

Run the scripts in this exact order on MySQL 8.0.16+:

1. **Create schema and tables (parent before child):**
   ```powershell
   mysql -h 127.0.0.1 -P 3307 -u root -p < week13/schema.sql
   ```
2. **Insert deterministic seed data (parent before child):**
   ```powershell
   mysql -h 127.0.0.1 -P 3307 -u root -p < week13/seed.sql
   ```
3. **Create the join-based summary view:**
   ```powershell
   mysql -h 127.0.0.1 -P 3307 -u root -p < week13/views.sql
   ```
4. **Run the connected Spring Boot application (`webdev2` `week13` branch):**
   ```powershell
   git checkout week13
   $env:DB_URL="jdbc:mysql://127.0.0.1:3307/vetclinic_f1"
   $env:DB_USERNAME="vetclinic_app"
   $env:DB_PASSWORD="<local-password>"
   .\mvnw.cmd spring-boot:run
   ```
5. **Verify in browser:** Open `http://localhost:8080/` to load the vanilla JavaScript read interface (`src/main/resources/static/index.html` and `app.js`), which fetches `/api/pets` from Spring Boot and MySQL.

---

## 3. Requirement → Feature / File → Test / Evidence Table

| Requirement | Feature / File(s) | Test / Evidence |
|---|---|---|
| R1: Register pet owners with unique phone and email | `week13/schema.sql` (`owner` table, `uk_owner_phone`, `uk_owner_email`, `chk_owner_phone_len`), `week13/seed.sql` | `evidence/01_schema_inspection.txt` (`SHOW CREATE TABLE owner`) |
| R2: Register pets linked to an existing owner with unique microchip | `week13/schema.sql` (`pet` table, `uk_pet_microchip`, `fk_pet_owner`), `week13/seed.sql` | `evidence/01_schema_inspection.txt`, `evidence/02_constraint_rejection_tests.txt` (duplicate `MC-1001` rejected with `ERROR 1062`; invalid `owner_id = 999` rejected with `ERROR 1452`) |
| R3: View paginated and species-filtered pets from MySQL via browser UI | `webdev2` `week13`: `PetController.java`, `PetService.java`, `PetRepository.java`, `static/index.html`, `static/app.js` | `evidence/04_app_read_and_sql.txt` (`GET /` returns `200`, `GET /api/pets` and `?species=Dog` match `SELECT` on `pet`) |
| R4: Schedule appointments with valid pet, vet, fee, and status | `week13/schema.sql` (`appointment` table, `fk_appointment_pet`, `fk_appointment_vet`, `chk_appointment_fee`, `chk_appointment_status`), `week13/seed.sql` | `evidence/01_schema_inspection.txt`, `evidence/02_constraint_rejection_tests.txt` (`fee = -50.00` rejected with `ERROR 3819`) |
| R5: Record vaccinations without duplicate pet+vaccine+date | `week13/schema.sql` (`vaccination_record` table, `uk_pet_vaccine_date`, `chk_vaccination_dates`), `week13/seed.sql` | `evidence/01_schema_inspection.txt` (`SHOW CREATE TABLE vaccination_record`) |
| R6: Query live appointment summary across joined tables | `week13/views.sql` (`v_clinic_appointment_summary`) | `evidence/03_view_before_after.txt` (updating `appointment` id `1` immediately changes view output without recreating the view) |
| Safe DB connection without leaked secrets | `webdev2` `week13`: `application.properties`, `.env.example`, `.gitignore` | `evidence/05_connection_diagnosis.txt` (omitted password gives `ERROR 1045`; setting `DB_PASSWORD` for `vetclinic_app` succeeds) |

---

## 4. Actual vs Expected Results

| Check | Expected Result | Actual Result |
|---|---|---|
| Schema rebuild (`schema.sql`, `seed.sql`, `views.sql`) | All 6 InnoDB tables, 1 view, and seed rows created without errors | Passed on MySQL `9.7.2` (`evidence/01_schema_inspection.txt`) |
| Duplicate `microchip_number` (`MC-1001`) | Rejected by `uk_pet_microchip` | Rejected: `ERROR 1062 (23000): Duplicate entry 'MC-1001' for key 'pet.uk_pet_microchip'` |
| Invalid `owner_id` (`999`) | Rejected by `fk_pet_owner` | Rejected: `ERROR 1452 (23000): Cannot add or update a child row: a foreign key constraint fails` |
| Negative `fee` (`-50.00`) | Rejected by `chk_appointment_fee` | Rejected: `ERROR 3819 (HY000): Check constraint 'chk_appointment_fee' is violated.` |
| Live view update (`v_clinic_appointment_summary`) | Row `1` reflects `COMPLETED` and `700.00` immediately | Reflected immediately in `SELECT` after base-table `UPDATE` (`evidence/03_view_before_after.txt`) |
| Spring Boot + JS read (`GET /` and `GET /api/pets`) | `ddl-auto=validate` passes; UI and JSON match MySQL `pet` rows | Returned HTTP `200` and all 4 seeded pets (`Bantay`, `Luna`, `Max`, `Muning`); `?species=Dog` returned 2 rows (`evidence/04_app_read_and_sql.txt`) |

---

## 5. Known Issues / Next Milestone Scope

- REST endpoints and browser CRUD forms for `owner` and `appointment` (and atomic multi-record booking workflow) are not yet implemented; `week11` only exposed `/api/pets`. These will be built in **Week 14 (F2)**.
- The dedicated MySQL account `vetclinic_app` currently holds `SELECT, INSERT, UPDATE, DELETE` on `vetclinic_f1.*`; formal `GRANT`/`REVOKE` verification and application login/roles are scheduled for **Week 15 (F3)**.

---

## 6. Change Log

- Created `infoman1/week13/` with `schema.sql`, `seed.sql`, `views.sql`, `lecture.md`, `checkpoint.md`, and `evidence/`.
- Branched `webdev2` `week13` from `week11`, removed leftover non-veterinary lab runners/entities (`Task*`, `User*`, `Department*`, `Employee*`, `Student*`, `Course*`, `Enrollment*`, `Week9LabRunner`), replaced hardcoded credentials in `application.properties` with environment variable placeholders (`DB_URL`, `DB_USERNAME`, `DB_PASSWORD`), switched `ddl-auto` to `validate`, added `.env.example` and `.gitignore` rules, and added a vanilla JS read page (`static/index.html`, `static/app.js`).
