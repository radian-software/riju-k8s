FROM docker:20.10 AS docker
FROM rancher/k3d:5.1 AS k3d
FROM bitnami/kubectl:1.22 AS kubectl
FROM migrate/migrate:4 AS migrate
FROM hashicorp/terraform:1.0.11 AS terraform

FROM ubuntu:20.04 AS aws-cli

RUN apt-get update && \
    apt-get install -y curl unzip && \
    rm -rf /var/lib/apt/lists/*

RUN cd /tmp && \
    curl https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip -o awscli.zip && \
    unzip awscli.zip && \
    ./aws/install -i /opt/aws-cli -b /usr/bin && \
    rm -rf *

FROM ubuntu:20.04

RUN apt-get update && \
    apt-get install -y sudo && \
    rm -rf /var/lib/apt/lists/*

COPY --from=aws-cli /opt/aws-cli /opt/aws-cli
RUN ln -s /opt/aws-cli/v2/current/bin/aws /usr/bin/
COPY --from=docker /usr/local/bin/docker /usr/bin/
COPY --from=k3d /bin/k3d /usr/bin/
COPY --from=kubectl /opt/bitnami/kubectl/bin/kubectl /usr/bin/
COPY --from=migrate /usr/bin/migrate /usr/bin/
COPY --from=terraform /bin/terraform /usr/bin/
