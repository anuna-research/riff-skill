# Riff

TRIZ-structured Socratic brainstorming for [Claude Code](https://docs.anthropic.com/en/docs/claude-code).

Riff is a skill that facilitates structured ideation sessions using [TRIZ Inventive Principles](https://en.wikipedia.org/wiki/TRIZ) as thinking lenses, delivered through Socratic questioning. Each session runs multiple rounds where a randomly selected principle is mapped onto your specific problem as a provocative question, and your responses are captured to a markdown ideation file.

## Installation

Clone this repo and add it as a Claude Code skill:

```bash
git clone ssh://git@codeberg.org/anuna/riff-skill.git ~/.claude/skills/riff
```

## Usage

In Claude Code, type:

```
/riff How should we handle auth for multi-tenant APIs?
```

Or use natural language triggers like "brainstorm", "ideate", "explore this problem", or "help me think through".

### Session options

- **Rounds:** `/riff` defaults to 5 rounds. Say "let's do 3 rounds" to change.
- **Principle pool:** 14 curated principles by default. Say "use the full pool" for all 40.
- **Continue a session:** `/riff path/to/existing-ideation.md`

### Output

Ideation files are saved to `~/.claude/riffs/` by default. Set the `RIFF_DIR` environment variable to change the output location.

## How it works

1. You provide a problem statement or design question
2. Each round, a TRIZ principle is randomly selected (avoiding repeats)
3. The facilitator generates a Socratic question mapping the principle onto your problem
4. You respond with your thinking
5. The exchange is captured to a markdown file
6. After all rounds, a summary of discoveries is presented

## Acknowledgements

Inspired by a conversation with inventor [Steve Brodie](https://x.com/InventorSteve).

## License

[Apache License 2.0](LICENSE)
