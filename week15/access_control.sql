-- INFOMAN1 Week 15 (F3) - Sanitized Least-Privilege Provisioning Template
-- DO NOT commit real passwords. Replace <LOCAL_APP_PASSWORD> and <LOCAL_REPORT_PASSWORD>
-- in a local copy outside Git before running as the Schema Maintainer (root).

-- 1. Create restricted accounts scoped to local hosts only (no '%' wildcard)
CREATE USER IF NOT EXISTS 'vetclinic_app'@'127.0.0.1' IDENTIFIED BY '<LOCAL_APP_PASSWORD>';
CREATE USER IF NOT EXISTS 'vetclinic_app'@'localhost' IDENTIFIED BY '<LOCAL_APP_PASSWORD>';

CREATE USER IF NOT EXISTS 'vetclinic_report'@'127.0.0.1' IDENTIFIED BY '<LOCAL_REPORT_PASSWORD>';
CREATE USER IF NOT EXISTS 'vetclinic_report'@'localhost' IDENTIFIED BY '<LOCAL_REPORT_PASSWORD>';

-- 2. Reset any prior grants on vetclinic_app before applying table-level grants
--    (Global REVOKE ALL PRIVILEGES, GRANT OPTION succeeds cleanly on both fresh servers and F1/F2 upgrades without ERROR 1141)
REVOKE ALL PRIVILEGES, GRANT OPTION FROM 'vetclinic_app'@'127.0.0.1', 'vetclinic_app'@'localhost';

-- 3. Grant least-privilege table permissions to vetclinic_app (no CREATE, ALTER, DROP, or GRANT OPTION)
GRANT SELECT, INSERT, UPDATE, DELETE ON vetclinic_f1.owner TO 'vetclinic_app'@'127.0.0.1', 'vetclinic_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON vetclinic_f1.pet TO 'vetclinic_app'@'127.0.0.1', 'vetclinic_app'@'localhost';
GRANT SELECT, UPDATE ON vetclinic_f1.vaccine TO 'vetclinic_app'@'127.0.0.1', 'vetclinic_app'@'localhost';
GRANT SELECT, INSERT ON vetclinic_f1.vaccination_record TO 'vetclinic_app'@'127.0.0.1', 'vetclinic_app'@'localhost';
GRANT SELECT ON vetclinic_f1.appointment TO 'vetclinic_app'@'127.0.0.1', 'vetclinic_app'@'localhost';
GRANT SELECT ON vetclinic_f1.veterinarian TO 'vetclinic_app'@'127.0.0.1', 'vetclinic_app'@'localhost';
GRANT SELECT, INSERT ON vetclinic_f1.clinic_user TO 'vetclinic_app'@'127.0.0.1', 'vetclinic_app'@'localhost';
GRANT SELECT ON vetclinic_f1.v_clinic_appointment_summary TO 'vetclinic_app'@'127.0.0.1', 'vetclinic_app'@'localhost';

-- 4. Grant read-only report access ONLY on the summary view (no base-table SELECT or writes)
GRANT SELECT ON vetclinic_f1.v_clinic_appointment_summary TO 'vetclinic_report'@'127.0.0.1', 'vetclinic_report'@'localhost';

-- 5. Inspect resulting grants
SHOW GRANTS FOR 'vetclinic_app'@'127.0.0.1';
SHOW GRANTS FOR 'vetclinic_report'@'127.0.0.1';

-- 6. Revoke & Restore Verification Sequence (run revoke, test denied read as vetclinic_report, then restore):
-- REVOKE SELECT ON vetclinic_f1.v_clinic_appointment_summary FROM 'vetclinic_report'@'127.0.0.1', 'vetclinic_report'@'localhost';
-- (Reconnect as vetclinic_report and verify SELECT fails with ERROR 1044 on database access or ERROR 1142 on SELECT command)
-- GRANT SELECT ON vetclinic_f1.v_clinic_appointment_summary TO 'vetclinic_report'@'127.0.0.1', 'vetclinic_report'@'localhost';
