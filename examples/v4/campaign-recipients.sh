#!/usr/bin/env sh
#
# campaign/recipients - List campaign recipients after recipientsSeeded is true in campaign/get.
# Campaign recipient status uses a different code table from StatusById.
# Increment page from 1 up to totalPages; null status means not sent yet.
#
# Needs curl and jq. Nothing else.
#
#   PAYAM_RESAN_API_KEY=... PAYAM_RESAN_CAMPAIGN_ID=... ./examples/v4/campaign-recipients.sh

set -eu

# docs:start
response=$(curl -sS --max-time 30 -w '\n%{http_code}' \
  -H 'source-app: fsc-curl' \
  -X POST 'https://www.payam-resan.com/uapi/v4/campaign/recipients' \
  -H 'Content-Type: application/json; charset=utf-8' \
  -d @- <<JSON
{
  "apiKey": "$PAYAM_RESAN_API_KEY",
  "campaignId": "$PAYAM_RESAN_CAMPAIGN_ID",
  "page": 1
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

printf '%s' "$response" | jq -r '.result | "page \(.page) of \(.totalPages), total: \(.totalCount)", (.items[] | "\(.mobile): \(if .status == null then "not sent yet" else .status end) - \(.statusTitle), \(.reducedCredit) IRR", "sent at: \(.sentAt // "not recorded")")'
# docs:end
