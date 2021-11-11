FROM migrate/migrate:4 AS migrate
FROM ubuntu:20.04

COPY --from=migrate /usr/bin/migrate /usr/bin/
