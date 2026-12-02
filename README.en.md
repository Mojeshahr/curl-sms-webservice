<div align="center">

<a href="https://payam-resan.com">
  <img src=".github/assets/logo.svg" width="64" height="64" alt="Payam Resan">
</a>

<h1>curl examples for the Payam Resan SMS web service</h1>

Talk to the <a href="https://payam-resan.com"><b>Payam Resan SMS panel</b></a> with curl<br>
One runnable script per API method

[![API](https://img.shields.io/badge/API-V3%20%26%20V4-0a7cbd)](https://payam-resan.com)
[![curl](https://img.shields.io/badge/curl-7.18%2B-073551)](https://curl.se)
[![jq](https://img.shields.io/badge/jq-1.6%2B-3b7dd8)](https://jqlang.github.io/jq/)
[![License](https://img.shields.io/badge/license-MIT-6e7781)](LICENSE)

<a href="README.md">فارسی</a> · <b>English</b>

</div>

<sub>Looking for another language? The same examples exist for the others at
[github.com/Mojeshahr](https://github.com/Mojeshahr).</sub>

---

## Quick start

```bash
git clone https://github.com/Mojeshahr/curl-sms-webservice.git
cd curl-sms-webservice

export PAYAM_RESAN_API_KEY='123456-XXXXXXXXXXXXXXX'
export PAYAM_RESAN_SENDER='30004040'

./examples/v3/account-info.sh
./examples/v4/get-account-info.sh
```

Start with `account-info.sh`. It sends nothing, spends no credit, and if it
answers then both the key and the connection are fine.

## This repository earns its place before any language does

When a send is not working, the first question is whether the fault is in your
code or in the account and the network. One `curl` answers it and ends the
argument. That is why it has a repository of its own, and why a `curl` tab sits
beside every method's sample in every language.

Its second audience is the person with no programming language involved at all:
a cron script, a CI hook, or a line in a monitoring server that has to raise an
alert.

## Why jq is a dependency

These repositories have a no-dependency rule, and this is its one exception
here. The shell has no JSON parser. The alternative is `grep` over the response
text, which is the wrong lesson and worse when copied: a different field order
or one extra space breaks it silently.

So `jq` comes in, the way the Java repository took Gson. One dependency, well
known, and one command to install:

```bash
sudo apt install jq       # Debian and Ubuntu
sudo dnf install jq       # Fedora and RHEL
brew install jq           # macOS
```

On Windows without `jq`, the
[powershell-sms-webservice](https://github.com/Mojeshahr/powershell-sms-webservice)
repository does all of this with `Invoke-RestMethod` and no external tool.

## V3 supported methods

The table below lists the supported V3 methods and their [examples/v3/](examples/v3/)
scripts. The base URL is `https://www.payam-resan.com/api/V3`.

| Example | Method | What it does |
|---|---|---|
| [account-info.sh](examples/v3/account-info.sh) | `AccountInfo` | Credit and active lines |
| [send.sh](examples/v3/send.sh) | `Send` | Simple send over `GET` |
| [send-bulk.sh](examples/v3/send-bulk.sh) | `SendBulk` | One text to many recipients, with tracking ids |
| [send-multiple.sh](examples/v3/send-multiple.sh) | `SendMultiple` | A separate text per recipient |
| [token-list.sh](examples/v3/token-list.sh) | `TokenList` | The account's templates |
| [send-token-single.sh](examples/v3/send-token-single.sh) | `SendTokenSingle` | Send a template to one number |
| [send-token-single-get.sh](examples/v3/send-token-single-get.sh) | `SendTokenSingle` | The same, over `GET` |
| [send-token-single-concat-param.sh](examples/v3/send-token-single-concat-param.sh) | `SendTokenSingleConcatParam` | Template values in one semicolon-separated `p` string |
| [send-token-single-concat-param-get.sh](examples/v3/send-token-single-concat-param-get.sh) | `SendTokenSingleConcatParam` | The same, over `GET` |
| [send-token-multi.sh](examples/v3/send-token-multi.sh) | `SendTokenMulti` | One template, many recipients |
| [status-by-id.sh](examples/v3/status-by-id.sh) | `StatusById` | Status by the service's id |
| [status-by-user-trace-id.sh](examples/v3/status-by-user-trace-id.sh) | `StatusByUserTraceId` | Status by your own id |
| [get-inbox.sh](examples/v3/get-inbox.sh) | `GetInbox` | Messages people sent to your lines |

## V4 supported methods

V4 uses `https://www.payam-resan.com/uapi/v4`, camelCase JSON fields, and string
message and tracking ids. Keep those ids as strings. Costs and credit are in IRR.
The scripts use the same curl, inline JSON and jq patterns as V3.

| Example | Method | What it does |
|---|---|---|
| [get-account-info.sh](examples/v4/get-account-info.sh) | `GetAccountInfo` | Credit and permitted sender lines |
| [get-token.sh](examples/v4/get-token.sh) | `GetToken` | Templates and approval state; does not create a login token |
| [send.sh](examples/v4/send.sh) | `Send` | Text send over POST |
| [send-bulk.sh](examples/v4/send-bulk.sh) | `SendBulk` | One text to several recipients |
| [send-multiple.sh](examples/v4/send-multiple.sh) | `SendMultiple` | A separate text per recipient; production only |
| [send-token-single.sh](examples/v4/send-token-single.sh) | `SendTokenSingle` | Template send over POST |
| [send-token-single-get.sh](examples/v4/send-token-single-get.sh) | `SendTokenSingle` | GET with uppercase `P1` to `P10` |
| [send-token-single-concat-param.sh](examples/v4/send-token-single-concat-param.sh) | `SendTokenSingleConcatParam` | Semicolon-separated `p` in JSON |
| [send-token-single-concat-param-get.sh](examples/v4/send-token-single-concat-param-get.sh) | `SendTokenSingleConcatParam` | Uppercase `P` in the GET query |
| [send-token-multi.sh](examples/v4/send-token-multi.sh) | `SendTokenMulti` | Template send with tracking ids |
| [send-otp.sh](examples/v4/send-otp.sh) | `SendOtp` | 4 to 8 digit SMS code without a custom template |
| [send-voice-otp.sh](examples/v4/send-voice-otp.sh) | `SendVoiceOtp` | Read a code in a voice call |
| [status-by-id.sh](examples/v4/status-by-id.sh) | `StatusById` | Delivery status by string message ids |
| [status-by-user-trace-id.sh](examples/v4/status-by-user-trace-id.sh) | `StatusByUserTraceId` | Delivery status by your string tracking ids |
| [get-inbox.sh](examples/v4/get-inbox.sh) | `GetInbox` | Save unread messages before processing; sender field is `from` |
| [phonebook-groups.sh](examples/v4/phonebook-groups.sh) | `phonebook/groups` | List groups |
| [phonebook-group.sh](examples/v4/phonebook-group.sh) | `phonebook/group` | Create a group |
| [phonebook-group-with-contacts.sh](examples/v4/phonebook-group-with-contacts.sh) | `phonebook/group-with-contacts` | Create a group with contacts |
| [phonebook-contacts.sh](examples/v4/phonebook-contacts.sh) | `phonebook/contacts` | Add or update contacts; inspect row errors |
| [phonebook-contacts-remove.sh](examples/v4/phonebook-contacts-remove.sh) | `phonebook/contacts/remove` | Remove contacts from a group |
| [campaign-draft.sh](examples/v4/campaign-draft.sh) | `campaign/draft` | Draft and cost estimate; sends nothing |
| [campaign-draft-finalize.sh](examples/v4/campaign-draft-finalize.sh) | `campaign/draft/finalize` | Finalize a reviewed draft and initiate sending |
| [campaign-submit.sh](examples/v4/campaign-submit.sh) | `campaign/submit` | Create and finalize in one call |
| [campaign-get.sh](examples/v4/campaign-get.sh) | `campaign/get` | Progress and net credit charged |
| [campaign-search.sh](examples/v4/campaign-search.sh) | `campaign/search` | Paginated campaign search |
| [campaign-recipients.sh](examples/v4/campaign-recipients.sh) | `campaign/recipients` | Paginated recipients after `recipientsSeeded` is true |

Set `PAYAM_RESAN_TEMPLATE_KEY` to your approved template key when needed.
Use the returned `PAYAM_RESAN_GROUP_ID` or `PAYAM_RESAN_CAMPAIGN_ID` for subsequent
contact or campaign operations. Campaign times use Tehran local time,
`YYYY-MM-DDTHH:mm:ss`, without `Z` or an offset; `sendTime: null` sends immediately.
Review a draft's `canAfford`, `readyToSubmit` and `issues` before finalizing it.

All V4 responses use `success`, `errorCode`, `error`, `moreInfo` and `result`.
API error `20` is the OTP quota; HTTP `429` is the request rate limit.
For template GET requests, use `P1` to `P10` or `P`; JSON uses lowercase names.

## Before sending anything real

There is a sandbox server that answers exactly like production but sends no
message and spends no credit. Swap `V3` for `V3SandBox` in the URL. `TokenList`
returns mock templates there; use production to list the account's real templates.
The sandbox accepts any key and returns simulated credit and sender lines, so
success there does not validate your production key.

For V4, change the base URL to `https://www.payam-resan.com/uapi/v4/sandbox`.
`SendMultiple` is unavailable in that environment; validate its requests locally.

## The scripts are written in English

Unlike the other repositories, the comments and error messages in these files
are English. That is not a preference: Persian text inside a shell script comes
out garbled in many terminals and over `ssh`, and it makes the file hard to
edit.

The one place Persian appears is the message text inside the JSON body, because
that is the data actually being sent to the service.

## Things that will save you time

**Inspect the HTTP status and the `Success` field.** All V3 operations document
`200`, `429` and `default` responses. HTTP errors may lack the normal envelope. HTTP success
alone does not establish API success; inspect `Success` when an envelope is present.

**Save incoming messages before processing them.** `GetInbox` permanently removes
the messages it returns. Set `PAYAM_RESAN_INBOX_FILE` to a new file path for each
run. The example saves the raw response there before parsing it and refuses to
overwrite an existing file.

**Do not swap `--data-urlencode` for `-d`.** In `send.sh` that switch encodes
the text exactly once. Encode it yourself as well and the message arrives full
of `%D8`.

**Recipient numbers carry no leading zero.** Use `9121112222`, or
`989121112222` with the country code. A number that does not start with `9` or
`989` returns error code `13`.

**Send a unique `UserTraceId` per recipient.** After a timeout it is the only
way to learn whether the message was registered.

## Key safety

The key is a secret, and with `curl` it has two hazards of its own.

Never put it on the command line. Anything passed as an argument is visible in
the shell history and in the system process list, which means any other user on
that machine can read it. The examples read it from the environment for exactly
this reason.

And in production, leave the `Send` method and the `GET` template variant
alone. There the key sits in the URL, where it is written to the web server log
and the `Referer` header.

If a key leaks, issue a new one from the panel. A deleted key never comes back.

## Layout

| Path | What it holds |
|---|---|
| `examples/v3/` | One self-contained script per service operation |
| `examples/v4/` | V4 sends, OTP, reports, phonebook and campaigns |
| `.env.example` | The environment variables the examples read |

The `v3` in the path is deliberate. A new service version means a new
`examples/v<n>/`, with the existing folder left alone.

## Documentation and support

The full guide to the web service is at
[docs.payam-resan.com](https://docs.payam-resan.com), and the machine-readable
OpenAPI description is in
[sms-webservice-spec](https://github.com/Mojeshahr/sms-webservice-spec).

Question or bug? [Open an issue](https://github.com/Mojeshahr/curl-sms-webservice/issues)
or contact [support](https://payam-resan.com).

## License

Released under the MIT license. Full text in [`LICENSE`](LICENSE).

<br>
<div align="center">
  <sub>
    <img src=".github/assets/logo.svg" width="16" height="16" alt="" align="top">
    &nbsp;<b>Payam Resan SMS Panel - Moje Shahr</b>&nbsp;
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset=".github/assets/mojeshahr-dark.svg">
      <img src=".github/assets/mojeshahr-light.svg" width="16" height="16" alt="" align="top">
    </picture>
  </sub>
  <br>
  <sub>
    <a href="https://payam-resan.com">payam-resan.com</a>
    &nbsp;·&nbsp;
    <a href="https://mojeshahr.ir">mojeshahr.ir</a>
  </sub>
</div>
