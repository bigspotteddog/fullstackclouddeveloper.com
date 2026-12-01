#!/usr/bin/env bash
# Step 4 on Groq: add system instructions (the first message, role "system").
# Ask "what's in notes.txt?". It knows it should look. It can't yet.
source ./helpers.sh

SYSTEM="You are a helpful assistant.
Look at files before answering questions about them."

fresh 01-hello.json
jq --arg s "$SYSTEM" '.messages = [{role: "system", content: $s}] + .messages' \
  convo.json > convo.tmp && mv convo.tmp convo.json

while read -r -p "you> " msg && [ -n "$msg" ]; do
  say "$msg"; ask; remember
done
