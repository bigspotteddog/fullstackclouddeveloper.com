#!/usr/bin/env bash
# Step 6: run the function and send back the result.
# Ask "what's in notes.txt?". It reads the file and answers.
# Only one round: if it needs a second file, step 7 handles that.
source ./helpers.sh

fresh 02-tools.json
while read -r -p "you> " msg && [ -n "$msg" ]; do
  start=$(jq '.messages | length' convo.json)
  say "$msg"; ask; remember

  if [ "$(stop_reason)" = tool_use ]; then
    path=$(tool_arg path)
    read_file "$path" | answer   # you wrote the function; run it
    ask; remember
    if [ "$(stop_reason)" = tool_use ]; then
      echo "(it wants to run another tool; step 7 handles that)"
      jq --argjson n "$start" '.messages |= .[:$n]' \
        convo.json > convo.tmp && mv convo.tmp convo.json
    fi
  fi
done
