# INFOMAN1 — Week 16 (F4) Checkpoint

**Name:** Owen Ezekiel A. Anchola  
**Student ID:** 2511003  
**INFOMAN1 Folder:** https://github.com/owenezekielanchola-ops/infoman1/tree/main/week16  
**Connected WEBDEV2 Branch:** https://github.com/owenezekielanchola-ops/webdev2/tree/week16 (application at branch root)

---

## 1. Environment, Accounts & Execution Order

- **MySQL Version:** `9.7.2` (InnoDB, port `3307`)
- **Runtime Account:** `vetclinic_app@127.0.0.1` / `localhost` (least-privilege DML, no DDL)
- **Disposable Test Database (`vetclinic_f4_test`):** Built cleanly from `week13/schema.sql`, `week13/seed.sql`, `week13/views.sql`, `week14/migration_f2.sql`, and `week15/migration_f3.sql`.
- **Setup & Run Commands:**
  ```powershell
  # 1. Rebuild vetclinic_f4_test (incl. clinic_user & vaccination_record seeds) and verify reports, LEFT JOIN counts, EXPLAIN FORMAT=TREE, and constraints
  mysql --force -h 127.0.0.1 -P 3307 -u root -p -t < week16/verification.sql

  # 2. Run automated tests against disposable vetclinic_f4_test (from webdev2 week16 branch)
  $env:TEST_DB_URL="jdbc:mysql://127.0.0.1:3307/vetclinic_f4_test"
  $env:TEST_DB_USERNAME="vetclinic_app"
  $env:TEST_DB_PASSWORD="<local-app-password>"
  .\mvnw.cmd test
  ```

---

## 2. Feature-Complete Checklist

| Scope Item | Status | Evidence |
|---|---|---|
| 3+ related domain tables (`owner`, `pet`, `veterinarian`, `appointment`, `vaccine`, `vaccination_record`) | Verified | `week13/schema.sql`, `week14/migration_f2.sql`, `week15/migration_f3.sql` |
| Persisted CRUD on two principal resources (`Owner` & `Pet`) | Verified | `test_matrix.md` (TC-01..TC-07), `evidence/02_maven_integration_and_regression.txt`, `evidence/03_browser_uat_results.txt` |
| Join-based SQL view & aggregate report (`v_clinic_appointment_summary` & `LEFT JOIN` counts) | Verified | `evidence/01_verification_and_explain.txt` |
| Atomic multi-record workflow commit & post-write rollback (`VaccinationService`) | Verified | `evidence/02_maven_integration_and_regression.txt` (`VaccinationMySqlIntegrationTest` TC-09, TC-10) |
| Restricted DB accounts (`vetclinic_app`, `vetclinic_report`) & role auth (`READER`, `MANAGER`) | Verified | `test_matrix.md` (TC-11, TC-12), `evidence/02_maven_integration_and_regression.txt` (`ApiSecurityMockMvcTest`) |

---

## 3. Remaining Limitations & Change Log

- **Remaining Limitations:** On a `375px` mobile viewport, data tables overflow horizontally (scrollable) while all forms stack cleanly. No automated deployment/backup scripts exist yet (scheduled for **Week 17 F5**).
- **Change Log:** Added `week16/verification.sql`, `week16/test_matrix.md`, `week16/defects.md`, `week16/lecture.md`, `week16/checkpoint.md`, and `week16/evidence/01_verification_and_explain.txt`; fixed 2 bugs in `webdev2` (`PetService`) and verified `13/13` Maven tests + `9/9` browser UAT cases.
