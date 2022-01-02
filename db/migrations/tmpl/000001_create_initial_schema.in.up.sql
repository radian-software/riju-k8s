BEGIN TRANSACTION;

-- artifact_manager

CREATE TYPE artifact_type AS ENUM (
  'lang_config',
  'packaging_image',
  'lang_base_image',
  'lang_image',
  'agent_binary',
  'lang_deb',
  'shared_deb',
  'lang_test'
);

CREATE TABLE artifact(
  uid SERIAL PRIMARY KEY,
  external_id TEXT NOT NULL,
  parent_job_id TEXT,
  author_id TEXT NOT NULL,
  artifact_type artifact_type NOT NULL,
  registry_path TEXT,
  json JSONB,
  json_hash TEXT,
  debugging_used BOOL NOT NULL,
  create_ts TIMESTAMP NOT NULL,
  update_ts TIMESTAMP NOT NULL
);

CREATE TABLE artifact_label(
  uid SERIAL PRIMARY KEY,
  artifact INT NOT NULL REFERENCES artifact (uid),
  label_key TEXT NOT NULL,
  label_value TEXT NOT NULL,
  label_raw BOOL NOT NULL,
  create_ts TIMESTAMP NOT NULL,
  update_ts TIMESTAMP NOT NULL
);

CREATE TABLE artifact_dependency(
  uid SERIAL PRIMARY KEY,
  parent INT NOT NULL REFERENCES artifact (uid),
  child INT NOT NULL REFERENCES artifact (uid)
);

CREATE USER artifact_manager WITH PASSWORD '{{ .db.artifact_manager_password }}';

-- job_manager

CREATE TYPE job_type AS ENUM (
  'lang_deb',
  'shared_deb',
  'lang_image',
  'lang_test'
);

CREATE TABLE job(
  uid SERIAL PRIMARY KEY,
  external_id TEXT NOT NULL,
  author_id TEXT NOT NULL,
  job_type job_type NOT NULL,
  lang_config_id TEXT,
  packaging_image_id TEXT,
  lang_base_image_id TEXT,
  lang_deb_id TEXT,
  shared_deb_id ARRAY(TEXT),
  target_artifact_id TEXT,
  create_ts TIMESTAMP NOT NULL,
  scheduling_start_ts TIMESTAMP,
  start_ts TIMESTAMP,
  end_ts TIMESTAMP,
  success BOOL,
  worker_id TEXT,
  log_registry_path TEXT,
  debugging_allowed BOOL,
);

CREATE TABLE job_label(
  uid SERIAL PRIMARY KEY,
  job INT NOT NULL REFERENCES job (uid),
  label_key TEXT NOT NULL,
  label_value TEXT NOT NULL,
  label_raw BOOL NOT NULL,
  create_ts TIMESTAMP NOT NULL
);

CREATE USER job_manager WITH PASSWORD '{{ .db.job_manager_password }}';

-- developer_server

CREATE TABLE developer(
  uid SERIAL PRIMARY KEY,
  external_id TEXT NOT NULL,
  github_username TEXT NOT NULL,
  github_email TEXT NOT NULL,
  access_token TEXT,
  quota_job_max_length INT,
  quota_job_max_time_per_day INT,
  quota_job_concurrency INT,
  quota_job_count INT,
  quota_job_total_cpu_alloc INT,
  quota_job_total_mem_alloc INT,
  quota_job_total_fd_alloc INT,
  quota_usage_job_max_time_per_day INT,
  create_ts TIMESTAMP NOT NULL
);

CREATE TABLE login_session(
  uid SERIAL PRIMARY KEY,
  developer INT NOT NULL REFERENCES developer (uid),
  secret TEXT NOT NULL,
  create_ts TIMESTAMP NOT NULL,
  expires_ts TIMESTAMP NOT NULL
);

CREATE TABLE developer_language_config(
  uid SERIAL PRIMARY KEY,
  external_id TEXT NOT NULL,
  author INT NOT NULL REFERENCES developer (uid),
  lang TEXT NOT NULL,
  lang_image_id TEXT NOT NULL,
  lang_config_id TEXT NOT NULL,
  agent_binary_id TEXT NOT NULL,
  create_ts TIMESTAMP NOT NULL
);

CREATE USER developer_server WITH PASSWORD '{{ .db.developer_server_password }}';

-- session_manager

CREATE TABLE execution_session(
  uid SERIAL PRIMARY KEY,
  external_id TEXT NOT NULL,
  client_ip_address TEXT NOT NULL,
  lang_image_id TEXT NOT NULL,
  lang_config_id TEXT NOT NULL,
  agent_binary_id TEXT NOT NULL,
  start_ts TIMESTAMP NOT NULL,
  active_ts TIMESTAMP NOT NULL,
  end_ts TIMESTAMP,
  worker_id TEXT
);

CREATE TYPE execution_log_event_type AS ENUM (
  'run_code',
  'terminal_input'
);

CREATE TABLE execution_log(
  uid SERIAL PRIMARY KEY,
  execution_session INT NOT NULL REFERENCES execution_session (uid),
  event_type execution_log_event_type NOT NULL,
  body TEXT NOT NULL,
  create_ts TIMESTAMP NOT NULL
);

CREATE USER session_manager WITH PASSWORD '{{ .db.session_manager_password }}';

-- language_manager

CREATE TABLE language_config(
  uid SERIAL PRIMARY KEY,
  lang TEXT NOT NULL,
  lang_image_id TEXT NOT NULL,
  lang_config_id TEXT NOT NULL,
  agent_binary_id TEXT NOT NULL,
  revision INT NOT NULL,
  create_ts TIMESTAMP NOT NULL
);

CREATE TABLE active_language_config(
  uid SERIAL PRIMARY KEY,
  config INT REFERENCES language_config (uid)
);

CREATE USER language_config_manager WITH PASSWORD '{{ .db.language_config_manager_password }}';

COMMIT;
