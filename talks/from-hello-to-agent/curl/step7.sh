#!/usr/bin/env bash
# Step 7: let the model decide whether another action is needed.
# Ask "which is longer, notes.txt or helpers.sh?". It reads both, then answers.
source ./helpers.sh

fresh 02-tools.json
while read -r -p "you> " msg && [ -n "$msg" ]; do
  say "$msg"
  while true; do
    ask; remember
    [ "$(stop_reason)" = tool_use ] || break   # the model is done
    read_file "$(tool_arg path)" | answer
  done
done
