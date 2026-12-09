# INFOMAN1 — Week 15 (F3): Database Accounts and Least Privilege

**Name:** Owen Ezekiel A. Anchola  
**Student ID:** 2511003  
**INFOMAN1 Folder:** `week15/`  
**WEBDEV2 Branch:** `week15`

---

## 1. Identity and Authorization

MySQL accounts and app users are two separate things: dozens of people log into our Veterinary Clinic app, while the Spring Boot backend connects using one dedicated `vetclinic_app` MySQL account. MySQL privileges control what SQL commands the backend connection can run, while app roles (`READER`, `MANAGER`) control what each logged-in person is allowed to do. Hiding a Delete button in HTML is not security either—both the API and MySQL have to enforce their own limits.

---

## 2. Least Privilege & Hosts

### Permission Matrix

| MySQL Identity | Host Scope | `owner`, `pet` | `vaccine` | `vaccination_record` | `clinic_user` | `appointment`, `veterinarian` | `v_clinic_appointment_summary` | DDL (`CREATE`/`ALTER`/`DROP`) |
|---|---|---|---|---|---|---|---|---|
| Maintainer (`root`) | `localhost` | ALL | ALL | ALL | ALL | ALL | ALL | Yes (migrations only) |
| Runtime (`vetclinic_app`) | `127.0.0.1`, `localhost` | `SELECT, INSERT, UPDATE, DELETE` | `SELECT, UPDATE` | `SELECT, INSERT` | `SELECT, INSERT` | `SELECT` | `SELECT` | Denied |
| Report (`vetclinic_report`) | `127.0.0.1`, `localhost` | Denied | Denied | Denied | Denied | Denied | `SELECT` | Denied |

I split access into three roles: the local admin/maintainer owns schema changes, `vetclinic_app` only gets table-level data permissions (`SELECT`, `INSERT`, `UPDATE`, and `DELETE` only on `owner` and `pet`), and `vetclinic_report` only gets `SELECT` on our summary view. Both restricted accounts are locked to `'127.0.0.1'` and `'localhost'` instead of wildcard `'%'` so remote hosts can't connect. Spring Boot stays on `ddl-auto=validate` so the runtime user never needs `CREATE` or `ALTER`.

---

## 3. GRANT / REVOKE & Views

Our `v_clinic_appointment_summary` view uses default `DEFINER` security (`DEFINER='root'@'localhost' SQL SECURITY DEFINER`), which lets `vetclinic_report` read joined appointment details without having direct `SELECT` on base tables like `owner` or `pet`. By contrast, `SQL SECURITY INVOKER` checks base-table permissions against the calling account rather than the view creator, which would cause `vetclinic_report` queries to fail unless direct `SELECT` privileges were also granted on `appointment`, `pet`, `owner`, and `veterinarian`. Keeping `DEFINER` preserves least privilege by exposing only the curated summary columns to the reporting user. When the admin runs `REVOKE SELECT` on that view, `vetclinic_report` immediately gets denied on its next session (`ERROR 1044`), and `SHOW GRANTS` confirms no broader permission remained. Restoring `GRANT SELECT` brings back only that report read without opening writes (`evidence/01_grants_denials_revoke_restore.txt`).

---

## 4. Diagnosis & Configuration

Earlier in F1/F2, `vetclinic_app` had a database-wide `GRANT SELECT, INSERT, UPDATE, DELETE ON vetclinic_f1.*`. Even after adding narrower table grants, `SHOW GRANTS` showed that old broad grant stayed active and would still let `vetclinic_app` delete from `vaccination_record`. Running `REVOKE ALL PRIVILEGES ON vetclinic_f1.*` before applying the table-level grants fixed the leak (`DELETE FROM vaccination_record` now fails with `ERROR 1142`), and all database credentials stay in local environment variables rather than Git or browser JavaScript (`evidence/01_grants_denials_revoke_restore.txt`, `02_runtime_app_crud_as_restricted_user.txt`).
