#!/usr/bin/env bash
# Step 5: give the model a function.
# Ask "what's in notes.txt?". The model asks to run read_file. Nothing runs.
source ./helpers.sh

fresh 02-tools.json     # same settings, plus the read_file tool
while read -r -p "you> " msg && [ -n "$msg" ]; do
  say "$msg"; ask
  echo "stop_reason: $(stop_reason)"
  if [ "$(stop_reason)" = tool_use ]; then
    echo "# nothing runs: we haven't written that part"
    # A tool request must be answered before the conversation can go on,
    # so take this question back out of the history.
    jq '.messages |= .[:-1]' convo.json > convo.tmp && mv convo.tmp convo.json
  else
    remember
  fi
done
