BEGIN TRANSACTION;

DROP USER IF EXISTS developer_dashboard;
DROP TABLE IF EXISTS dev_user;

DROP USER IF EXISTS job_manager;

DROP USER IF EXISTS artifact_manager;
DROP TABLE IF EXISTS artifact_input;
DROP TABLE IF EXISTS artifact;
DROP TYPE IF EXISTS artifact_type;

DROP USER IF EXISTS language_config_manager;
DROP TABLE IF EXISTS language_config;

COMMIT;
