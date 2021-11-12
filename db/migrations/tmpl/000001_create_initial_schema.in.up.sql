BEGIN TRANSACTION;

-- language_config_manager

CREATE TABLE language_config(
  uid SERIAL PRIMARY KEY,
  lang TEXT NOT NULL,
  json JSONB NOT NULL,
  server_agent TEXT NOT NULL,
  image TEXT NOT NULL,
  active BOOLEAN NOT NULL,
  revision INT NOT NULL,
  create_ts TIMESTAMP NOT NULL
);

CREATE USER language_config_manager WITH PASSWORD '{{ .db.language_config_manager_password }}';

-- artifact_manager

CREATE TYPE artifact_type AS ENUM (
  'packaging_base_image',
  'runtime_base_image',
  'shared_dependency_deb',
  'language_deb',
  'language_image',
  'server_agent_binary'
);

CREATE TABLE artifact(
  uid SERIAL PRIMARY KEY,
  artifact_type artifact_type NOT NULL,
  hash TEXT NOT NULL,
  source_tar BLOB NOT NULL,
  create_ts TIMESTAMP NOT NULL
);

CREATE TABLE artifact_input(
  uid SERIAL PRIMARY KEY,
  output_artifact INT NOT NULL REFERENCES artifact (uid),
  input_artfact INT NOT NULL REFERENCES artifact (uid)
);

CREATE USER artifact_manager WITH PASSWORD '{{ .db.artifact_manager_password }}';

-- job_manager

CREATE USER job_manager WITH PASSWORD '{{ .db.job_manager_password }}';

-- developer_dashboard

CREATE TABLE dev_user(
  uid SERIAL PRIMARY KEY,
  github_username TEXT NOT NULL,
  github_email TEXT NOT NULL,
  create_ts TIMESTAMP NOT NULL
);


CREATE USER developer_dashboard WITH PASSWORD '{{ .db.developer_dashboard_password }}';

COMMIT;
