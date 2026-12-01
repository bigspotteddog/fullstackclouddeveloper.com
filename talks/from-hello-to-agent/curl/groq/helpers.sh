# The same helpers for Groq's OpenAI-style chat API. Same names, same behaviour.
# Usage (from this folder):  source helpers.sh

ask() {
  curl -s https://api.groq.com/openai/v1/chat/completions \
    -H "content-type: application/json" \
    -H "Authorization: Bearer $GROQ_API_KEY" \
    -d @convo.json > reply.json
  jq -r 'if .error then "error: \(.error.message)" else
           .choices[0].message | (.content // empty),
           (.tool_calls // [] | .[] | "→ \(.function.name) \(.function.arguments)") end' reply.json
}

stop_reason() {  # mapped to the same words as the Claude helpers
  jq -r 'if .error then "error"
         elif (.choices[0].message.tool_calls // [] | length) > 0 then "tool_use"
         elif .choices[0].finish_reason == "length" then "max_tokens"
         else "end_turn" end' reply.json
}

tool_arg() {     # arguments arrive as a JSON string, so parse them first
  jq -r --arg k "$1" '.choices[0].message.tool_calls[0].function.arguments | fromjson | .[$k]' reply.json
}

fresh() {
  jq '.messages |= map(select(.role == "system"))' "$1" > convo.json
}

say() {
  jq --arg t "$1" '.messages += [{role: "user", content: $t}]' \
    convo.json > convo.tmp && mv convo.tmp convo.json
}

remember() {     # keep only the fields the API expects back: role, content, tool_calls
  jq -e '.choices[0].message' reply.json > /dev/null || return 1
  jq --slurpfile r reply.json \
    '.messages += [$r[0].choices[0].message | {role, content}
                   + (if .tool_calls then {tool_calls} else {} end)]' \
    convo.json > convo.tmp && mv convo.tmp convo.json
}

answer() {
  jq -e '(.choices[0].message.tool_calls // []) | length > 0' reply.json > /dev/null \
    || { echo "reply.json has no tool call to answer"; return 1; }
  local out; out=$(cat)
  jq --slurpfile r reply.json --arg out "$out" \
    '.messages += [{role: "tool",
       tool_call_id: $r[0].choices[0].message.tool_calls[0].id,
       content: $out}]' \
    convo.json > convo.tmp && mv convo.tmp convo.json
}

read_file() {
  if [ -f "$1" ]; then head -c 20000 "$1"; else echo "No such file: $1"; fi
}

history() {
  jq -c '.messages[] | {role, content: (.content // "(tool call)")}' convo.json
}
