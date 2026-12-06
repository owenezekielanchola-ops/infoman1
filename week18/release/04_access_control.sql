-- INFOMAN1 Week 17 (F5) Release - 04_access_control.sql (Sanitized Template)
-- Replace <TARGET_DB>, <LOCAL_APP_PASSWORD>, and <LOCAL_REPORT_PASSWORD> locally outside Git
-- before executing as the Schema Maintainer (root).

CREATE USER IF NOT EXISTS 'vetclinic_app'@'127.0.0.1' IDENTIFIED BY '<LOCAL_APP_PASSWORD>';
CREATE USER IF NOT EXISTS 'vetclinic_app'@'localhost' IDENTIFIED BY '<LOCAL_APP_PASSWORD>';

CREATE USER IF NOT EXISTS 'vetclinic_report'@'127.0.0.1' IDENTIFIED BY '<LOCAL_REPORT_PASSWORD>';
CREATE USER IF NOT EXISTS 'vetclinic_report'@'localhost' IDENTIFIED BY '<LOCAL_REPORT_PASSWORD>';

GRANT SELECT, INSERT, UPDATE, DELETE ON <TARGET_DB>.owner TO 'vetclinic_app'@'127.0.0.1', 'vetclinic_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON <TARGET_DB>.pet TO 'vetclinic_app'@'127.0.0.1', 'vetclinic_app'@'localhost';
GRANT SELECT, UPDATE ON <TARGET_DB>.vaccine TO 'vetclinic_app'@'127.0.0.1', 'vetclinic_app'@'localhost';
GRANT SELECT, INSERT ON <TARGET_DB>.vaccination_record TO 'vetclinic_app'@'127.0.0.1', 'vetclinic_app'@'localhost';
GRANT SELECT ON <TARGET_DB>.appointment TO 'vetclinic_app'@'127.0.0.1', 'vetclinic_app'@'localhost';
GRANT SELECT ON <TARGET_DB>.veterinarian TO 'vetclinic_app'@'127.0.0.1', 'vetclinic_app'@'localhost';
GRANT SELECT, INSERT ON <TARGET_DB>.clinic_user TO 'vetclinic_app'@'127.0.0.1', 'vetclinic_app'@'localhost';
GRANT SELECT ON <TARGET_DB>.v_clinic_appointment_summary TO 'vetclinic_app'@'127.0.0.1', 'vetclinic_app'@'localhost';

GRANT SELECT ON <TARGET_DB>.v_clinic_appointment_summary TO 'vetclinic_report'@'127.0.0.1', 'vetclinic_report'@'localhost';
