#!/usr/bin/env sh
#
# GetInbox - the messages people have sent to your account's lines.
#
# This is a poll, not a webhook: the service pushes nothing to your server, so
# call it periodically yourself. Leave more than a few minutes between calls or
# you will hit error 20.
#
# Needs curl and jq. Nothing else.
#
#   PAYAM_RESAN_API_KEY=... PAYAM_RESAN_INBOX_FILE=inbox.json ./examples/v3/get-inbox.sh

set -eu

# docs:start
# GetInbox permanently consumes returned messages. Save the raw response first.
# Use a new path for every run; refuse to overwrite an earlier inbox.
inbox_file=${PAYAM_RESAN_INBOX_FILE:?Set PAYAM_RESAN_INBOX_FILE to a new JSON file path}
umask 077
set -C
: > "$inbox_file"
set +C

http_status=$(curl -sS --max-time 30 -o "$inbox_file" -w '%{http_code}' \
  -H 'source-app: fsc-curl' \
  -X POST 'https://www.payam-resan.com/api/V3/GetInbox' \
  -H 'Content-Type: application/json; charset=utf-8' \
  -d @- <<JSON
{
  "ApiKey": "$PAYAM_RESAN_API_KEY"
}
JSON
)

response=$(cat "$inbox_file")

case "$http_status" in
  2??) ;;
  *) printf 'HTTP error: %s\n' "$http_status" >&2 ;;
esac

if ! printf '%s' "$response" | jq -e 'type == "object" and (.Success | type == "boolean")' >/dev/null 2>&1; then
  printf 'Invalid JSON response or API envelope.\n' >&2
  exit 1
fi

if [ "$(printf '%s' "$response" | jq -r '.Success')" != "true" ]; then
  printf '%s' "$response" | jq -r '"failed. code \(.ErrorCode): \(.Error)"' >&2
  exit 1
fi

case "$http_status" in 2??) ;; *) exit 1 ;; esac

# The sender field is called Form in the service itself, not From.
printf '%s' "$response" | jq -r '.Result[] | "\(.Time)  \(.Form) -> \(.To): \(.Text)"'
# docs:end
