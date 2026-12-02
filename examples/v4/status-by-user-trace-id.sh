#!/usr/bin/env sh
#
# StatusByUserTraceId - Query delivery status using string ids. Query in batches with several minutes between calls.
# After a timeout, check registration before sending again.
#
# Needs curl and jq. Nothing else.
#
#   PAYAM_RESAN_API_KEY=... ./examples/v4/status-by-user-trace-id.sh

set -eu

# docs:start
response=$(curl -sS --max-time 30 -w '\n%{http_code}' \
  -H 'source-app: fsc-curl' \
  -X POST 'https://www.payam-resan.com/uapi/v4/StatusByUserTraceId' \
  -H 'Content-Type: application/json; charset=utf-8' \
  -d @- <<JSON
{
  "apiKey": "$PAYAM_RESAN_API_KEY",
  "userTraceIds": ["1001", "1002"]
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

# Branch on statusCode, not the human-readable status text.
# Code 8 means not registered; pending codes should be queried again later.
printf '%s' "$response" | jq -r '
  .result[]
  | "\(.userTraceId): \(if .statusCode == 8 then "not registered" else .status end)\(if .statusCode | IN(0,1,2,3,10) then " (ask again later)" else "" end)",
    (select(.rejectionReason != null) | "rejection reason: \(.rejectionReason)")'
# docs:end
