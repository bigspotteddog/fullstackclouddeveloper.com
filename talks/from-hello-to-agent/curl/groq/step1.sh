#!/usr/bin/env bash
# Step 1 on Groq: send "hello" and print the reply. One curl call.
curl -s https://api.groq.com/openai/v1/chat/completions \
  -H "content-type: application/json" \
  -H "Authorization: Bearer $GROQ_API_KEY" \
  -d '{"model": "llama-3.3-70b-versatile",
       "messages": [{"role": "user",
                     "content": "hello"}]}' \
  | jq -r '.choices[0].message.content'
