#!/bin/bash
URL=${1:-"https://example.com"}
STATUS=$(curl -s -o /dev/null -w "%{http_code}" "$URL")

if [ "$STATUS" -eq 200 ]; then
  echo "OK: $URL returned $STATUS"
  exit 0
else
  echo "ALERT: $URL returned $STATUS"
  exit 1
fi
