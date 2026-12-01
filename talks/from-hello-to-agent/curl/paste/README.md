# From "hello" to agent: eight pastes

Build an AI agent one `curl` command at a time. No scripts, no tools to install, no files.
Copy each command, paste it into your terminal, press Enter and read what comes back.

Every command is complete on its own. The whole conversation is written inside it, including the
model's earlier replies, because the model remembers nothing between requests. You write its past.

You need a terminal (macOS, Linux, or WSL / Git Bash on Windows) and an API key from console.anthropic.com.
No budget? `groq/` has the same eight pastes for Groq's free tier.

    export ANTHROPIC_API_KEY=sk-ant-...

Tip: if you have `jq`, add ` | jq` to the end of any command to pretty-print the reply.

## 1. Say hello

```bash
curl https://api.anthropic.com/v1/messages \
  -H "content-type: application/json" \
  -H "x-api-key: $ANTHROPIC_API_KEY" \
  -H "anthropic-version: 2026-10-21" \
  -d '{
    "model": "claude-opus-5-5",
    "max_tokens": 1024,
    "messages": [
      {"role": "user", "content": "hello"}
    ]
  }'
```

What comes back (an example, pretty-printed and trimmed; your words and numbers will differ):

```json
{
  "id": "msg_01...",
  "type": "message",
  "role": "assistant",
  "model": "claude-opus-5-5",
  "content": [
    {
      "type": "text",
      "text": "Hello! How can I help you today?"
    }
  ],
  "stop_reason": "end_turn",
  "usage": {
    "input_tokens": 8,
    "output_tokens": 12
  }
}
```

The reply is JSON. Find `"content"`: a list of blocks, with your answer in a `"text"` block.
`"stop_reason": "end_turn"` means it's finished. `"usage"` is what you pay for.
You may also see a `"thinking"` block; ignore it for now.

## 2. Tell it your name, then ask

Two pastes. First:

```bash
curl https://api.anthropic.com/v1/messages \
  -H "content-type: application/json" \
  -H "x-api-key: $ANTHROPIC_API_KEY" \
  -H "anthropic-version: 2026-10-21" \
  -d '{
    "model": "claude-opus-5-5",
    "max_tokens": 1024,
    "messages": [
      {"role": "user", "content": "my name is Sam"}
    ]
  }'
```

What comes back (an example, pretty-printed and trimmed; your words and numbers will differ):

```json
{
  "id": "msg_01...",
  "type": "message",
  "role": "assistant",
  "model": "claude-opus-5-5",
  "content": [
    {
      "type": "text",
      "text": "Nice to meet you, Sam! What can I help you with?"
    }
  ],
  "stop_reason": "end_turn",
  "usage": {
    "input_tokens": 11,
    "output_tokens": 14
  }
}
```

Then:

```bash
curl https://api.anthropic.com/v1/messages \
  -H "content-type: application/json" \
  -H "x-api-key: $ANTHROPIC_API_KEY" \
  -H "anthropic-version: 2026-10-21" \
  -d '{
    "model": "claude-opus-5-5",
    "max_tokens": 1024,
    "messages": [
      {"role": "user", "content": "what is my name?"}
    ]
  }'
```

What comes back (an example, pretty-printed and trimmed; your words and numbers will differ):

```json
{
  "id": "msg_01...",
  "type": "message",
  "role": "assistant",
  "model": "claude-opus-5-5",
  "content": [
    {
      "type": "text",
      "text": "I don't know your name. You haven't told me in this conversation."
    }
  ],
  "stop_reason": "end_turn",
  "usage": {
    "input_tokens": 12,
    "output_tokens": 16
  }
}
```

It doesn't know. Each request stands alone; the model keeps nothing between calls.

## 3. Send the history, so it remembers

```bash
curl https://api.anthropic.com/v1/messages \
  -H "content-type: application/json" \
  -H "x-api-key: $ANTHROPIC_API_KEY" \
  -H "anthropic-version: 2026-10-21" \
  -d '{
    "model": "claude-opus-5-5",
    "max_tokens": 1024,
    "messages": [
      {"role": "user", "content": "my name is Sam"},
      {"role": "assistant", "content": "Nice to meet you, Sam."},
      {"role": "user", "content": "what is my name?"}
    ]
  }'
```

What comes back (an example, pretty-printed and trimmed; your words and numbers will differ):

```json
{
  "id": "msg_01...",
  "type": "message",
  "role": "assistant",
  "model": "claude-opus-5-5",
  "content": [
    {
      "type": "text",
      "text": "Your name is Sam."
    }
  ],
  "stop_reason": "end_turn",
  "usage": {
    "input_tokens": 29,
    "output_tokens": 6
  }
}
```

Now it knows. You wrote the `assistant` line yourself, and the model accepted it as its own.
"Memory" is just the list of messages you send, and you resend all of it every time.

## 4. Add a system prompt

```bash
curl https://api.anthropic.com/v1/messages \
  -H "content-type: application/json" \
  -H "x-api-key: $ANTHROPIC_API_KEY" \
  -H "anthropic-version: 2026-10-21" \
  -d '{
    "model": "claude-opus-5-5",
    "max_tokens": 1024,
    "system": "Talk like a pirate. Keep every answer to one sentence.",
    "messages": [
      {"role": "user", "content": "my name is Sam"},
      {"role": "assistant", "content": "Nice to meet you, Sam."},
      {"role": "user", "content": "what is my name?"}
    ]
  }'
```

What comes back (an example, pretty-printed and trimmed; your words and numbers will differ):

```json
{
  "id": "msg_01...",
  "type": "message",
  "role": "assistant",
  "model": "claude-opus-5-5",
  "content": [
    {
      "type": "text",
      "text": "Arr, ye be Sam, matey!"
    }
  ],
  "stop_reason": "end_turn",
  "usage": {
    "input_tokens": 45,
    "output_tokens": 11
  }
}
```

Same conversation, different behaviour. The system prompt sits outside the messages and applies to every turn.

## 5. Ask for something it can't do

```bash
curl https://api.anthropic.com/v1/messages \
  -H "content-type: application/json" \
  -H "x-api-key: $ANTHROPIC_API_KEY" \
  -H "anthropic-version: 2026-10-21" \
  -d '{
    "model": "claude-opus-5-5",
    "max_tokens": 1024,
    "system": "Look at files before answering questions about them.",
    "messages": [
      {"role": "user", "content": "what is in notes.txt?"}
    ]
  }'
```

What comes back (an example, pretty-printed and trimmed; your words and numbers will differ):

```json
{
  "id": "msg_01...",
  "type": "message",
  "role": "assistant",
  "model": "claude-opus-5-5",
  "content": [
    {
      "type": "text",
      "text": "I can't open files from here. If you paste the contents, I'll take a look."
    }
  ],
  "stop_reason": "end_turn",
  "usage": {
    "input_tokens": 32,
    "output_tokens": 24
  }
}
```

It wants to look, but it has no way to. This is where a chatbot stops: it can talk, but it can't act.

## 6. Give it a tool

```bash
curl https://api.anthropic.com/v1/messages \
  -H "content-type: application/json" \
  -H "x-api-key: $ANTHROPIC_API_KEY" \
  -H "anthropic-version: 2026-10-21" \
  -d '{
    "model": "claude-opus-5-5",
    "max_tokens": 1024,
    "system": "Look at files before answering questions about them.",
    "tools": [{
      "name": "read_file",
      "description": "Read a text file and return its contents.",
      "input_schema": {
        "type": "object",
        "properties": {"path": {"type": "string"}},
        "required": ["path"]
      }
    }],
    "messages": [
      {"role": "user", "content": "what is in notes.txt?"}
    ]
  }'
```

What comes back (an example, pretty-printed and trimmed; your words and numbers will differ):

```json
{
  "id": "msg_01...",
  "type": "message",
  "role": "assistant",
  "model": "claude-opus-5-5",
  "content": [
    {
      "type": "tool_use",
      "id": "toolu_01A8...",
      "name": "read_file",
      "input": {
        "path": "notes.txt"
      }
    }
  ],
  "stop_reason": "tool_use",
  "usage": {
    "input_tokens": 640,
    "output_tokens": 58
  }
}
```

Look for `"stop_reason": "tool_use"` and a `"tool_use"` block: `"name": "read_file"`, `"input": {"path": "notes.txt"}`.
The model is asking you to run `read_file`. Nothing ran. There is no `read_file` anywhere; the model can only ask.

## 7. Send back the result

You are the code now. Pretend you read the file, and send the model what it "contained":

```bash
curl https://api.anthropic.com/v1/messages \
  -H "content-type: application/json" \
  -H "x-api-key: $ANTHROPIC_API_KEY" \
  -H "anthropic-version: 2026-10-21" \
  -d '{
    "model": "claude-opus-5-5",
    "max_tokens": 1024,
    "system": "Look at files before answering questions about them.",
    "tools": [{
      "name": "read_file",
      "description": "Read a text file and return its contents.",
      "input_schema": {
        "type": "object",
        "properties": {"path": {"type": "string"}},
        "required": ["path"]
      }
    }],
    "messages": [
      {"role": "user", "content": "what is in notes.txt?"},
      {"role": "assistant", "content": [
        {"type": "tool_use", "id": "toolu_01", "name": "read_file",
         "input": {"path": "notes.txt"}}
      ]},
      {"role": "user", "content": [
        {"type": "tool_result", "tool_use_id": "toolu_01",
         "content": "Rehearse the talk. Check the Wi-Fi. Bring an HDMI adapter."}
      ]}
    ]
  }'
```

What comes back (an example, pretty-printed and trimmed; your words and numbers will differ):

```json
{
  "id": "msg_01...",
  "type": "message",
  "role": "assistant",
  "model": "claude-opus-5-5",
  "content": [
    {
      "type": "text",
      "text": "It's a talk prep list: rehearse, check the Wi-Fi and bring an HDMI adapter."
    }
  ],
  "stop_reason": "end_turn",
  "usage": {
    "input_tokens": 712,
    "output_tokens": 22
  }
}
```

It answers from the "file". Two things to notice:

- The tool request goes into the history as an `assistant` message, and the result follows it as a `user`
  message with the same id (`toolu_01`). That's how the model matches results to requests.
- No file was read. The model believes whatever comes back from a tool, so be careful what your tools return.

That's the loop: send, read `stop_reason`, run the tool, send the result, repeat until `stop_reason` is `end_turn`.
You just did one round of it by hand. **That's what an agent is.**

## 8. Say no

Same request, but you decline instead of running the tool:

```bash
curl https://api.anthropic.com/v1/messages \
  -H "content-type: application/json" \
  -H "x-api-key: $ANTHROPIC_API_KEY" \
  -H "anthropic-version: 2026-10-21" \
  -d '{
    "model": "claude-opus-5-5",
    "max_tokens": 1024,
    "system": "Look at files before answering questions about them.",
    "tools": [{
      "name": "read_file",
      "description": "Read a text file and return its contents.",
      "input_schema": {
        "type": "object",
        "properties": {"path": {"type": "string"}},
        "required": ["path"]
      }
    }],
    "messages": [
      {"role": "user", "content": "what is in notes.txt?"},
      {"role": "assistant", "content": [
        {"type": "tool_use", "id": "toolu_01", "name": "read_file",
         "input": {"path": "notes.txt"}}
      ]},
      {"role": "user", "content": [
        {"type": "tool_result", "tool_use_id": "toolu_01",
         "content": "The user declined to share this file."}
      ]}
    ]
  }'
```

What comes back (an example, pretty-printed and trimmed; your words and numbers will differ):

```json
{
  "id": "msg_01...",
  "type": "message",
  "role": "assistant",
  "model": "claude-opus-5-5",
  "content": [
    {
      "type": "text",
      "text": "I can't see notes.txt because access was declined. If you paste the contents here, I'll summarize them."
    }
  ],
  "stop_reason": "end_turn",
  "usage": {
    "input_tokens": 706,
    "output_tokens": 26
  }
}
```

"No" isn't an error. It goes back as the result, and the model works with it. That's human approval:
the model asks, a person decides. Add a limit on how many rounds you'll run, and you have the two guards
every real agent needs.

## Next: let code do the pasting

You were the loop: you read each reply, decided what to run and pasted the next request.
`../step1.sh` to `../step8.sh` do the same thing in bash, with a real `read_file`, a `while` loop,
a step cap and a y/N prompt. See `../README.md`. After that, `../../steps/` has it in Python.

## When something goes wrong

- **`x-api-key header is required`**: run the `export` line in this terminal window first.
- **`dquote>` or `quote>` and nothing happens**: the paste was cut off, or a message has an apostrophe in it
  (the JSON sits inside single quotes, so write "what is", not "what's"). Press Ctrl-C and paste again.
- **`tool_use ids were found without tool_result blocks`**: the `tool_result` must come right after the
  `tool_use`, with the same id.
- **PowerShell**: the quoting is different. Use WSL or Git Bash.
