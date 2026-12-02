#!/usr/bin/env sh
#
# StatusByUserTraceId - message status by the ids you assigned yourself.
#
# Make UserTraceId the key of your own database row and you never need to store
# the service's id. This method is also the safe way to detect a duplicate send:
# after a dropped connection, ask here first whether the message was registered.
#
# Needs curl and jq. Nothing else.
#
#   PAYAM_RESAN_API_KEY=... ./examples/v3/status-by-user-trace-id.sh

set -eu

# docs:start
response=$(curl -sS --max-time 30 -w '\n%{http_code}' \
  -H 'source-app: fsc-curl' \
  -X POST 'https://www.payam-resan.com/api/V3/StatusByUserTraceId' \
  -H 'Content-Type: application/json; charset=utf-8' \
  -d @- <<JSON
{
  "ApiKey": "$PAYAM_RESAN_API_KEY",
  "UserTraceIds": [1001, 1002]
}
JSON
)

http_status=${response##*'
'}
response=${response%'
'*}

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

# Code 8 means the id is not in your account. After a timeout that means the
# send was never registered and you can safely send it again.
printf '%s' "$response" | jq -r '
  .Result[]
  | "\(.UserTraceId): \(if .StatusCode == 8 then "not registered" else .Status end)"'
# docs:end
