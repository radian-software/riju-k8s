FROM docker:20.10 AS docker
FROM rancher/k3d:5.1 AS k3d
FROM bitnami/kubectl:1.22 AS kubectl
FROM ubuntu:20.04

RUN apt-get update && apt-get install -y sudo && rm -rf /var/lib/apt/lists/*

COPY --from=docker /usr/local/bin/docker /usr/bin/
COPY --from=k3d /bin/k3d /usr/bin/
COPY --from=kubectl /opt/bitnami/kubectl/bin/kubectl /usr/bin/
