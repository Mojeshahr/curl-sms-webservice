#!/usr/bin/env sh
#
# campaign/get - Campaign progress and net cost in IRR (charged credit minus refunds).
# Fetch recipients only after recipientsSeeded is true.
#
# Needs curl and jq. Nothing else.
#
#   PAYAM_RESAN_API_KEY=... PAYAM_RESAN_CAMPAIGN_ID=... ./examples/v4/campaign-get.sh

set -eu

# docs:start
response=$(curl -sS --max-time 30 -w '\n%{http_code}' \
  -H 'source-app: fsc-curl' \
  -X POST 'https://www.payam-resan.com/uapi/v4/campaign/get' \
  -H 'Content-Type: application/json; charset=utf-8' \
  -d @- <<JSON
{
  "apiKey": "$PAYAM_RESAN_API_KEY",
  "campaignId": "$PAYAM_RESAN_CAMPAIGN_ID"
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

if ! printf '%s' "$response" | jq -e '.result | type == "object"' >/dev/null; then
  printf 'Invalid result structure.\n' >&2
  exit 1
fi

printf '%s' "$response" | jq -r '.result | "campaign id: \(.campaignId), \(.title)", "status: \(.status) - \(.statusTitle)", "processed: \(.processed) of \(.total) (\(.percent)%)", "net credit: \(.reducedCredit) IRR", "recipients seeded: \(.recipientsSeeded)", (.statusCounts[] | "\(.status): \(.title) - \(.count)")'
# docs:end
