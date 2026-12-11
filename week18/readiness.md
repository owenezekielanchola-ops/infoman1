# INFOMAN1 — Ongoing Assessment 6: Release-Readiness Audit

*(Administrative readiness audit only; separate from the final-exam rubric.)*

## 1. Source Location, Document Index & Video Reference

- **INFOMAN1 Repository & Final Folder:** https://github.com/owenezekielanchola-ops/infoman1/tree/main/week18 (branch `main`, cumulative deliverables `week18/submission.md`, `lecture.md`, `setup.md`, `test_matrix.md`, `readiness.md`, `backup_sanitized.sql`, `release/` `01`–`04`, `evidence/` `01`–`05`)
- **Connected WEBDEV2 Application:** https://github.com/owenezekielanchola-ops/webdev2/tree/finals (branch `finals`, Spring Boot + vanilla JS app at branch root `/`)
- **Unlisted YouTube Walkthrough:** https://youtu.be/D6BiIYKvztw (`12:40`, Unlisted, course-labeled chapter index in description)

## 2. Requirement-to-Document & Video Timestamp Map

| Requirement | INFOMAN1 Artifact | WEBDEV2 (`finals`) Artifact | Video Timestamp |
|---|---|---|---|
| Project identity, requirements & clean schema/seed setup | `week18/submission.md`, `week18/release/01_schema.sql`–`02_seed.sql`, `week18/setup.md`, `week13/lecture.md` | `docs/week17/setup.md`, `API.md`, `.env.example` | `0:00`–`1:07` |
| Full-stack architecture trace (JS -> Controller/DTO -> Service -> Repo -> MySQL) | `week18/submission.md` (linked WEBDEV2 architecture) | `app.js`, `PetController`, `CreatePetRequest`, `PetService`, `PetRepository`, `GlobalExceptionHandler` | `1:07`–`2:28` |
| Two-resource persisted CRUD, validation (`400`/`409`) & delete policy | `week18/test_matrix.md`, `week18/evidence/02_restored_db_app_uat.txt` | `OwnerController`, `PetController`, `static/app.js` | `2:28`–`6:33` |
| Joined view (`v_clinic_appointment_summary`), base-row update, `LEFT JOIN` & `EXPLAIN` | `week18/release/03_views.sql`, `week13/evidence/03_view_before_after.txt`, `week18/evidence/03_report_and_explain_verification.txt` | `docs/week16/test_report.md` | `6:33`–`7:42` |
| Atomic workflow commit/rollback, concurrency guard & SQL savepoints | `week18/evidence/04_sql_savepoint_proof.txt`, `week14/transactions.sql` | `VaccinationService.java`, `VaccineRepository.java`, `VaccinationMySqlIntegrationTest.java` | `7:42`–`9:53` |
| Access control (`vetclinic_app`, `vetclinic_report`, `REVOKE`/`GRANT`, roles/CSRF) | `week18/release/04_access_control.sql`, `week18/evidence/05_grants_denials_revoke_restore.txt`, `week15/evidence/02_runtime_app_crud_as_restricted_user.txt` | `SecurityConfig.java`, `AuthController.java` | `9:53`–`11:16` |
| Automated tests (`14/14`), defect diagnosis, backup/restore, tradeoffs & limitations | `week18/evidence/01_backup_restore_verification.txt`, `week18/backup_sanitized.sql`, `week18/lecture.md` | `docs/week18/evidence/01_final_clean_verify.txt`, `03_packaged_jar_uat_and_restart.txt`, `docs/week18/test_report.md` | `11:16`–`12:40` |

## 3. Individual Ownership & Known-Limitations Declaration

- **Ownership:** Solo work by **Owen Ezekiel A. Anchola** (`2511003`) across database design, SQL release/backup scripts, Spring Boot API/security, vanilla JS frontend, and test evidence.
- **Known Limitations:** Local packaged JAR rehearsal (`http://127.0.0.1:8080/`) used instead of paid cloud hosting (TLS reverse-proxy properties documented in `application-release.properties`); wide data tables scroll horizontally at `375px` mobile width; no real secrets or production data are committed.

## 4. Repository, Access & Video Verification Checklist

- [x] `infoman1/week18/` contains `submission.md`, `lecture.md`, `release/` (`01`–`04`, `EXECUTION_ORDER.md`), `setup.md`, `test_matrix.md`, `readiness.md`, `backup_sanitized.sql`, and `evidence/` (`01`–`05`).
- [x] `webdev2` `finals` branch is branched from `week17`, passes `.\mvnw.cmd clean verify` (`14/14`), includes `.env.example`, and has zero leaked `.env` files or passwords.
- [x] Repository permissions and deliverable URLs verified for assessor access (`infoman1/tree/main/week18` and `webdev2/tree/finals`).
- [x] Unlisted YouTube walkthrough (`https://youtu.be/D6BiIYKvztw`, `12:40`) verified as **Unlisted** (not Private), chapter-indexed from `0:00` to `12:40`, with legible code/UI capture, clear narrated audio/transcript, and zero visible passwords.
