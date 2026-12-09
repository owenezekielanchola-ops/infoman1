# INFOMAN1 — Week 16 (F4): Verified Database Integration

**Name:** Owen Ezekiel A. Anchola  
**Student ID:** 2511003  
**INFOMAN1 Folder:** `week16/`  
**WEBDEV2 Branch:** `week16`

---

## 1. Test & Coverage

Testing only valid saves doesn't prove much, so my test matrix mixes happy-path CRUD with invalid inputs, duplicate keys, missing foreign keys, privilege denials, and a post-write rollback (`test_matrix.md`, `TC-01`–`TC-14`). Three meaningful test choices directly target high-risk requirements:

1. **Foreign-Key & Delete-Policy Guardrail (`TC-07` & Owner/Pet `409` Delete Checks, R1/R2):** Verifying both direct MySQL `fk_pet_owner` rejection (`ERROR 1452` for `owner_id = 999`) and application `409 Conflict` when deleting an owner with registered pets ensures orphaned records cannot enter the database and historical records are never silently cascaded away.
2. **Post-Write Transaction Rollback (`TC-10`, R5):** Executing `VaccinationService.administerVaccine` against real MySQL (`vetclinic_f4_test`) with a duplicate `(pet_id=1, vaccine_id=1, administered_date=2026-10-01)` verifies that after `UPDATE vaccine SET stock_doses = stock_doses - 1` runs, the `uk_pet_vaccine_date` failure rolls back the stock decrement so `stock_doses` remains `10` (`evidence/02_maven_integration_and_regression.txt`).
3. **Least-Privilege Account Enforcement (`TC-11` & `TC-12`, F3):** Attempting `CREATE TABLE unauthorized_test` and `DELETE FROM vaccination_record` as `vetclinic_app`, and `SELECT`/`INSERT` on `owner` as `vetclinic_report`, proves real MySQL `ERROR 1142` enforcement holds independently of UI or Spring Security rules.

---

## 2. Reporting & Join Analysis

In our owner-pet summary query, I used `LEFT JOIN pet p ON p.owner_id = o.id` and `COUNT(p.id)` instead of `COUNT(*)` so an owner with zero pets still appears with `0` instead of `1`, while an owner with two pets shows `2`. If a child filter like `p.species = 'Dog'` is put in `WHERE` instead of `ON`, it turns the `LEFT JOIN` into an inner join and hides owners with no dogs (`evidence/01_verification_and_explain.txt`: Maria Santos = `2`, Paolo Navarro = `0`; scheduled appointments sum = `2200.00`).

---

## 3. Root Cause Analysis

Whilst testing `POST /api/pets` with `" MC-1001 "`, the `PetService.create()` method called `existsByMicrochipNumber()` on the untrimmed string for which it incorrectly returned `false`. The string was then trimmed to `"MC-1001"`. This triggered MySQL's `uk_pet_microchip` unique key constraint (`ERROR 1062`). Rather than returning a specific error message of `409 Microchip number already exists: MC-1001`, a generic error occurred. Correcting `PetService` to trim `microchipNumber` prior to calling `existsByMicrochipNumber()` (and adding an `ALLOWED_SORT_FIELDS` allow-list for Defect 2's invalid `sort` parameter `500 -> 400` fix) resolved both bugs. After applying both fixes, I ran full regression re-testing across the entire Maven suite (`13/13` tests passing across `ApiSecurityMockMvcTest`, `VaccinationMySqlIntegrationTest`, `VaccinationServiceUnitTest`, and `TasktrackerApplicationTests`) alongside the full CRUD and browser UAT flow (`9/9` scenarios) to confirm zero regressions (`defects.md`, `evidence/02_maven_integration_and_regression.txt`, `evidence/03_browser_uat_results.txt`).

---

## 4. Query Plan (`EXPLAIN`) & Index Balancing

Running `EXPLAIN FORMAT=TREE` on `v_clinic_appointment_summary WHERE status = 'SCHEDULED' ORDER BY appointment_id` shows MySQL scanning `appointment` in PK order (`-> Index scan on a using PRIMARY (cost=0.65 rows=4)`), applying `-> Filter: (a.status = 'SCHEDULED') (cost=0.65 rows=1)`, and joining the three parent tables via primary-key lookups (`-> Single-row index lookup on v using PRIMARY (id = a.vet_id)`, `-> Single-row index lookup on p using PRIMARY (id = a.pet_id)`, and `-> Single-row index lookup on o using PRIMARY (id = p.owner_id)`). For the pet species query (`WHERE species = 'Dog' ORDER BY id`), `EXPLAIN FORMAT=TREE` reports `-> Filter: (pet.species = 'Dog') (cost=0.65 rows=1)` over `-> Index scan on pet using PRIMARY (cost=0.65 rows=4)` because `species` is unindexed and scanning 4 rows in PK order is cheaper than maintaining a secondary index. Adding an index like `idx_pet_species` would speed up species filtering once the table grows, though it adds slight write overhead and extra storage on inserts and updates; any future schema or index migration remains in maintainer-owned SQL scripts rather than Hibernate auto-DDL (`evidence/01_verification_and_explain.txt`).
