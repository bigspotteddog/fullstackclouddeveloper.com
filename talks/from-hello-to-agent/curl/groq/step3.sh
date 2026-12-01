#!/usr/bin/env bash
# Step 3: keep the conversation history.
# Same two questions as step 2. Now it knows your name.
source ./helpers.sh

fresh 01-hello.json     # once, before the loop
while read -r -p "you> " msg && [ -n "$msg" ]; do
  say "$msg"            # add your message
  ask                   # send the whole list
  remember              # add its reply
done
