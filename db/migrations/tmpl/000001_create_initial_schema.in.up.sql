BEGIN TRANSACTION;

CREATE TYPE artifact_type AS ENUM (
  'packaging_base_image',
  'runtime_base_image',
  'shared_dependency_deb',
  'language_deb',
  'language_image'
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

CREATE TABLE lang_config(
  uid SERIAL PRIMARY KEY,
  lang TEXT NOT NULL,
  schema_version INT NOT NULL,
  json JSONB NOT NULL
);

CREATE TABLE dev_user(
  uid SERIAL PRIMARY KEY,
  github_username TEXT NOT NULL,
  github_email TEXT NOT NULL,
  create_ts TIMESTAMP NOT NULL
);

CREATE USER language_config_manager WITH PASSWORD '{{ .db.language_config_manager_password }}';
CREATE USER developer_dashboard WITH PASSWORD '{{ .db.developer_dashboard_password }}';
CREATE USER job_manager WITH PASSWORD '{{ .db.job_manager_password }}';

COMMIT;
