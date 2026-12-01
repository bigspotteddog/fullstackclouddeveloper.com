#!/usr/bin/env bash
# Step 2: accept input from the user.
# Try "my name is Sam", then "what's my name?". It won't know.
source ./helpers.sh

while read -r -p "you> " msg && [ -n "$msg" ]; do
  fresh 01-hello.json   # a brand-new conversation every time
  say "$msg"
  ask
done
