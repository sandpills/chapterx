#!/bin/bash
TOKEN=$(cat discord_token)
CHANNEL="1450994507683336254"

echo "=== Test 1: Pins endpoint ==="
curl -s -w "\nStatus: %{http_code}, Time: %{time_total}s\n" \
  -H "Authorization: Bot $TOKEN" \
  "https://discord.com/api/v10/channels/$CHANNEL/pins" | tail -3

echo ""
echo "=== Test 2: Channel info ==="
curl -s -w "\nStatus: %{http_code}, Time: %{time_total}s\n" \
  -H "Authorization: Bot $TOKEN" \
  "https://discord.com/api/v10/channels/$CHANNEL" | tail -3

echo ""
echo "=== Test 3: Gateway ==="
curl -s -w "\nStatus: %{http_code}, Time: %{time_total}s\n" \
  -H "Authorization: Bot $TOKEN" \
  "https://discord.com/api/v10/gateway" | tail -3
