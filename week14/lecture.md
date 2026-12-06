# INFOMAN1 — Week 14 (F2): CRUD and Reliable Transactions

**Name:** Owen Ezekiel A. Anchola  
**Student ID:** 2511003  
**INFOMAN1 Folder:** `week14/`  
**WEBDEV2 Branch:** `week14`

---

## 1. Workflow & Business Invariant

Our workflow administers a vaccine to a pet in one transaction: it lowers `vaccine.stock_doses` by 1 and adds a row to `vaccination_record`. The rule is that `stock_doses` can never go below 0, and every dose deducted must have one matching vaccination record. Both writes must happen inside one transaction so a failed insert never leaves missing vaccine stock.

- **Transaction boundary (`VaccinationService.administerVaccine`):** Starts at method entry (`@Transactional`), updates `vaccine.stock_doses`, computes `nextDueDate` on the server, calls `vaccinationRecordRepository.saveAndFlush(record)`, and commits on return or rolls back on any unchecked exception (`ConflictException` / `DataIntegrityViolationException`).

---

## 2. ACID Analysis

In our InnoDB database, atomicity means either both the stock deduction and the vaccination record save together, or neither saves if an error happens. Consistency is guarded by `CHECK (stock_doses >= 0)`, foreign keys, and the unique `(pet_id, vaccine_id, administered_date)` rule. Isolation uses row locking during the transaction so two requests can't grab the last dose at the same time, and durability means once committed, the updated stock and record stay saved even after a restart.

---

## 3. Transaction, Rollback & Savepoint

A full `ROLLBACK` cancels everything done since `START TRANSACTION` and brings both `vaccine` and `vaccination_record` back to how they started. A `ROLLBACK TO SAVEPOINT` only undoes changes made after that savepoint, keeping earlier work inside the transaction still pending until you `COMMIT` or fully `ROLLBACK`. In my `transactions.sql` test, rolling back to the savepoint undid the second change while keeping the first stock update pending, and then a full `ROLLBACK` cleared everything.

- **Observed SQL output (`evidence/01_mysql_transactions_and_savepoint.txt`):**
  - **Commit (Scenario 1):** `vaccine` `id=2` dropped `5 -> 4` (`changed_rows = 1`) and `vaccination_record` `id=2` persisted.
  - **Post-write failure (Scenario 2):** Deducted `vaccine` `id=1` (`10 -> 9`), hit `ERROR 1062` (`uk_pet_vaccine_date`) on duplicate insert, and `ROLLBACK` restored `stock_doses` to `10`.
  - **Savepoint (Scenario 3):** Deducted `vaccine` `id=3` (`1 -> 0`), set `SAVEPOINT after_stock_deduction`, inserted `vaccination_record` `id=3`, rolled back to savepoint (record `id=3` removed while `stock_doses = 0` stayed pending), then ran full `ROLLBACK` (restored `stock_doses = 1`).

---

## 4. Concurrency & Safe CRUD Decisions

If two staff members read the last vaccine dose with a plain `SELECT` at the same time, both could think 1 dose is left and push stock negative. To stop that race, we use a `FOR UPDATE` row lock / conditional update (`WHERE stock_doses > 0`) and check `affected_rows = 1` inside one `@Transactional` service method (avoiding self-invocation and swallowed exceptions). For CRUD, all queries use Spring Data JPA parameter binding, and deleting an owner with pets or a pet with records is blocked with `409` instead of wiping history.

- **Application rollback evidence (`evidence/02_app_crud_and_workflow.txt`):** Sending a duplicate `(petId=1, vaccineId=1, administeredDate=2026-10-01)` to `POST /api/vaccinations` returned `409 Conflict` and left `vaccine.stock_doses` unchanged in MySQL.
