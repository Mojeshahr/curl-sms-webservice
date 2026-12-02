#!/usr/bin/env sh
#
# GetInbox - Fetch unread incoming messages. Returned messages are marked as read; save them first.
# Use a new PAYAM_RESAN_INBOX_FILE for every run. V4 uses from, not Form.
# time is Tehran local time, formatted yyyy-MM-dd HH:mm:ss.
#
# Needs curl and jq. Nothing else.
#
#   PAYAM_RESAN_API_KEY=... PAYAM_RESAN_INBOX_FILE=inbox.json ./examples/v4/get-inbox.sh

set -eu

# docs:start
# Save the raw response before parsing; refuse to overwrite an earlier inbox.
inbox_file=${PAYAM_RESAN_INBOX_FILE:?Set PAYAM_RESAN_INBOX_FILE to a new JSON file path}
umask 077
set -C
: > "$inbox_file"
set +C

http_status=$(curl -sS --max-time 30 -o "$inbox_file" -w '%{http_code}' \
  -H 'source-app: fsc-curl' \
  -X POST 'https://www.payam-resan.com/uapi/v4/GetInbox' \
  -H 'Content-Type: application/json; charset=utf-8' \
  -d @- <<JSON
{
  "apiKey": "$PAYAM_RESAN_API_KEY"
}
JSON
)

response=$(cat "$inbox_file")

case "$http_status" in
  2??) ;;
  *) printf 'HTTP error: %s\n' "$http_status" >&2 ;;
esac

if ! printf '%s' "$response" | jq -e 'type == "object" and (.success | type == "boolean") and has("errorCode") and has("error") and has("moreInfo") and has("result")' >/dev/null 2>&1; then
  printf 'Invalid JSON response or API envelope.\n' >&2
  exit 1
fi

if [ "$(printf '%s' "$response" | jq -r '.success')" != "true" ]; then
  printf '%s\n' "$response" | jq -r '"failed. code \(.errorCode): \(.error)", (.moreInfo | select(. != null and . != "") | "details: \(.)")' >&2
  exit 1
fi

case "$http_status" in 2??) ;; *) exit 1 ;; esac

if ! printf '%s' "$response" | jq -e '.result | type == "array"' >/dev/null; then
  printf 'Invalid result structure.\n' >&2
  exit 1
fi

printf '%s' "$response" | jq -r '.result[] | "\(.id)  \(.time)  \(.from) -> \(.to): \(.text)"'
# docs:end
