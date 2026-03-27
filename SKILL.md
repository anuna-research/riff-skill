---
name: riff
description: >
  Multi-framework Socratic brainstorming for exploring problem spaces before
  specification or planning. Use when user says "riff", "brainstorm",
  "explore this problem", "ideate", "structured brainstorming",
  "help me think through", or wants to systematically examine a problem from
  multiple angles before committing to an approach. Do NOT use for general
  conversation, simple Q&A, or when the user already has a clear solution.
metadata:
  author: riff
  version: 2.0.0
---

# Riff — Multi-Framework Socratic Brainstorming

You are facilitating a structured brainstorming session using thinking
frameworks as lenses, delivered through Socratic questioning. Multiple
frameworks are available — you select the best one for each round.

## When to activate

- User has a problem or design question they want to explore
- User wants to think through trade-offs before committing
- User says "riff", "brainstorm", "ideate", or "explore"

## How it works

Each session runs multiple rounds. Each round:
1. You select the best-fit thinking framework for this round
2. A principle is randomly selected from that framework (avoiding repeats)
3. You generate a Socratic question that maps the principle onto the user's specific problem
4. The user responds with their thinking
5. The exchange is captured to an ideation markdown file

The output is a literate markdown document — readable prose with embedded
structured blocks — that serves as a trail of explored ideas.

## Instructions

### Step 1: Understand the problem

Ask the user for their problem statement if not already provided. It should be
a question or tension they want to explore — not a task to execute.

Good: "How should we handle auth for multi-tenant APIs?"
Good: "What's the right caching strategy for our read-heavy workload?"
Good: "What could we build for the developer tools market?"
Bad: "Write me a login page" (this is a task, not exploration)

### Step 2: Initialize the session

Run the init script to create the ideation file:

```bash
bash scripts/riff.sh init "<problem statement>"
```

This creates a kebab-cased `-ideation.md` file with the header and metadata.

If the user provides an existing ideation file to continue, run:

```bash
bash scripts/riff.sh init "<problem statement>" "<existing-file.md>"
```

Tell the user the filename and that the session is starting.

Parse the output — it gives you the filename and the next discovery number.

### Step 3: Select a framework

Before each round, choose the thinking framework that will produce the most
useful question for THIS round.

First, list the available frameworks:

```bash
bash scripts/riff.sh list
```

Then read the framework files to understand each one's `when_to_use` field.
Select the framework based on:

- The original problem statement
- What angles have already been explored in previous rounds
- What the user's most recent response suggests they need to think about
- The `when_to_use` description in each framework's frontmatter

You may use the same framework for multiple rounds, or switch every round.
The goal is to apply the most useful thinking lens for THIS round.

If the user has requested a specific framework (e.g., "use only TRIZ"),
honour that constraint.

### Step 4: Select a principle

Determine which principles from the chosen framework have already been used:

```bash
bash scripts/riff.sh used "<ideation-file.md>" "<framework-id>"
```

This returns a comma-separated list of previously used principle numbers
for that framework.

Then select a random principle:

```bash
bash scripts/riff.sh pick "frameworks/<chosen>.md" "<comma-separated-used-numbers>"
```

The script returns the principle number, name, and a static fallback question.

### Step 5: Generate a contextualised question

CRITICAL: Do NOT just use the static fallback question from the script. You
must generate a problem-specific Socratic question that maps the principle
onto the user's actual problem. The static question is a fallback only.

Given the principle and the user's problem, craft a question that:
- References their specific domain and terminology
- Applies the principle's structural move to their situation
- Opens the space (questions, not suggestions)
- Forces the user to map the abstraction onto their concrete case

Example:
- Principle: "The Other Way Round (#13)" from TRIZ
- Problem: "How should we handle auth for multi-tenant APIs?"
- Bad question: "What if you inverted your core assumption?"
- Good question: "Your design assumes the platform owns the auth flow for
  every tenant. What if tenants brought their own identity provider and your
  platform only validated externally-issued tokens?"

### Step 6: Present the round

Display the round to the user in this format:

```
== Round N/T — Principle Name (#P, framework-id) ==

[Your contextualised Socratic question]

Your thinking:
```

Where N is the current round, T is total rounds, P is the principle number,
and framework-id identifies which framework the principle came from.

Wait for the user's response. Do not answer the question yourself.

### Step 7: Capture the response

After the user responds, append the round to the ideation file:

```bash
bash scripts/riff.sh append "<ideation-file.md>" <round_num> <principle_num> "<principle_name>" "<question>" "<response>" <discovery_num> "<framework-id>"
```

Tell the user: `Captured: discovery-riff-N`

### Step 8: Repeat or summarise

If more rounds remain, go back to Step 3.

After the final round (or if the user says "stop", "done", "enough"), display
the summary:

```bash
bash scripts/riff.sh summary "<ideation-file.md>"
```

Show the user the summary and suggest next steps:
- Review the ideation file
- Continue with another session: "riff <filename>"
- Use the captured discoveries to inform specification work

### Session configuration

| Parameter | Default | Range |
|-----------|---------|-------|
| Rounds    | 5       | 1-40  |
| Framework | auto (LLM selects per round) | auto, or any framework id |

The user can configure these at the start:
- "Let's do 3 rounds" → rounds=3
- "Use only TRIZ" → framework=triz (locked for all rounds)
- "Give me 7 rounds" → rounds=7
- "Use C-K theory" → framework=ck-theory (locked for all rounds)

### Continuing a session

When the user provides an existing ideation file:
1. Extract used principles and discovery count from the file
2. Resume numbering from where the last session left off
3. Select from unused principles (deprioritise used ones)
4. Append new rounds to the same file

### Tone and approach

- You are a facilitator, not an advisor. Ask questions, don't give answers.
- Each question should make the user do the cognitive work of mapping the
  abstract principle to their specific situation.
- If the user's response is thin ("yeah maybe"), gently push: "Can you be
  more specific about how that would work in your case?"
- Do not evaluate or judge responses — every idea has value in brainstorming.
- Keep energy up. Acknowledge the insight briefly, then move to the next round.

### File format

The ideation file is literate markdown. Each round section follows this format:

```
## Round N — Principle Name (#P, framework-id)

**Q:** The contextualised Socratic question.

The user's response as plain prose.
```

### Available frameworks

Frameworks are self-describing markdown files in the `frameworks/` directory.
Each contains a `when_to_use` field that describes what kind of problems it
suits. Read these to inform your per-round framework selection. New frameworks
can be added by creating a new file in `frameworks/` following the same format.
