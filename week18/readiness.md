# INFOMAN1 — Ongoing Assessment 6: Release-Readiness Audit

*(Administrative readiness audit only; separate from the final-exam rubric.)*

## 1. Requirement-to-Document & Video Timestamp Map

| Requirement | INFOMAN1 Artifact | WEBDEV2 (`finals`) Artifact | Video Timestamp |
|---|---|---|---|
| Clean schema, seed, view & least-privilege setup | `week18/release/`, `week18/setup.md` | `docs/week17/setup.md`, `API.md` | `00:00`–`02:15` |
| Two-resource persisted CRUD & delete policy | `week18/test_matrix.md`, `evidence/02_restored_db_app_uat.txt` | `OwnerController`, `PetController`, `static/app.js` | `02:15`–`03:45` |
| Joined view, `LEFT JOIN` & `EXPLAIN` verification | `week18/evidence/03_report_and_explain_verification.txt` | `docs/week16/test_report.md` | `03:45`–`05:00` |
| Atomic workflow commit/rollback & SQL savepoints | `week18/evidence/04_sql_savepoint_proof.txt` | `VaccinationService.java`, `VaccinationMySqlIntegrationTest.java` | `05:00`–`06:30` |
| Access control (`vetclinic_app`, `vetclinic_report`, roles/CSRF) | `week18/evidence/05_grants_denials_revoke_restore.txt` | `SecurityConfig.java`, `AuthController.java` | `06:30`–`08:00` |
| Automated tests, defect diagnosis & restore rehearsal | `week18/evidence/01_backup_restore_verification.txt`, `lecture.md` | `docs/week18/evidence/01_final_clean_verify.txt`, `docs/week18/test_report.md` | `08:00`–End |

## 2. Individual Ownership & Known-Limitations Declaration

- **Ownership:** Solo work by **Owen Ezekiel A. Anchola** (`2511003`) across database design, SQL release/backup scripts, Spring Boot API/security, vanilla JS frontend, and test evidence.
- **Known Limitations:** Local packaged JAR rehearsal used instead of cloud hosting; wide data tables scroll horizontally at `375px` mobile width; no real secrets or production data are committed.

## 3. Repository & Video Verification Checklist

- [x] `infoman1/week18/` contains `submission.md`, `lecture.md`, `release/`, `setup.md`, `test_matrix.md`, `readiness.md`, `backup_sanitized.sql`, and `evidence/` (`01`–`05`).
- [x] `webdev2` `finals` branch is branched from `week17`, passes `.\mvnw.cmd clean verify` (`14/14`), and has no leaked `.env` or passwords.
- [ ] **Pending user recording:** Upload unlisted YouTube walkthrough (`<PASTE_UNLISTED_YOUTUBE_URL_HERE>`), confirm signed-out/private playback and clear audio/code readability, and verify public GitHub visibility on `main/week18` and `webdev2/tree/finals`.
