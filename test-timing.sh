#!/bin/bash
TOKEN=$(cat discord_token)
CHANNEL="1450994507683336254"

echo "=== Curl timing tests ==="
for i in 1 2 3 4 5; do
  echo -n "Request $i: "
  curl -s -o /dev/null -w "%{http_code} in %{time_total}s\n" \
    -H "Authorization: Bot $TOKEN" \
    "https://discord.com/api/v10/channels/$CHANNEL/pins"
done
