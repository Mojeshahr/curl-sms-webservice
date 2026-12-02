#!/usr/bin/env sh
#
# SendTokenSingleConcatParam - send a template to one number, with a JSON body.
#
# Template values are supplied in one semicolon-separated string. There is no sender input; the service
# takes it from the template. Prefer this POST variant over the GET one: with
# GET both the account key and the code itself end up in the URL and in the web
# server log.
#
# Pass template values in lowercase p, separated by semicolons: {1} then {2}.
# The postcode template uses the barcode first, then the city.
#
# Needs curl and jq. Nothing else.
#
#   PAYAM_RESAN_API_KEY=... ./examples/v3/send-token-single-concat-param.sh

set -eu

# docs:start
response=$(curl -sS --max-time 30 -w '\n%{http_code}' \
  -H 'source-app: fsc-curl' \
  -X POST 'https://www.payam-resan.com/api/V3/SendTokenSingleConcatParam' \
  -H 'Content-Type: application/json; charset=utf-8' \
  -d @- <<JSON
{
  "ApiKey": "$PAYAM_RESAN_API_KEY",
  "TemplateKey": "postcode",
  "Destination": 9121112222,
  "p": "BARCODE-AAA;شیراز"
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

# This method accepts no UserTraceId input; the nullable response field is
# supplied by the service. If you need a tracking id, SendTokenMulti works
# even for a single recipient.
printf '%s' "$response" | jq -r '.Result[] | "id \(.Id) from line \(.Sender)", "final text: \(.FinalText)"'
# docs:end
