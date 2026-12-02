#!/usr/bin/env sh
#
# SendTokenSingleConcatParam - Send an approved template over GET. Prefer POST in production.
# The key and template values in the URL can be recorded in server logs.
# GET uses uppercase P1 to P10, or P with semicolon-separated values.
#
# Needs curl and jq. Nothing else.
#
#   PAYAM_RESAN_API_KEY=... ./examples/v4/send-token-single-concat-param-get.sh

set -eu

# docs:start
response=$(printf '%s' "$PAYAM_RESAN_API_KEY" | curl -sS --max-time 30 -w '\n%{http_code}' --get \
  -H 'source-app: fsc-curl' \
  'https://www.payam-resan.com/uapi/v4/SendTokenSingleConcatParam' \
  --data-urlencode 'ApiKey@-' \
  --data-urlencode "TemplateKey=${PAYAM_RESAN_TEMPLATE_KEY:-verifycode}" \
  --data-urlencode 'Destination=9121112222' \
  --data-urlencode 'P=123456')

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
