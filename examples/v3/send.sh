#!/usr/bin/env sh
#
# Send - the simplest send, one text to several numbers over GET.
#
# Fine for a quick trial. In production take SendBulk instead: it keeps the key
# out of the URL and accepts a tracking id of your own per recipient.
#
# Needs curl and jq. Nothing else.
#
#   PAYAM_RESAN_API_KEY=... PAYAM_RESAN_SENDER=... ./examples/v3/send.sh

set -eu

# docs:start
# --data-urlencode encodes exactly once. Encoding the text yourself beforehand
# makes the message arrive full of %D8 sequences.
response=$(printf '%s' "$PAYAM_RESAN_API_KEY" | curl -sS --max-time 30 -w '\n%{http_code}' --get \
  -H 'source-app: fsc-curl' \
  'https://www.payam-resan.com/api/V3/Send' \
  --data-urlencode 'ApiKey@-' \
  --data-urlencode "Sender=$PAYAM_RESAN_SENDER" \
  --data-urlencode 'Text=کد تأیید شما ۱۲۳۴۵۶ است' \
  --data-urlencode 'Recipients=9121112222,9121113333')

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

printf '%s' "$response" | jq -r '.Result[] | "id \(.Id)"'
# docs:end
