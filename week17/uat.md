# INFOMAN1 — Week 17 (F5) Release User Acceptance Test (UAT)

- **Tester & Date:** Owen Ezekiel A. Anchola (`2026-12-06`)
- **System Under Test:** Packaged JAR `target/tasktracker-0.0.1-SNAPSHOT.jar` (`webdev2` `week17`) connected to restored MySQL target `vetclinic_f5_restore` as restricted user `vetclinic_app`
- **Evidence:** `evidence/02_restored_db_app_uat.txt`

| Scenario | Steps / Input | Expected | Actual Outcome | Status |
|---|---|---|---|---|
| UAT-1: Create & Read on Restored DB | `MANAGER` creates `Release Owner`, updates via `PUT`, creates `ReleasePet` (`MC-REL1`) | `201`, `200`, `201` persisted in `vetclinic_f5_restore` | Owner `#5` (`Release Owner Updated`) & Pet `#6` (`ReleasePet`) created and read back | PASS |
| UAT-2: Delete Policy Guardrail | `MANAGER` calls `DELETE /api/owners/5` while `ReleasePet` exists | Blocked with `409 Conflict` | `409` (`"Cannot delete owner with registered pets..."`) | PASS |
| UAT-3: Read-Only Role & Least Privilege | `READER` (`staff_reader`) filters `Dog` (`GET`), then attempts `POST /api/owners` with CSRF | `200` (3 Dogs), `POST` denied `403` | `GET` returned 3 Dogs; `POST` blocked `403` (`"Forbidden: insufficient permissions"`) | PASS |
| UAT-4: Atomic Workflow Commit & Rollback | `POST /api/vaccinations` for `ReleasePet`, then duplicate `(1, 1, 2026-10-01)` | `201` (`10 -> 9`), duplicate `409` leaves `9` | `201` (`stock_doses = 9`); duplicate `409` kept `stock_doses = 9` in MySQL | PASS |
| UAT-5: Logout & JAR Restart Persistence | `POST /api/auth/logout`, stop JAR, start fresh JAR instance 2, re-login & read | Post-logout `401`; restart retains `#5`, `#6`, and `stock_doses = 9` | Post-logout `401`; fresh JAR instance 2 confirmed all records persisted | PASS |
| UAT-6: Report View & Least-Privilege Reporting | Query `v_clinic_appointment_summary` on `vetclinic_f5_restore` as `vetclinic_report` (`ORDER BY appointment_id` + `SUM(fee)` where `SCHEDULED`), then attempt base-table `SELECT` on `owner` | View returns 4 joined rows (`SCHEDULED` fee sum = `2200.00`); direct `owner` read denied (`ERROR 1142`) | View returned all 4 joined rows (`total_scheduled_fees = 2200.00`); `SELECT` on `owner` denied with `ERROR 1142` | PASS |

## Fixes & Remaining Limitations
- **Rehearsal Finding:** `mysqldump` did not preserve `GRANT` rules and injected a source `DEFINER` comment on `v_clinic_appointment_summary`. Stripping `DEFINER` in `backup_sanitized.sql` and re-running `release/04_access_control.sql` on `vetclinic_f5_restore` resolved portability before starting the JAR.
- **Known Limitations:** Hosted cloud deployment and automated cron backup scheduling are out of scope for local F5 rehearsal; wide tables scroll horizontally on `375px` mobile screens.
