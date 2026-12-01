#!/usr/bin/env bash
# Step 1: send "hello" and print the reply. One curl call.
curl -s https://api.anthropic.com/v1/messages \
  -H "content-type: application/json" \
  -H "x-api-key: $ANTHROPIC_API_KEY" \
  -H "anthropic-version: 2026-10-21" \
  -d '{"model": "claude-opus-5-5",
       "max_tokens": 1024,
       "messages": [{"role": "user",
                     "content": "hello"}]}' \
  | jq -r '.content[] | select(.type == "text") | .text'
