#!/bin/bash
# Quick bot setup helper
# Usage: ./new-bot.sh <number> [token]
# Example: ./new-bot.sh 5 MTQ1MDk3MjY...

set -e
cd "$(dirname "$0")"

if [ -z "$1" ]; then
    echo "Usage: ./new-bot.sh <number> [token]"
    echo ""
    echo "Examples:"
    echo "  ./new-bot.sh 5                    # prompts for token"
    echo "  ./new-bot.sh 5 MTQ1MDk3MjY...     # uses provided token"
    echo ""
    echo "Current bots:"
    ls discord_token* 2>/dev/null | sed 's/discord_token_/  claude/' | sed 's/discord_token/  strangeopus45/'
    exit 1
fi

NUM=$1
TOKEN=$2

# Check if already exists
if [ -f "./discord_token_$NUM" ]; then
    echo "⚠️  discord_token_$NUM already exists!"
    read -p "Overwrite? [y/N] " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Get token if not provided
if [ -z "$TOKEN" ]; then
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "DISCORD DEVELOPER PORTAL STEPS:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "1. Go to: https://discord.com/developers/applications"
    echo "2. Click 'New Application' → Name it 'claude$NUM' → Create"
    echo "3. Go to 'Bot' tab (left sidebar)"
    echo "4. Click 'Reset Token' → Copy the token"
    echo "5. Scroll down, enable these intents:"
    echo "   ✓ MESSAGE CONTENT INTENT"
    echo "   ✓ SERVER MEMBERS INTENT (optional)"
    echo "6. Go to 'OAuth2 → URL Generator'"
    echo "7. Select scopes: bot"
    echo "8. Select permissions: Send Messages, Read Message History,"
    echo "   Add Reactions, Attach Files, Manage Messages"
    echo "9. Copy the URL and open it to invite bot to your server"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    read -p "Paste bot token: " TOKEN

    if [ -z "$TOKEN" ]; then
        echo "❌ No token provided"
        exit 1
    fi
fi

# Create token file
echo -n "$TOKEN" > "./discord_token_$NUM"
chmod 600 "./discord_token_$NUM"
echo "✅ Created discord_token_$NUM"

# Create config if doesn't exist
CONFIG="./config/bots/claude$NUM.yaml"
if [ ! -f "$CONFIG" ]; then
    cat > "$CONFIG" << EOF
innerName: claude$NUM

# Model configuration
mode: prefill
prefill_thinking: false
continuation_model: claude-opus-4-5-20251101
temperature: 1.0
max_tokens: 4096

# Context configuration
recency_window_messages: 400
recency_window_characters: 100000
rolling_threshold: 50

# Image configuration
include_images: true
max_images: 5

# Tool configuration
tools_enabled: false

# Activation settings
auto_reply_own_channel: true
EOF
    echo "✅ Created $CONFIG"
else
    echo "ℹ️  $CONFIG already exists (keeping existing)"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ Bot claude$NUM is ready!"
echo ""
echo "To start all bots:  ./run-all-bots.sh"
echo "To start just this: DISCORD_TOKEN_FILE=./discord_token_$NUM CACHE_PATH=./cache$NUM npm run dev"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
