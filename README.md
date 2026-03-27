# Riff

TRIZ-structured Socratic brainstorming for AI coding assistants.

Riff facilitates structured ideation sessions using [TRIZ Inventive Principles](https://en.wikipedia.org/wiki/TRIZ) as thinking lenses, delivered through Socratic questioning. Each session runs multiple rounds where a randomly selected principle is mapped onto your specific problem as a provocative question, and your responses are captured to a markdown ideation file.

Works with [Claude Code](https://docs.anthropic.com/en/docs/claude-code), [Codex](https://github.com/openai/codex), and [Cursor](https://cursor.com).

## Installation

### Claude Code

Global (available in all projects):

```bash
git clone ssh://git@codeberg.org/anuna/riff-skill.git ~/.claude/skills/riff
```

Project-level (available only in this project, committable to version control):

```bash
git clone ssh://git@codeberg.org/anuna/riff-skill.git .claude/skills/riff
```

### Codex

```bash
git clone ssh://git@codeberg.org/anuna/riff-skill.git ~/.agents/skills/riff
```

The `SKILL.md` format is compatible with both Claude Code and Codex.

### Cursor

First, clone the repo to a shared location:

```bash
git clone ssh://git@codeberg.org/anuna/riff-skill.git ~/.riff
```

Then copy the Cursor rule into your project:

```bash
mkdir -p .cursor/rules
cp ~/.riff/adapters/cursor/riff.mdc .cursor/rules/
```

Or to install globally, add `~/.riff/adapters/cursor/riff.mdc` to your user rules.

## Usage

**Claude Code:** `/riff How should we handle auth for multi-tenant APIs?`

**Codex:** `$riff How should we handle auth for multi-tenant APIs?`

**Cursor:** `@riff How should we handle auth for multi-tenant APIs?`

Or use natural language triggers like "brainstorm", "ideate", "explore this problem", or "help me think through".

### Session options

- **Rounds:** Defaults to 5 rounds. Say "let's do 3 rounds" to change.
- **Principle pool:** 14 curated principles by default. Say "use the full pool" for all 40.
- **Continue a session:** Provide the path to an existing ideation file.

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
