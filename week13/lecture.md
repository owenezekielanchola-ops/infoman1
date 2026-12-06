# INFOMAN1 — Week 13 (F1): Connected Database Foundation and Views

**Name:** Owen Ezekiel A. Anchola  
**Student ID:** 2511003  
**INFOMAN1 Folder:** `week13/`  
**WEBDEV2 Branch:** `week13` (branched from `week11`)

---

## 1. Six Checkable Requirements (Veterinary Clinic Domain)

1. **Register Owner:** A clinic staff member can store a pet owner with a required `full_name`, unique `phone` (at least 7 characters), and unique `email`.
2. **Register Pet with Valid Owner:** A clinic staff member can register a pet with a unique `microchip_number`, required `name` and `species`, and a valid `owner_id` referencing an existing `owner`.
3. **Read and Filter Pets in Browser:** A user can load the pet directory page in a browser and read live MySQL `pet` rows (including filtering by `species`) via `GET /api/pets`.
4. **Schedule Appointment:** A clinic staff member can create an appointment for an existing `pet_id` and existing `vet_id` with a non-negative `fee` (`DECIMAL(10,2) >= 0.00`) and valid `status` (`SCHEDULED`, `COMPLETED`, or `CANCELLED`).
5. **Record Vaccination Without Duplicates:** A veterinarian can record a vaccination for an existing `pet_id` and `vaccine_id` on an `administered_date`, rejecting duplicate `(pet_id, vaccine_id, administered_date)` entries and invalid `next_due_date < administered_date`.
6. **Clinic Appointment Summary View:** Staff can query `v_clinic_appointment_summary` to view joined appointment, pet, owner, and veterinarian details reflecting live base-table data.

---

## 2. Baseline Audit & Repair Plan

| Area | Status on `webdev2` `week11` | File / Reference | Week 13 Action |
|---|---|---|---|
| Pet REST API & DTO validation | Working | `PetController.java`, `PetService.java`, `CreatePetRequest.java`, `UpdatePetRequest.java`, `GlobalExceptionHandler.java` | Kept intact on `week13` |
| Veterinary JPA entities | Working (basic mappings) | `Owner.java`, `Pet.java`, `Veterinarian.java`, `Appointment.java`, `Vaccine.java`, `VaccinationRecord.java` | Matched to explicit SQL schema (`schema.sql`) |
| Standalone SQL DDL, constraints & seed | Missing | Previously relied on `ddl-auto=create` and `PetDataSeeder.java` | Added `schema.sql`, `seed.sql`, `views.sql`; switched to `ddl-auto=validate` |
| Database credentials & security | Incomplete (secret risk) | `week11` `application.properties` hardcoded MySQL password | Moved to `DB_URL`, `DB_USERNAME`, `DB_PASSWORD` env vars + `.env.example` |
| Leftover earlier-week lab code | Needs cleanup | `Task*`, `User*`, `Department*`, `Employee*`, `Student*`, `Course*`, `Enrollment*`, `Week9LabRunner` | Removed from `week13` branch so `ddl-auto=validate` cleanly checks clinic tables |
| Vanilla JS read interface | Missing | No `static/` frontend on `week11` | Added `static/index.html` and `static/app.js` calling `/api/pets` |

My completed Week 11 final project is a Veterinary Clinic application which utilises Spring Boot and MySQL. Presently functionality includes Pet, DTO validation, exceptions and `/api/pets`. However, there are no standalone SQL constraints on `Owner` and `Appointment`; secure access details are also yet to be implemented and no basic JavaScript browser 'front-end' has been attached to confirm MySQL query execution. During Week 13 I will generate a neat script for the database schema; switch off table auto-recreation (`ddl-auto=create`); store database access information within environment variables; and link a read-only browser front-end to ensure MySQL queries can be confirmed.

---

## 3. Relational Design: ERD, Dependencies & Normalization

### Entity-Relationship Diagram

```mermaid
erDiagram
    OWNER {
        BIGINT id PK "NOT NULL, AUTO_INCREMENT"
        VARCHAR(100) full_name "NOT NULL"
        VARCHAR(20) phone "NOT NULL, UNIQUE"
        VARCHAR(120) email "NOT NULL, UNIQUE"
    }
    PET {
        BIGINT id PK "NOT NULL, AUTO_INCREMENT"
        VARCHAR(50) microchip_number "NOT NULL, UNIQUE"
        VARCHAR(100) name "NOT NULL"
        VARCHAR(50) species "NOT NULL"
        VARCHAR(80) breed "NULL"
        BIGINT owner_id FK "NOT NULL"
    }
    VETERINARIAN {
        BIGINT id PK "NOT NULL, AUTO_INCREMENT"
        VARCHAR(100) full_name "NOT NULL"
        VARCHAR(50) license_number "NOT NULL, UNIQUE"
        VARCHAR(100) specialization "NOT NULL"
    }
    APPOINTMENT {
        BIGINT id PK "NOT NULL, AUTO_INCREMENT"
        DATETIME appointment_date "NOT NULL"
        VARCHAR(255) reason "NOT NULL"
        DECIMAL(10_2) fee "NOT NULL, DEFAULT 500.00, CHECK >= 0"
        VARCHAR(20) status "NOT NULL, DEFAULT SCHEDULED"
        BIGINT pet_id FK "NOT NULL"
        BIGINT vet_id FK "NOT NULL"
    }
    VACCINE {
        BIGINT id PK "NOT NULL, AUTO_INCREMENT"
        VARCHAR(100) name "NOT NULL, UNIQUE"
        VARCHAR(100) manufacturer "NOT NULL"
    }
    VACCINATION_RECORD {
        BIGINT id PK "NOT NULL, AUTO_INCREMENT"
        BIGINT pet_id FK "NOT NULL"
        BIGINT vaccine_id FK "NOT NULL"
        DATE administered_date "NOT NULL"
        DATE next_due_date "NULL, CHECK >= administered_date"
    }

    OWNER ||--o{ PET : "owns (1 to 0..N)"
    PET ||--o{ APPOINTMENT : "books (1 to 0..N)"
    VETERINARIAN ||--o{ APPOINTMENT : "handles (1 to 0..N)"
    PET ||--o{ VACCINATION_RECORD : "receives (1 to 0..N)"
    VACCINE ||--o{ VACCINATION_RECORD : "administered in (1 to 0..N)"
```

### Normalization & Anomaly Explanation

Within this model, `owner_id` functionally determines `full_name`, `phone`, and `email` and this is contained within the `owner` table. Pet information (`microchip_number`, `name`, `species`, `breed`, and `owner_id`) is functionally dependent on `pet_id` (`pet.id`) and should therefore be within the `pet` table. Splitting the `owner`, `pet`, and `appointment` tables stops update anomalies occurring as only one row needs to be amended if an owner's phone number changes. Insertion and deletion anomalies are also avoided; an owner or vet can be entered into the system without first having an appointment. Likewise, deleting an appointment does not result in the loss of either a pet or owner's information. It is also appropriate for the `pet` table to contain a foreign key of `owner_id` as this is anticipated within 3NF and does not contravene normalization rules.

---

## 4. SQL View vs Base Tables

The view `v_clinic_appointment_summary` (`week13/views.sql`) joins `appointment`, `pet`, `owner`, and `veterinarian` using explicit column aliases.

Unlike a table, an SQL view is not a table copy. Therefore there is no data duplication and data is continually sourced from the current `pet`, `owner`, `appointment`, and `veterinarian` tables. As a view combines information from several tables, insertions and modifications should be made to the underlying tables. Furthermore, a view does not in itself provide security. Rather, the view definer/invoker and the database user will determine what security is available. After modifying a test record in one of the base tables, I found that the view automatically reflected my update even though I did not need to re-define it.

- **Observed output (`evidence/03_view_before_after.txt`):** Before updating, `appointment_id = 1` (`Bantay`, `Maria Santos`, `Dr. Nina Villanueva`) showed `status = SCHEDULED` and `fee = 650.00`. After running `UPDATE appointment SET status = 'COMPLETED', fee = 700.00 WHERE id = 1;`, re-querying `v_clinic_appointment_summary` immediately returned `COMPLETED` and `700.00` without recreating the view.

---

## 5. Application Read Path, Secrets, and Connection Diagnosis

Upon loading a front end, JavaScript makes an HTTP `GET` request to the Spring Boot `PetController` which subsequently uses `PetService` and `PetRepository`. Spring Data JPA converts this into a MySQL parameterised SQL query using JDBC (`mysql-connector-j`). It then populates `PetDTO`s from the results and transmits these to the browser in JSON format. Never include database login information within front end JavaScript or in Git – this may be viewed both by those with access to the Git repository and also in the browser's network tab. Only dummy variable names should therefore be in Git with actual sensitive data being stored in local environment variables. To diagnose why a database connection might not be working I first verify that the MySQL server is active, that the correct port is accessible, that the required database exists, that the associated username and password are recognised and that relevant tables and the query/entity relationship are all correctly configured.

- **Diagnosed connection check (`evidence/05_connection_diagnosis.txt`):** Connecting as `vetclinic_app` to `127.0.0.1:3307` (`vetclinic_f1`) without `DB_PASSWORD` failed at the credential step with `ERROR 1045 (28000): Access denied for user 'vetclinic_app'@'localhost' (using password: NO)`. Confirming the server (`MySQL 9.7.2`), port (`3307`), database (`vetclinic_f1`), and supplying `DB_PASSWORD` resolved the access error, and Spring Boot's `ddl-auto=validate` and `GET /api/pets` then succeeded (`evidence/04_app_read_and_sql.txt`).
