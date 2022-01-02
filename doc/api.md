# Riju API spec

Successful responses are 2xx, failed responses are 4xx or 5xx,
typically with an error in JSON format, e.g.

```
{
  "error": "something"
}
```

## Riju public API

Public API is unauthenticated.

### Get list of languages

Request is `GET /api/v2/languages`. Response is:

```
{
  "python": {
    "id": "python",
    "aliases": [
      "python3",
      "python2",
      "py"
    ],
    "name": "Python",
    ...
  },
  ...
}
```

Only a subset of fields are included.

### Create an execution session

Request is `POST /api/v2/session/python`. Response is:

```
{
  "id": "some-uuid"
}
```

Session times out if no initial connection happens within 60 seconds,
or after 5 minutes of inactivity (no heartbeat), or unconditionally
after 4 hours.

### Attach to an execution session

Request is `GET /api/v2/session/some-uuid?start_at=42`. Response is to
initiate a websocket connection, terminating all other active clients
with a notification that somebody else connected.

Websocket format is text messages in JSON. All messages have `event`
and `seq` keys (separately incrementing integers for client and server
messages, starting at `0`). A value of `-1` for `seq` is used for
sequencing control messages. Upon connection the server sends a
notification about the last message it received from the client (`-1`
in the case of no messages having been received):

```
{
  "seq": -1,
  "event": "lastMessageReceived",
  "seq": -1
}
```

In the case of disconnection, this lets the client know about anything
it needs to re-send. In addition, when reattaching, the client can set
`start_at` to the `seq` after the last message it received. (Otherwise
`start_at` effectively defaults to zero.) The server will replay any
messages necessary, and will warn the client in case some were dropped
due to falling out of buffer:

```
{
  "seq": -1,
  "event": "messagesDropped",
  "firstSeq": 42,
  "lastSeq": 45
}
```

Before starting container initialization, the server sends the
language configuration:

```
{
  "seq": 0,
  "event": "langConfig",
  "config": {
    "id": "python",
    ...
  }
}
```

Then once the container is provisioned this is announced to the
client:

```
{
  "seq": 1,
  "event": "containerProvisioned"
}
```

If a fatal error occurs at any point, a final message is sent and the
socket is closed:

```
{
  "seq": 1,
  "event": "fatalError",
  "error": "OCI runtime create failed: have fun lol"
}
```

Otherwise, further messages are (for the most part) passed through
directly to the server agent in the container. One exception is
heartbeat pings from the client, which should be sent every 60 seconds
to keep the container alive:

```
{
  "seq": 42,
  "event": "heartbeat"
}
```

If heartbeats are not received for 5 minutes then the container is
closed and any clients receive a message before their socket is
terminated:

```
{
  "seq": 57,
  "event": "sessionTimedOut",
  "reason": "did not receive heartbeat from client for 5 minutes"
}
```

## Riju developer API

### Authenticate to developer dashboard

Request is `POST /api/v2/login` with body:

```
{
  "code": "some string from github oauth"
}
```

Response is:

```
{
  "authToken": "some secret"
}
```

Further requests are authenticated using `Authorization: Bearer
${authToken}` or `Cookie: authToken=${authToken}`.

### Submit a job

Request is `POST /api/v2/job` with body:

```
{
  "type": "lang_deb",
  "inputs": {
    "langConfigId": "some-uuid",
    "packagingImageId": "some-uuid"
  },
  "userLabels": {
    "note": "Using the new version of GCC"
  }
}
```

Response is:

```
{
  "id": "some-uuid",
  "status": {
    "stage": "waitingToSchedule",
    "numJobsAhead": 3
  },
  "timeline": {
    "created": "iso8601 timestamp"
  }
}
```

### Check job status

Request is `GET /api/v2/job/some-uuid`. Response while job is waiting
to schedule:

```
{
  "id": "some-uuid",
  "status": {
    "stage": "waitingToSchedule",
    "numJobsAhead": 3
  },
  "timeline": {
    "submitted": "iso8601 timestamp"
  }
}
```

Response while job is scheduling:

```
{
  "id": "some-uuid",
  "status": {
    "stage": "scheduling"
  },
  "timeline": {
    "submitted": "iso8601 timestamp",
    "startedScheduling": "iso8601 timestamp"
  }
}
```

Response while job is running:

```
{
  "id": "some-uuid",
  "status": {
    "stage": "running"
  },
  "timeline": {
    "submitted": "iso8601 timestamp",
    "startedScheduling": "iso8601 timestamp",
    "startedRunning": "iso8601 timestamp"
  }
}
```

Response when job has terminated:

```
{
  "id": "some-uuid",
  "status": {
    "stage": "completed",
    "succeeded": true
  },
  "timeline": {
    "submitted": "iso8601 timestamp",
    "startedScheduling": "iso8601 timestamp",
    "startedRunning": "iso8601 timestamp",
    "completed": "iso8601 timestamp"
  }
}
```

### Attach to a build job to stream logs

Request is `GET /api/v2/job/some-uuid/logs?start_at=42`. Response is
to initiate a websocket connection (multiple clients are allowed at
the same time).

Websocket format is text messages in JSON. All messages have `event`
and `seq` keys (incrementing integer, starting at `0`). A value of
`-1` for `seq` is used for sequencing control messages. Websocket is
unidirectional from server to client.

If `start_at` is omitted then all messages are sent from the
beginning; otherwise, messages starting at the given `seq` are sent.
Further messages are streamed in real time. If some messages were
dropped due to falling out of buffer, the server sends a warning:

```
{
  "seq": -1,
  "event": "messagesDropped",
  "firstSeq": 42,
  "lastSeq": 45
}
```

State changes are sent as websocket messages, using the same format as
`GET /api/v2/job/some-uuid`, and this is the first message sent upon
new connection:

```
{
  "seq": 0,
  "event": "jobInfo",
  "info": {
    "id": "some-uuid",
    "status": {
      "stage": "running"
    },
    "timeline": {
      "submitted": "iso8601 timestamp",
      "startedScheduling": "iso8601 timestamp",
      "startedRunning": "iso8601 timestamp"
    }
  }
}
```

The other message type is a log line:

```
{
  "seq": "1",
  "event": "logOutput",
  "output": "--- Riju build job #537 ---\n"
}
```

### Attach to a build job to debug

Request is `GET /api/v2/job/some-uuid/debug`. Response is to initiate
a bidirectional websocket connection. All messages have an `event`
key. Server reports output:

```
{
  "event": "terminalOutput",
  "output": "bash4.2$ "
}
```

And client sends input:

```
{
  "event": "terminalInput",
  "input": "ls -lA\r"
}
```

The client should also send heartbeats every 60 seconds:

```
{
  "event": "heartbeat"
}
```

The websocket is tied to a live shell session and when the websocket
closes the process is killed. Session times out after 5 minutes of
inactivity (no heartbeat), or unconditionally after user exceeds their
job length quota.
