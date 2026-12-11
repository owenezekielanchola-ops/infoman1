# INFOMAN1 — Week 18 Final Examination: Technical Defense

**Name:** Owen Ezekiel A. Anchola  
**Student ID:** 2511003  
**INFOMAN1 Folder:** `week18/`  
**WEBDEV2 Branch:** `finals`  
**Walkthrough Video:** https://youtu.be/D6BiIYKvztw (`12:40`, Unlisted)

---

## 1. Database Design and Normalisation (`0:23`–`1:07`, `4:46`–`6:33`)

My Veterinary Clinic database uses 6 related domain tables (`owner`, `pet`, `veterinarian`, `appointment`, `vaccine`, `vaccination_record`) plus `clinic_user`, all built on InnoDB with primary keys, foreign keys, `UNIQUE`, `NOT NULL`, and `CHECK` rules (`release/01_schema.sql`). Splitting `owner` from `pet` and `appointment` keeps `owner_id -> full_name, phone, email` in one place so updates, inserts, and deletes never corrupt other records. Deleting an owner with pets or a pet with clinic records is blocked with `409 Conflict` instead of wiping history.

---

## 2. SQL View and Reporting (`6:33`–`7:42`)

Our `v_clinic_appointment_summary` view (`release/03_views.sql`) joins `appointment`, `pet`, `owner`, and `veterinarian` live without copying rows, so any base-table update shows up right away without recreating the view. In `verification.sql`, using `LEFT JOIN` with `COUNT(p.id)` instead of `COUNT(*)` keeps owners with zero pets (like Paolo Navarro = `0`) while counting multi-pet owners accurately (Maria Santos = `2`), and scheduled appointment fees total `2200.00` (`evidence/03_report_and_explain_verification.txt`).

---

## 3. Transactions, Savepoints and Concurrency (`7:42`–`9:53`)

Our atomic workflow (`VaccinationService.administerVaccine`) deducts `vaccine.stock_doses` by 1 and inserts a `vaccination_record` inside one `@Transactional` boundary so `stock_doses` never goes below 0. We prevent concurrent double-use with a conditional `UPDATE ... WHERE stock_doses > 0` and row-count check, and when a duplicate `(pet, vaccine, date)` fails after the first write, Spring rolls back the stock deduction cleanly. In `transactions.sql`, `ROLLBACK TO SAVEPOINT` undoes only post-savepoint work while full `ROLLBACK` cancels the entire transaction (`evidence/04_sql_savepoint_proof.txt`).

---

## 4. Roles, Integration and Back-up (`9:53`–`12:15`)

App users (`READER`, `MANAGER`) are separate from MySQL accounts: the Spring Boot JAR connects only as `vetclinic_app` (table-level DML, no `CREATE`/`ALTER`/`DROP`), while `vetclinic_report` can only read `v_clinic_appointment_summary` via `DEFINER` security (`evidence/05_grants_denials_revoke_restore.txt`). Using `ddl-auto=validate` keeps schema ownership with the maintainer, and our `mysqldump --single-transaction --no-tablespaces` rehearsal proved clean restore into a brand-new `vetclinic_f5_restore` database after re-applying `04_access_control.sql` (`evidence/01_backup_restore_verification.txt`, `02_restored_db_app_uat.txt`).

---

## 5. Personal Involvement and Problem Solving (`0:00`–`0:23`, `11:16`–`12:40`)

I independently conceived, constructed and tested both the Vet Clinic database and Spring Boot application. I identified and resolved an inter-service issue where `PetService.create()` assessed existence of a microchip number prior to whitespace removal. This meant that `" MC-1001 "` would trigger an unspecific MySQL `ERROR 1062`. I rectified this by applying `.trim()` first and then confirmed my solution using `ApiSecurityMockMvcTest`.
