# INFOMAN1 — Week 18 Final Examination Submission

- **Student / Contributor:** Owen Ezekiel A. Anchola (Student ID: `2511003`, solo project)
- **INFOMAN1 Repository & Final Folder:** https://github.com/owenezekielanchola-ops/infoman1/tree/main/week18
- **Connected WEBDEV2 Repository & Final Branch:** https://github.com/owenezekielanchola-ops/webdev2/tree/finals (application at branch root)
- **Unlisted YouTube Walkthrough URL:** `<PASTE_UNLISTED_YOUTUBE_URL_HERE>`

---

## 1. Final Artifact Index

| Artifact | Purpose | Location |
|---|---|---|
| Clean Release SQL Bundle | Complete schema, fictional seed, view, and sanitized least-privilege grant template | `week18/release/` (`01_schema.sql`–`04_access_control.sql`, `EXECUTION_ORDER.md`) |
| Sanitized Backup | Portable domain dump (`DEFINER` stripped) | `week18/backup_sanitized.sql` |
| Setup & Restore Guide | Clean database install, app config, smoke check, and safe restore | `week18/setup.md` |
| Final Test Matrix & Evidence | Cumulative database, report, savepoint, privilege, and restore evidence | `week18/test_matrix.md`, `week18/evidence/` (`01`–`05`) |
| Final Defense Explanations | Normalization, views, ACID/savepoints, privileges, and diagnosis | `week18/lecture.md` |
| Release-Readiness Audit (OA6) | Separate administrative readiness checklist | `week18/readiness.md` |

---

## 2. Walkthrough Timestamp Index (Combined Dual-Course Video)

| Timestamp | Chapter | Covered Evidence |
|---|---|---|
| `00:00` | Identity, Release & Requirements | `infoman1/week18/` + `webdev2` `finals` branch, 6 requirements |
| `01:00` | Data Design & Normalization | ERD, 6 domain tables + `clinic_user`, PK/FK/`CHECK`/`UNIQUE`, `owner_id` FD |
| `02:15` | Live Application CRUD & Delete Guard | `clinic_manager` Create/Read/Update/Delete `Owner` & `Pet`, `400`/`404`/`409` |
| `03:45` | Joined View & Report Verification | `v_clinic_appointment_summary` live update, `LEFT JOIN` `0`/`2` counts, `EXPLAIN` |
| `05:00` | Atomic Transactions & SQL Savepoints | `POST /api/vaccinations` commit (`10 -> 9`) + duplicate `409` rollback; `transactions.sql` savepoint |
| `06:30` | Access Control & Least Privilege | `READER` vs `MANAGER` + CSRF; `vetclinic_app` (`ERROR 1142` DDL), `vetclinic_report` view-only & `REVOKE`/`GRANT` |
| `08:00` | Verification, Bug Fix & Restore Rehearsal | `mvnw clean verify` (`14/14`), `PetService` trim/sort bug fixes, `vetclinic_f5_restore` + JAR restart |

---

## 3. Known Limitations

- Local packaged JAR deployment rehearsal used (`http://127.0.0.1:8080/`) instead of paid cloud hosting; TLS reverse-proxy settings (`COOKIE_SECURE`, `FORWARD_HEADERS_STRATEGY`) are documented in `webdev2/src/main/resources/application-release.properties`.
- On narrow `375px` mobile viewports, wide data tables scroll horizontally while forms stack vertically.
