# INFOMAN1 — Week 14 (F2) Checkpoint

**Name:** Owen Ezekiel A. Anchola  
**Student ID:** 2511003  
**INFOMAN1 Folder:** https://github.com/owenezekielanchola-ops/infoman1/tree/main/week14  
**Connected WEBDEV2 Branch:** https://github.com/owenezekielanchola-ops/webdev2/tree/week14 (application at branch root)

---

## 1. Prerequisites & Execution Order

1. **Week 13 (F1) foundation** (`week13/schema.sql`, `week13/seed.sql`, `week13/views.sql`) must already exist on MySQL `9.7.2` (`vetclinic_f1`).
2. **Apply Week 14 schema migration** (`stock_doses` + `chk_vaccine_stock`):
   ```powershell
   mysql -h 127.0.0.1 -P 3307 -u root -p < week14/migration_f2.sql
   ```
3. **Run SQL transaction, rollback, and savepoint proof** (runs in disposable `vetclinic_f2_test`; `--force` lets Scenario 2 emit `ERROR 1062` and continue into `ROLLBACK` and Scenario 3):
   ```powershell
   mysql --force -h 127.0.0.1 -P 3307 -u root -p -t < week14/transactions.sql
   ```
4. **Run the connected Spring Boot application (`webdev2` `week14` branch):**
   ```powershell
   cd <path-to-webdev2>
   git switch week14
   $env:DB_URL="jdbc:mysql://127.0.0.1:3307/vetclinic_f1"
   $env:DB_USERNAME="vetclinic_app"
   $env:DB_PASSWORD="<local-password>"
   .\mvnw.cmd test
   .\mvnw.cmd spring-boot:run
   ```

---

## 2. CRUD, Delete Policy & Affected-Row Handling

- **Two Principal Resources:**
  - `Owner` (`/api/owners` — `OwnerController`, `OwnerService`, `OwnerRepository`): Create, List/Detail, `PUT`/`PATCH`, Delete.
  - `Pet` (`/api/pets` — `PetController`, `PetService`, `PetRepository`): Create, List/Detail with species filter & pagination, `PUT`/`PATCH`, Delete.
- **Delete Policy:** Both `OwnerService.delete()` and `PetService.delete()` check child references first (`petRepository.existsByOwnerId(id)`, `appointmentRepository.existsByPetId(id)`, `vaccinationRecordRepository.existsByPetId(id)`) and return `409 Conflict` instead of deleting historical records or disabling FK checks.
- **Affected-Row Check & Application `@Transactional` Code Path:**
  - Controller entrypoint: `webdev2` (`week14`) `src/main/java/com/example/tasktracker/controller/VaccinationController.java` (`POST /api/vaccinations`).
  - Transaction boundary: `src/main/java/com/example/tasktracker/service/VaccinationService.java` -> `@Transactional public VaccinationRecordDTO administerVaccine(AdministerVaccineRequest request)`.
  - Conditional stock decrement: `src/main/java/com/example/tasktracker/repository/VaccineRepository.java` -> `decrementStockIfAvailable(Long id)` executes `UPDATE Vaccine v SET v.stockDoses = v.stockDoses - 1 WHERE v.id = :id AND v.stockDoses > 0` and checks `updatedRows == 1` inside `VaccinationService.administerVaccine()` before calling `vaccinationRecordRepository.saveAndFlush(record)` so any `DataIntegrityViolationException` (e.g., duplicate `uk_pet_vaccine_date`) rolls back both writes atomically.

---

## 3. Requirement → Feature / File → Test / Evidence Table

| Requirement | Feature / File(s) | Evidence |
|---|---|---|
| Schema migration for vaccine doses | `week14/migration_f2.sql` (`stock_doses`, `chk_vaccine_stock`) | `evidence/02_app_crud_and_workflow.txt` |
| SQL commit, rollback & savepoint proof | `week14/transactions.sql` (Scenarios 1–3 in `vetclinic_f2_test`) | `evidence/01_mysql_transactions_and_savepoint.txt` (`ROW_COUNT() = 1`, `ERROR 1062` rollback, `SAVEPOINT after_stock_deduction`) |
| Persisted CRUD on `Owner` and `Pet` | `webdev2` `week14`: `OwnerController`, `OwnerService`, `PetController`, `PetService`, `static/app.js` | `evidence/02_app_crud_and_workflow.txt` (Cases 1–4, 8 verified in MySQL) |
| Invalid input, missing ID & `409` delete policy | Bean validation, `GlobalExceptionHandler`, `ConflictException` | `evidence/02_app_crud_and_workflow.txt` (Cases 5–7: `400`, `404`, `409`) |
| Atomic app workflow (`POST /api/vaccinations`) | `VaccinationController`, `VaccinationService.administerVaccine` (`@Transactional`) | `evidence/02_app_crud_and_workflow.txt` (Case 9 on seeded `petId=4` Muning: commit `10 -> 9` + record `id=6`; duplicate failure `409` rolled back so `stock_doses` stayed `9`) |

---

## 4. Actual vs Expected Results & Known Defects

- **Actual vs Expected:** All SQL scenarios (`transactions.sql`), Maven tests (`1/1`), Owner/Pet CRUD calls, `400`/`404`/`409`/`204` responses, and atomic commit/rollback checks matched expected MySQL states.
- **Known Defects / Next Milestone:** Authentication and restricted MySQL privileges (`GRANT`/`REVOKE` + login/roles) are scheduled for **Week 15 (F3)**.

## 5. Change Log

- Added `week14/migration_f2.sql`, `week14/transactions.sql`, `week14/lecture.md`, `week14/checkpoint.md`, and `week14/evidence/`.
- Extended `webdev2` `week14` with `Owner` CRUD, `Pet` FK delete guard (`409`), `Vaccine.stockDoses` migration support, atomic `POST /api/vaccinations`, and vanilla JS CRUD + workflow forms.
