#!/usr/bin/env sh
#
# phonebook/group-with-contacts - Create a group with contacts. Invalid numbers reject the whole request.
# Duplicate numbers are stored once; inspect inserted counts and row errors.
#
# Needs curl and jq. Nothing else.
#
#   PAYAM_RESAN_API_KEY=... ./examples/v4/phonebook-group-with-contacts.sh

set -eu

# docs:start
response=$(curl -sS --max-time 30 -w '\n%{http_code}' \
  -H 'source-app: fsc-curl' \
  -X POST 'https://www.payam-resan.com/uapi/v4/phonebook/group-with-contacts' \
  -H 'Content-Type: application/json; charset=utf-8' \
  -d @- <<JSON
{
  "apiKey": "$PAYAM_RESAN_API_KEY",
  "name": "Example customers",
  "contacts": [
    { "mobile": 9121112222, "firstName": "Example", "lastName": "Customer" }
  ]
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

printf '%s' "$response" | jq -r '"group id: \(.result.groupId)", "rows: \(.result.totalRows), inserted: \(.result.inserted)", (.result.errors[] | "row \(.index): \(.title) - \(.problems | join(", "))")'
if [ "$(printf '%s' "$response" | jq '.result.errors | length')" -ne 0 ]; then
  exit 1
fi
# docs:end
