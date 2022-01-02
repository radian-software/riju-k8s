BEGIN TRANSACTION;

DROP USER IF EXISTS language_config_manager;
DROP TABLE IF EXISTS active_language_config;
DROP TABLE IF EXISTS language_config;

DROP USER IF EXISTS session_manager;
DROP TABLE IF EXISTS execution_log;
DROP TYPE IF EXISTS execution_log_event_type;
DROP TABLE IF EXISTS execution_session;

DROP USER IF EXISTS developer_server;
DROP TABLE IF EXISTS developer_language_config;
DROP TABLE IF EXISTS login_session;
DROP TABLE IF EXISTS developer;

DROP USER IF EXISTS job_manager;
DROP TABLE IF EXISTS job_label;
DROP TABLE IF EXISTS job;
DROP TYPE IF EXISTS job_type;

DROP USER IF EXISTS artifact_manager;
DROP TABLE IF EXISTS artifact_dependency;
DROP TABLE IF EXISTS artifact_label;
DROP TABLE IF EXISTS artifact;
DROP TYPE IF EXISTS artifact_type;

COMMIT;
