# INFOMAN1 — Week 16 (F4): Verified Database Integration

**Name:** Owen Ezekiel A. Anchola  
**Student ID:** 2511003  
**INFOMAN1 Folder:** `week16/`  
**WEBDEV2 Branch:** `week16`

---

## 1. Test & Coverage

Testing only valid saves doesn't prove much, so my test matrix mixes happy-path CRUD with invalid inputs, duplicate keys, missing foreign keys, privilege denials, and a post-write rollback. Testing `DELETE` on an owner with pets checks that our `409` guardrail protects history, while running `CREATE TABLE` as `vetclinic_app` proves least privilege holds on real MySQL (`test_matrix.md`, `TC-01`–`TC-14`).

---

## 2. Reporting & Join Analysis

In our owner-pet summary query, I used `LEFT JOIN pet p ON p.owner_id = o.id` and `COUNT(p.id)` instead of `COUNT(*)` so an owner with zero pets still appears with `0` instead of `1`, while an owner with two pets shows `2`. If a child filter like `p.species = 'Dog'` is put in `WHERE` instead of `ON`, it turns the `LEFT JOIN` into an inner join and hides owners with no dogs (`evidence/01_verification_and_explain.txt`: Maria Santos = `2`, Paolo Navarro = `0`; scheduled appointments sum = `2200.00`).

---

## 3. Root Cause Analysis

Whilst testing `POST /api/pets` with `" MC-1001 "`, the `PetService.create()` method called `existsByMicrochipNumber()` on the untrimmed string for which it incorrectly returned `false`. The string was then trimmed to `"MC-1001"`. This triggered MySQL's `uk_pet_microchip` unique key constraint (`ERROR 1062`). Rather than returning a specific error message of `409 Microchip number already exists: MC-1001`, a generic error occurred. Correcting `PetService` to trim `microchipNumber` prior to calling `existsByMicrochipNumber()` resolved this issue and allowed `ApiSecurityMockMvcTest` retesting to be successful (`defects.md`).

---

## 4. Query Plan (`EXPLAIN`) & Index Balancing

Running `EXPLAIN` on our appointment summary query shows how MySQL joins `appointment`, `pet`, `owner`, and `veterinarian` using the primary/foreign key indexes (or a full scan on tiny 4-row tables when scanning is cheaper). Adding an index like `idx_pet_species` speeds up species filtering on large tables, though it adds slight write overhead and extra storage on inserts and updates, and any schema or index migration stays in SQL scripts owned by the maintainer, not Hibernate auto-DDL (`evidence/01_verification_and_explain.txt`).
