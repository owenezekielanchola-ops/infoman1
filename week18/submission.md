# INFOMAN1 — Week 18 Final Examination Submission

- **Student / Contributor:** Owen Ezekiel A. Anchola (Student ID: `2511003`, solo project)
- **INFOMAN1 Repository & Final Folder:** https://github.com/owenezekielanchola-ops/infoman1/tree/main/week18
- **Connected WEBDEV2 Repository & Final Branch:** https://github.com/owenezekielanchola-ops/webdev2/tree/finals (application at branch root)
- **Unlisted YouTube Walkthrough URL:** https://youtu.be/D6BiIYKvztw (Unlisted, `12:40`, combined INFOMAN1 + WEBDEV2 walkthrough with course-labeled chapters)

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

| Timestamp | Course | Chapter | Covered Evidence |
|---|---|---|---|
| `0:00` | `BOTH` | Intro, Release & Project Overview | `infoman1/week18/` + `webdev2` `finals` branch, Veterinary Clinic scope, `:8080` JAR + MySQL 9.7 `:3307` |
| `0:23` | `INFOMAN1` | ERD, SQL Schema, 3NF & Delete Policy | `week13/lecture.md` ERD, `release/01_schema.sql` (6 domain tables + `clinic_user`, InnoDB, PK/FK/`UNIQUE`/`NOT NULL`/`CHECK`, `owner_id` FD, `409` delete policy) |
| `1:07` | `WEBDEV2` | Full-Stack Architecture Trace | `app.js` fetch + CSRF -> `PetController` -> `CreatePetRequest` DTO/Validation -> `PetService` -> `PetRepository` -> `GlobalExceptionHandler` |
| `2:28` | `BOTH` | Live App CRUD, Validation & MySQL Persistence | `clinic_manager` login, filter, `400` validation, `Owner` & `Pet` Create/Edit + `F5` reload, live MySQL CLI check (`4:46`), duplicate microchip `409`, linked delete `409` & ordered `204` delete |
| `6:33` | `INFOMAN1` | Live SQL View, Base-Row Change & EXPLAIN | `release/03_views.sql`, live `v_clinic_appointment_summary` query, base-row update (`650 -> 700`), `LEFT JOIN` `COUNT(p.id)` (`0`/`2`), `2200.00` total, `EXPLAIN` PK lookups |
| `7:42` | `BOTH` | Atomic Workflow, Rollback & SQL Savepoints | `POST /api/vaccinations` commit + duplicate `409` rollback verified in MySQL CLI; `VaccinationService` `@Transactional` + `WHERE stock_doses > 0`; `04_sql_savepoint_proof.txt` (`ROLLBACK TO SAVEPOINT` vs full `ROLLBACK`) |
| `9:53` | `BOTH` | Roles, Direct API/CSRF & MySQL Least Privilege | `staff_reader` read-only UI, live `curl` anonymous `401`, direct API `READER` `403` / missing CSRF `403` / post-logout `401` / BCrypt; `vetclinic_app` (`ERROR 1142` DDL/delete), `vetclinic_report` `DEFINER` view-only & `REVOKE`/`GRANT` |
| `11:16` | `BOTH` | Tests, Bug Fix, Backup/Restore, Tradeoffs & Limitations | `14/14` Maven tests, packaged JAR restart persistence, env-var names, `PetService` `.trim()` & sort allow-list fixes, `ddl-auto=validate`, `mysqldump` `vetclinic_f5_source` -> `vetclinic_f5_restore`, tradeoffs & limitations (`12:15`–`12:40`) |

---

## 3. Known Limitations

- Local packaged JAR deployment rehearsal used (`http://127.0.0.1:8080/`) instead of paid cloud hosting; TLS reverse-proxy settings (`COOKIE_SECURE`, `FORWARD_HEADERS_STRATEGY`) are documented in `webdev2/src/main/resources/application-release.properties`.
- On narrow `375px` mobile viewports, wide data tables scroll horizontally while forms stack vertically.
