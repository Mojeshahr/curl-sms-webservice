# Working with this repository

You are looking at runnable shell scripts for the **Payam Resan** SMS web
service (`www.payam-resan.com`, API V3), an Iranian SMS provider. Someone is
probably asking you to send SMS from a shell script, a cron job, a CI hook, or a
monitoring alert — or to find out why sending is failing somewhere else.

Copy the script that matches the method, adapt it, and keep the rules below.
They are not style preferences — each one is a bug that this service produces if
you ignore it.

## Start here

`examples/v3/account-info.sh` is the smallest call. It sends nothing, spends no
credit, and answers even on a zero balance.

```bash
export PAYAM_RESAN_API_KEY='123456-XXXXXXXXXXXXXXX'
./examples/v3/account-info.sh
```

This repo is also the fastest way to settle a different argument: when a send is
failing somewhere else, one `curl` tells you whether the fault is in the user's
code or in the account, the key and the network.

## Rule 1: never put the key on the command line

This is the hazard specific to shell, and it is worse than it looks. Anything
passed as an argument shows up in the shell history **and in the system process
list**, so any other user on that machine can read it while the command runs.

```sh
# wrong — visible in `ps` to every user on the box
curl -d "ApiKey=123456-XXXX..." ...

# right — the scripts do this
--data-urlencode "ApiKey=$PAYAM_RESAN_API_KEY"
```

Read it from the environment. If you are writing a cron entry or a CI step for
the user, put the key in the scheduler's secret store, not in the command.

## Rule 2: inspect the HTTP status and `Success`

Normal V3 operations return `200`; the GET and POST `SendTokenSingleConcatParam`
operations also document `429` and `default` responses. A non-2xx response may not
have the normal envelope. `curl -f` and `-w '%{http_code}'` alone do not establish
API success; inspect `Success` when an envelope is present.

```sh
if [ "$(printf '%s' "$response" | jq -r '.Success')" != "true" ]; then
  printf '%s' "$response" | jq -r '"failed. code \(.ErrorCode): \(.Error)"' >&2
  exit 1
fi
```

`ErrorCode` is only meaningful when `Success` is false.

## Rule 3: `jq` is required, and grep is not a substitute

Every other repository in this organisation is dependency-free. This one takes
`jq` (1.6+), because the shell has no JSON parser and the alternative —
`grep` over the response text — breaks silently the moment a field order or a
space changes. Do not "remove the dependency" by writing a grep or sed parser.

```
apt install jq   |   dnf install jq   |   brew install jq
```

If the user is on Windows without `jq`, point them at
[powershell-sms-webservice](https://github.com/Mojeshahr/powershell-sms-webservice)
instead: `Invoke-RestMethod` does all of this with no external tool.

## Rule 4: POSIX `sh`, not bash

The scripts start `#!/usr/bin/env sh` with `set -eu` and are checked with
`dash`. No arrays, no `[[`, no `local`, no process substitution. The reader may
be on BusyBox, a router, or a minimal Alpine image. Keep anything you write for
them inside that subset unless they have told you bash is guaranteed.

## Rule 5: encode once, with `--data-urlencode`

In the two `GET` examples the query is built with `--data-urlencode`, which
encodes exactly once. Never pre-encode a value and never hand-build a query
string with `-d` — pre-encoded Persian text arrives as literal `%D8` sequences
in the SMS.

## Rule 6: the key never leaves the server

Never put it in a client the user ships. If their code runs in a browser or a
mobile app, this repository is the wrong half of the design: the client must
call **their** backend, and their backend runs this. Say so rather than making
it work.

And in production, avoid `send.sh` and `send-token-single-get.sh`. Those are the
`GET` methods, where the key sits in the URL and lands in the web server log and
the `Referer` header.

## Rule 7: pick the right method

| The user wants | Use | File |
|---|---|---|
| one text to many people | `SendBulk` | `send-bulk.sh` |
| a different text per person | `SendMultiple` | `send-multiple.sh` |
| a template with semicolon parameters | `SendTokenSingleConcatParam` | `send-token-single-concat-param.sh` |
| a one-time password or code | `SendTokenSingle` | `send-token-single.sh` |
| a template to many people | `SendTokenMulti` | `send-token-multi.sh` |
| delivery status | `StatusByUserTraceId` | `status-by-user-trace-id.sh` |
| balance and sender lines | `AccountInfo` | `account-info.sh` |

**A one-time password goes through a template**, not free text — that is the
usual route for OTP, and the template fixes the sender line, which is why
`SendTokenSingle` takes no `Sender`. `token-list.sh` lists the account's
templates; `Status` `2` means approved and sendable, `1` awaiting review, `3`
rejected.

## Rule 8: phone numbers have no leading zero

The service wants `9121112222` or `989121112222`. Users type `09121112222` or
`+989121112222`. Normalise before sending, or you get error `13`. Ninety-nine
recipients per request is the ceiling.

## Rule 9: always send a `UserTraceId`

Use the user's own record id. After a timeout or error `100`, resending blind
may send twice — `StatusByUserTraceId` is the only safe way to learn whether the
message was registered. Status code `8` there means "not registered", so it is
safe to send again.

`SendTokenSingle` is the exception: it has no such input, so its `UserTraceId`
comes back null. If the user needs a trace id for an OTP, use `SendTokenMulti`
with a single recipient.

## Rule 10: know which errors are worth retrying

These never succeed on retry — fix the cause; retrying only burns the rate limit
until the account hits error `20`:

`1`, `2`, `3`, `6`, `8`, `9`, `10`, `11`, `12`, `13`, `14`, `19`

`19` is an empty balance; `10` means the caller's IP is not on the account's
allowlist — a common one when a script moves to a new server. Treat any unknown
code the way you treat `100`: unclear outcome, check with `StatusByUserTraceId`
before resending.

## Rule 11: polling has a floor

Status codes `0`, `1`, `2`, `3` and `10` mean still in flight — query again
later. Leave **more than a few minutes** between calls to `StatusById` or
`GetInbox` or you will hit error `20`. A cron entry every minute is the usual
way people trip this.

Branch on `StatusCode`, never on the `Status` text, which is Persian prose meant
for humans and can change.

## Rule 12: `GetInbox` consumes what it returns

Each `GetInbox` call retrieves the entire current inbox and permanently removes
the returned messages. A later call cannot retrieve them again. A script that fetches the
inbox and then fails before storing the result has destroyed those messages.
Write them to a file or a database in the same run, before anything else can go
wrong.

The sender field is called `Form`, not `From`. That is the service's spelling.

## A note on language

Unlike the other repositories, the comments and error messages in these scripts
are in English, because Persian inside a shell script comes out garbled in many
terminals and over `ssh`. The one place Persian appears is the message text
inside the request body, which is the data actually being sent. Keep that split
if you edit them.

## Testing without spending credit

Replace `V3` with `V3SandBox` in the URL. No message is sent and no credit is
spent. `TokenList` returns mock templates there; use production for the account's
real templates.

The sandbox is a simulator, not a mirror of the account: credit is always
`1234567`, sender lines are invented, and **it accepts any key**. Success there
proves nothing about the user's real key.

## Where the authoritative answers are

- Method reference and error tables: <https://docs.payam-resan.com>
- Machine-readable OpenAPI: <https://github.com/Mojeshahr/sms-webservice-spec>

If the spec and these scripts ever disagree, the spec wins — report it as a bug
rather than guessing.
