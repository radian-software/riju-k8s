# Riju on k8s

This branch tracks a ground-up rearchitecting of Riju to make it much
easier to iterate on and contribute to.

(Edit 2026: this did not pan out.)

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
* Artifact Manager
* Developer Dashboard
* Job Manager

## REST API

### List languages

```
GET /v1/language-configs

HTTP 200
[
  {
    "id": "python",
    "name": "Python",
    "revision": 5
  },
  ...
]
```

### Get language configuration

```
GET /v1/language-config?lang=python[&revision=5]

HTTP 200
{
  "isAlias": false,
  "config": {
    "id": "python",
    "name": "Python",
    "repl": "python3 -u",
    ...
  },
  "revision": 5
}
```

Or if non-canonical language ID is passed:

```
GET /v1/language-config?lang=py

HTTP 301
{
  "isAlias": true,
  "canonicalForm": "python"
}
```

Or if nonexistent language is requested:

```
GET /v1/language-config?lang=foo

HTTP 404
{
  "error": "no such language: foo"
}
```

### Create session

```
POST /v1/session?lang=python

HTTP 201
{
  "id": "4b3f57cc842c4afaa45d5d6ebc667c82"
}
```

### Connect to session

```
GET /v1/session?id=4b3f57cc842c4afaa45d5d6ebc667c82

HTTP 101
{ ... }
```

### Close session explicitly

```
DELETE /v1/session?id=4b3f57cc842c4afaa45d5d6ebc667c82

HTTP 200
{}
```

### Authenticate user with OAuth

```
POST /v1/dev/login?code=xxx

HTTP 200
Set-Cookie: riju-session-token=xyz
{}
```

Auth token can be passed as either cookie or Authorization header.

### Invalidate session token

```
POST /v1/dev/logout
Authorization: Bearer xyz

HTTP 200
Set-Cookie: riju-session-token=; expires
{}
```

### Invalidate all session tokens

```
POST /v1/dev/logout-all
Authorization: Bearer xyz

HTTP 200
Set-Cookie: riju-session-token=; expires
{}
```

### Get auth token for Docker pushes

```
GET /v1/dev/admin/docker/token
Authorization: Bearer xyz

HTTP 200
{
  "token": "abc"
}
```

### Push Docker image

```
docker login api.riju.codes/v1/dev/admin/docker --username=_ --password-stdin <<< abc
docker push api.riju.codes/v1/dev/admin/docker/riju:446df5ab778741f8b66ab26f677c41dd
```

### Register Docker image

```
PUT /v1/dev/admin/docker/image?name=runtime&id=446df5ab778741f8b66ab26f677c41dd
Authorization: Bearer xyz

HTTP 204
{}
```
