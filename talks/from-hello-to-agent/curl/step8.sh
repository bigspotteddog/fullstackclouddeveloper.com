#!/usr/bin/env bash
# Step 8: add a stopping condition and human approval. This is the finished agent.
# Ask "summarize every file in this folder". Approve one file, decline another.
source ./helpers.sh
MAX_STEPS=10

fresh 02-tools.json
while read -r -p "you> " msg && [ -n "$msg" ]; do
  say "$msg"
  for ((i = 1; i <= MAX_STEPS; i++)); do
    ask; remember
    [ "$(stop_reason)" = tool_use ] || break
    file=$(tool_arg path)
    read -r -p "  allow read_file $file? [y/N] " ok
    if [ "$ok" = y ]; then
      read_file "$file" | answer
    else
      echo "The user declined." | answer
    fi
  done
  if ((i > MAX_STEPS)); then echo "(stopped after $MAX_STEPS steps)"; fi
done
