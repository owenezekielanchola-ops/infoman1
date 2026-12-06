# Release SQL Execution Order

Execute as the Schema Maintainer (`root`) against a newly created empty target database (for example, `vetclinic_f5_source` or `vetclinic_release`):

1. Create target database:
   ```sql
   CREATE DATABASE IF NOT EXISTS <TARGET_DB> CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
   ```
2. Install schema (parent tables before child tables):
   ```powershell
   mysql -h 127.0.0.1 -P 3307 -u root -p <TARGET_DB> < release/01_schema.sql
   ```
3. Load fictional deterministic seed data:
   ```powershell
   mysql -h 127.0.0.1 -P 3307 -u root -p <TARGET_DB> < release/02_seed.sql
   ```
4. Create join-based summary view:
   ```powershell
   mysql -h 127.0.0.1 -P 3307 -u root -p <TARGET_DB> < release/03_views.sql
   ```
5. Substitute `<TARGET_DB>`, `<LOCAL_APP_PASSWORD>`, and `<LOCAL_REPORT_PASSWORD>` in a local copy of `release/04_access_control.sql` outside Git and execute it:
   ```powershell
   mysql -h 127.0.0.1 -P 3307 -u root -p < local_access_control.sql
   ```
6. Start the `webdev2` `week17` packaged JAR with `DB_URL`, `DB_USERNAME=vetclinic_app`, `DB_PASSWORD`, `APP_READER_PASSWORD`, and `APP_MANAGER_PASSWORD`.
