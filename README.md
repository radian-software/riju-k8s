# Riju on k8s

This branch tracks a ground-up rearchitecting of Riju to make it much
easier to iterate on and contribute to.

## Architecture stories

This section describes the architecture of Riju by mapping how various
requests will be routed through the system.

### User visits homepage

* User visits `riju.codes` in their browser
* Static content is served from Frontend S3 Bucket
* Frontend makes AJAX request to `api.riju.codes` to get list of
  languages to display
* Request is routed into k8s cluster by ELB
* Request is received by Web API and routed to Language Config Manager
* Language Config Manager retrieves info from Language DB (Postgres)
  and returns list of active language configs

### User runs code

* Frontend makes AJAX request to `api.riju.codes` to create a new
  session with a language config identifier
* Request is received by Web API and routed to Session Manager
* Session Manager gets language config from Language Config Manager,
  which validates that it's allowed to be used
* Session Manager uses the k8s API to create a new pod for the
  session, using the Docker image specified in the language config and
  passing in the language config as an environment variable
* A startup container in the pod downloads the version of the server
  agent binary specified by the language config and caches it in a
  host-mounted volume
* The main container mounts the server agent binary volume in
  read-only mode and waits
* Session Manager uses `kubectl exec` to run the server agent in the
  main container, which communicates with Session Manager over stdio
  using line-oriented JSON
* Session Manager mediates communication between the frontend and the
  container server agent via websocket; when the websocket is closed,
  it terminates the pod

### First-party developer creates new language

* Developer pushes new language to Riju on GitHub
* Developer visits `admin.riju.codes` in their browser
* Static content is served from Admin Frontend S3 Bucket
* Frontend makes AJAX request to check user authentication
* Admin Server checks user authentication in Admin DB and verifies
  against GitHub OAuth
* Admin Server clones or pulls Riju from GitHub to obtain and display
  list of available languages at each revision and branch
* Admin Server fetches and displays info about existing language
  configs from Language Config Manager
* Developer requests build for newly available language through
  frontend, selecting appropriate versions of server agent binary and
  base and packaging images
* Admin Server submits language build jobs to Job Manager

(... section unfinished ...)

## Principles

* All build artifacts will be immutable. Language configurations are
  immutable and the only thing that changes about them is whether or
  not we know the tests are passing for them.
* All services can be scaled horizontally and deployed independently.
* Services communicate with one another using gRPC.
* All services are containerized and deployed into a Kubernetes
  cluster.
* Services use persistent storage only as caching for performance
  reasons, never for correctness.

## Services

* Language Config Manager
* Session Manager
* Admin Server
* Job Manager
