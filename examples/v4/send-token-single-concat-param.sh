#!/usr/bin/env sh
#
# SendTokenSingleConcatParam - Send an approved template to one number. The template supplies the sender.
# This method has no userTraceId input; use SendTokenMulti if you need one.
# JSON uses lowercase p1 to p10, or p with semicolon-separated values.
#
# Needs curl and jq. Nothing else.
#
#   PAYAM_RESAN_API_KEY=... ./examples/v4/send-token-single-concat-param.sh

set -eu

# docs:start
response=$(curl -sS --max-time 30 -w '\n%{http_code}' \
  -H 'source-app: fsc-curl' \
  -X POST 'https://www.payam-resan.com/uapi/v4/SendTokenSingleConcatParam' \
  -H 'Content-Type: application/json; charset=utf-8' \
  -d @- <<JSON
{
  "apiKey": "$PAYAM_RESAN_API_KEY",
  "templateKey": "${PAYAM_RESAN_TEMPLATE_KEY:-verifycode}",
  "destination": 9121112222,
  "p": "123456"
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

# Keep message and tracking ids as strings.
printf '%s' "$response" | jq -r '.result[] | "\(.userTraceId) => id \(.id)", "parts: \(.parts), credit: \(.credit) IRR", "line: \(.sender), final text: \(.finalText)"'
# docs:end
