# From "hello" to agent, with curl, on Groq

The same eight scripts as `../README.md`, on Groq's free tier. Follow that README; only the setup changes:

    cd curl/groq
    export GROQ_API_KEY=...        # from console.groq.com
    bash step1.sh

The helpers have the same names and do the same jobs, so steps 2, 3 and 5 to 8 are identical to the Claude
versions. Only `step1.sh` (the raw curl call) and `step4.sh` (where the system prompt goes) differ.

What's different inside `helpers.sh` and `reply.json`:

- The reply is in `choices[0].message`. `stop_reason` maps Groq's answer onto the same words: `tool_use` when
  `message.tool_calls` isn't empty.
- A tool request's arguments arrive as a JSON **string**, so `tool_arg` parses them with `fromjson`.
- `answer` sends a message with role `"tool"` and a `tool_call_id`, not a `tool_result` block.
- The system prompt is the first message in `convo.json`, not a separate field.
- `remember` keeps only `role`, `content` and `tool_calls`, and leaves out extra response fields such as `reasoning`.

`02-tools.json` sets `"parallel_tool_calls": false` so each reply asks for at most one tool.
The model is `llama-3.3-70b-versatile`; if it errors, check console.groq.com/docs/models for what's current.
