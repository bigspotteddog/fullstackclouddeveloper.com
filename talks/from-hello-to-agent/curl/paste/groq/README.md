# From "hello" to agent: eight pastes, on Groq

The same eight pastes as `../README.md`, on Groq's free tier. Read that page for what each step shows;
this page has the commands. Get a key at console.groq.com:

    export GROQ_API_KEY=gsk_...

Groq uses OpenAI's request format, so a few things look different:

- The key goes in an `Authorization: Bearer` header.
- The system prompt is the first message, with `"role": "system"`.
- The reply is in `choices[0].message`. A tool request is in `tool_calls`, with its arguments as a JSON **string**.
- `finish_reason` is `stop` when it's done and `tool_calls` when it wants a tool.
- A tool result is a message with `"role": "tool"` and the request's `tool_call_id`.

The model is `llama-3.3-70b-versatile`. If it errors, check console.groq.com/docs/models for what's current.

## 1. Say hello

```bash
curl https://api.groq.com/openai/v1/chat/completions \
  -H "content-type: application/json" \
  -H "Authorization: Bearer $GROQ_API_KEY" \
  -d '{
    "model": "llama-3.3-70b-versatile",
    "messages": [
      {"role": "user", "content": "hello"}
    ]
  }'
```

What comes back (an example, pretty-printed and trimmed; your words and numbers will differ):

```json
{
  "id": "chatcmpl-...",
  "object": "chat.completion",
  "model": "llama-3.3-70b-versatile",
  "choices": [
    {
      "index": 0,
      "message": {
        "role": "assistant",
        "content": "Hello! How can I help you today?"
      },
      "finish_reason": "stop"
    }
  ],
  "usage": {
    "prompt_tokens": 38,
    "completion_tokens": 12,
    "total_tokens": 50
  }
}
```

## 2. Tell it your name, then ask

```bash
curl https://api.groq.com/openai/v1/chat/completions \
  -H "content-type: application/json" \
  -H "Authorization: Bearer $GROQ_API_KEY" \
  -d '{
    "model": "llama-3.3-70b-versatile",
    "messages": [
      {"role": "user", "content": "my name is Sam"}
    ]
  }'
```

What comes back (an example, pretty-printed and trimmed; your words and numbers will differ):

```json
{
  "id": "chatcmpl-...",
  "object": "chat.completion",
  "model": "llama-3.3-70b-versatile",
  "choices": [
    {
      "index": 0,
      "message": {
        "role": "assistant",
        "content": "Nice to meet you, Sam! What can I help you with?"
      },
      "finish_reason": "stop"
    }
  ],
  "usage": {
    "prompt_tokens": 41,
    "completion_tokens": 14,
    "total_tokens": 55
  }
}
```

```bash
curl https://api.groq.com/openai/v1/chat/completions \
  -H "content-type: application/json" \
  -H "Authorization: Bearer $GROQ_API_KEY" \
  -d '{
    "model": "llama-3.3-70b-versatile",
    "messages": [
      {"role": "user", "content": "what is my name?"}
    ]
  }'
```

What comes back (an example, pretty-printed and trimmed; your words and numbers will differ):

```json
{
  "id": "chatcmpl-...",
  "object": "chat.completion",
  "model": "llama-3.3-70b-versatile",
  "choices": [
    {
      "index": 0,
      "message": {
        "role": "assistant",
        "content": "I don't know your name. You haven't told me in this conversation."
      },
      "finish_reason": "stop"
    }
  ],
  "usage": {
    "prompt_tokens": 42,
    "completion_tokens": 16,
    "total_tokens": 58
  }
}
```

## 3. Send the history, so it remembers

```bash
curl https://api.groq.com/openai/v1/chat/completions \
  -H "content-type: application/json" \
  -H "Authorization: Bearer $GROQ_API_KEY" \
  -d '{
    "model": "llama-3.3-70b-versatile",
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
  "id": "chatcmpl-...",
  "object": "chat.completion",
  "model": "llama-3.3-70b-versatile",
  "choices": [
    {
      "index": 0,
      "message": {
        "role": "assistant",
        "content": "Your name is Sam."
      },
      "finish_reason": "stop"
    }
  ],
  "usage": {
    "prompt_tokens": 59,
    "completion_tokens": 6,
    "total_tokens": 65
  }
}
```

## 4. Add a system prompt

```bash
curl https://api.groq.com/openai/v1/chat/completions \
  -H "content-type: application/json" \
  -H "Authorization: Bearer $GROQ_API_KEY" \
  -d '{
    "model": "llama-3.3-70b-versatile",
    "messages": [
      {"role": "system", "content": "Talk like a pirate. Keep every answer to one sentence."},
      {"role": "user", "content": "my name is Sam"},
      {"role": "assistant", "content": "Nice to meet you, Sam."},
      {"role": "user", "content": "what is my name?"}
    ]
  }'
```

What comes back (an example, pretty-printed and trimmed; your words and numbers will differ):

```json
{
  "id": "chatcmpl-...",
  "object": "chat.completion",
  "model": "llama-3.3-70b-versatile",
  "choices": [
    {
      "index": 0,
      "message": {
        "role": "assistant",
        "content": "Arr, ye be Sam, matey!"
      },
      "finish_reason": "stop"
    }
  ],
  "usage": {
    "prompt_tokens": 75,
    "completion_tokens": 11,
    "total_tokens": 86
  }
}
```

## 5. Ask for something it can't do

```bash
curl https://api.groq.com/openai/v1/chat/completions \
  -H "content-type: application/json" \
  -H "Authorization: Bearer $GROQ_API_KEY" \
  -d '{
    "model": "llama-3.3-70b-versatile",
    "messages": [
      {"role": "system", "content": "Look at files before answering questions about them."},
      {"role": "user", "content": "what is in notes.txt?"}
    ]
  }'
```

What comes back (an example, pretty-printed and trimmed; your words and numbers will differ):

```json
{
  "id": "chatcmpl-...",
  "object": "chat.completion",
  "model": "llama-3.3-70b-versatile",
  "choices": [
    {
      "index": 0,
      "message": {
        "role": "assistant",
        "content": "I can't open files from here. If you paste the contents, I'll take a look."
      },
      "finish_reason": "stop"
    }
  ],
  "usage": {
    "prompt_tokens": 62,
    "completion_tokens": 24,
    "total_tokens": 86
  }
}
```

## 6. Give it a tool

```bash
curl https://api.groq.com/openai/v1/chat/completions \
  -H "content-type: application/json" \
  -H "Authorization: Bearer $GROQ_API_KEY" \
  -d '{
    "model": "llama-3.3-70b-versatile",
    "tools": [{
      "type": "function",
      "function": {
        "name": "read_file",
        "description": "Read a text file and return its contents.",
        "parameters": {
          "type": "object",
          "properties": {"path": {"type": "string"}},
          "required": ["path"]
        }
      }
    }],
    "messages": [
      {"role": "system", "content": "Look at files before answering questions about them."},
      {"role": "user", "content": "what is in notes.txt?"}
    ]
  }'
```

What comes back (an example, pretty-printed and trimmed; your words and numbers will differ):

```json
{
  "id": "chatcmpl-...",
  "object": "chat.completion",
  "model": "llama-3.3-70b-versatile",
  "choices": [
    {
      "index": 0,
      "message": {
        "role": "assistant",
        "tool_calls": [
          {
            "id": "call_a1b2...",
            "type": "function",
            "function": {
              "name": "read_file",
              "arguments": "{\"path\": \"notes.txt\"}"
            }
          }
        ]
      },
      "finish_reason": "tool_calls"
    }
  ],
  "usage": {
    "prompt_tokens": 670,
    "completion_tokens": 58,
    "total_tokens": 728
  }
}
```

Look for `"finish_reason": "tool_calls"` and a `tool_calls` entry naming `read_file`. Nothing ran.

## 7. Send back the result

```bash
curl https://api.groq.com/openai/v1/chat/completions \
  -H "content-type: application/json" \
  -H "Authorization: Bearer $GROQ_API_KEY" \
  -d '{
    "model": "llama-3.3-70b-versatile",
    "tools": [{
      "type": "function",
      "function": {
        "name": "read_file",
        "description": "Read a text file and return its contents.",
        "parameters": {
          "type": "object",
          "properties": {"path": {"type": "string"}},
          "required": ["path"]
        }
      }
    }],
    "messages": [
      {"role": "system", "content": "Look at files before answering questions about them."},
      {"role": "user", "content": "what is in notes.txt?"},
      {"role": "assistant", "content": null, "tool_calls": [
        {"id": "call_01", "type": "function",
         "function": {"name": "read_file", "arguments": "{\"path\": \"notes.txt\"}"}}
      ]},
      {"role": "tool", "tool_call_id": "call_01",
       "content": "Rehearse the talk. Check the Wi-Fi. Bring an HDMI adapter."}
    ]
  }'
```

What comes back (an example, pretty-printed and trimmed; your words and numbers will differ):

```json
{
  "id": "chatcmpl-...",
  "object": "chat.completion",
  "model": "llama-3.3-70b-versatile",
  "choices": [
    {
      "index": 0,
      "message": {
        "role": "assistant",
        "content": "It's a talk prep list: rehearse, check the Wi-Fi and bring an HDMI adapter."
      },
      "finish_reason": "stop"
    }
  ],
  "usage": {
    "prompt_tokens": 742,
    "completion_tokens": 22,
    "total_tokens": 764
  }
}
```

## 8. Say no

```bash
curl https://api.groq.com/openai/v1/chat/completions \
  -H "content-type: application/json" \
  -H "Authorization: Bearer $GROQ_API_KEY" \
  -d '{
    "model": "llama-3.3-70b-versatile",
    "tools": [{
      "type": "function",
      "function": {
        "name": "read_file",
        "description": "Read a text file and return its contents.",
        "parameters": {
          "type": "object",
          "properties": {"path": {"type": "string"}},
          "required": ["path"]
        }
      }
    }],
    "messages": [
      {"role": "system", "content": "Look at files before answering questions about them."},
      {"role": "user", "content": "what is in notes.txt?"},
      {"role": "assistant", "content": null, "tool_calls": [
        {"id": "call_01", "type": "function",
         "function": {"name": "read_file", "arguments": "{\"path\": \"notes.txt\"}"}}
      ]},
      {"role": "tool", "tool_call_id": "call_01",
       "content": "The user declined to share this file."}
    ]
  }'
```

What comes back (an example, pretty-printed and trimmed; your words and numbers will differ):

```json
{
  "id": "chatcmpl-...",
  "object": "chat.completion",
  "model": "llama-3.3-70b-versatile",
  "choices": [
    {
      "index": 0,
      "message": {
        "role": "assistant",
        "content": "I can't see notes.txt because access was declined. If you paste the contents here, I'll summarize them."
      },
      "finish_reason": "stop"
    }
  ],
  "usage": {
    "prompt_tokens": 736,
    "completion_tokens": 26,
    "total_tokens": 762
  }
}
```

## Next

`../../groq/` has the same loop as bash scripts for Groq, with a real `read_file`, a step cap and a y/N prompt.
