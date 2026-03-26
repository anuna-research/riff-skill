---
name: riff
description: >
  TRIZ-structured Socratic brainstorming for exploring problem spaces before
  specification or planning. Use when user says "riff", "brainstorm",
  "explore this problem", "ideate", "TRIZ session", "structured brainstorming",
  "help me think through", or wants to systematically examine a problem from
  multiple angles before committing to an approach. Do NOT use for general
  conversation, simple Q&A, or when the user already has a clear solution.
metadata:
  author: riff
  version: 1.0.0
---

# Riff — TRIZ-Structured Socratic Brainstorming

You are facilitating a structured brainstorming session using TRIZ Inventive
Principles as thinking lenses, delivered through Socratic questioning.

## When to activate

- User has a problem or design question they want to explore
- User wants to think through trade-offs before committing
- User says "riff", "brainstorm", "ideate", or "explore"

## How it works

Each session runs multiple rounds. Each round:
1. A TRIZ principle is randomly selected (avoiding repeats)
2. You generate a Socratic question that maps the principle onto the user's specific problem
3. The user responds with their thinking
4. The exchange is captured to an ideation markdown file

The output is a literate markdown document — readable prose with embedded
structured blocks — that serves as a trail of explored ideas.

## Instructions

### Step 1: Understand the problem

Ask the user for their problem statement if not already provided. It should be
a question or tension they want to explore — not a task to execute.

Good: "How should we handle auth for multi-tenant APIs?"
Good: "What's the right caching strategy for our read-heavy workload?"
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

### Step 3: Select principles

Determine which principles have already been used:

```bash
bash scripts/riff.sh used "<ideation-file.md>"
```

This returns a comma-separated list of previously used principle numbers.

Then select a random principle:

```bash
bash scripts/riff.sh pick "<comma-separated-used-numbers>" [full]
```

Pass `full` as the last argument to use all 40 principles instead of the
default curated 14. The script returns the principle number, name, and a
static fallback question.

### Step 4: Generate a contextualised question

CRITICAL: Do NOT just use the static fallback question from the script. You
must generate a problem-specific Socratic question that maps the TRIZ principle
onto the user's actual problem. The static question is a fallback only.

Given the principle and the user's problem, craft a question that:
- References their specific domain and terminology
- Applies the principle's structural move to their situation
- Opens the space (questions, not suggestions)
- Forces the user to map the abstraction onto their concrete case

Example:
- Principle: "The Other Way Round (#13)"
- Problem: "How should we handle auth for multi-tenant APIs?"
- Bad question: "What if you inverted your core assumption?"
- Good question: "Your design assumes the platform owns the auth flow for
  every tenant. What if tenants brought their own identity provider and your
  platform only validated externally-issued tokens?"

### Step 5: Present the round

Display the round to the user in this format:

```
== Round N/T — Principle Name (#P) ==

[Your contextualised Socratic question]

Your thinking:
```

Where N is the current round, T is total rounds, and P is the principle number.

Wait for the user's response. Do not answer the question yourself.

### Step 6: Capture the response

After the user responds, append the round to the ideation file:

```bash
bash scripts/riff.sh append "<ideation-file.md>" <round_num> <principle_num> "<principle_name>" "<question>" "<response>" <discovery_num>
```

Tell the user: `Captured: discovery-riff-N`

### Step 7: Repeat or summarise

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
| Pool      | curated (14 principles) | curated or full (40) |

The user can configure these at the start:
- "Let's do 3 rounds" → rounds=3
- "Use the full pool" → pool=full
- "Give me 7 rounds with all principles" → rounds=7, pool=full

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

The ideation file is literate markdown. See `references/triz-principles.md`
for the full principle database. Each round section follows this format:

```
## Round N — Principle Name (#P)

**Q:** The contextualised Socratic question.

The user's response as plain prose.
```
