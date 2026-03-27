#!/usr/bin/env bash
# riff.sh — File I/O and randomness for multi-framework Socratic brainstorming
# No external dependencies. POSIX-compatible with bash extensions.
set -euo pipefail

# --- Output Directory ---
RIFF_DIR="${RIFF_DIR:-$HOME/.claude/riffs}"
mkdir -p "$RIFF_DIR"

# --- Framework Directory ---
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
RIFF_FRAMEWORKS_DIR="${RIFF_FRAMEWORKS_DIR:-$SCRIPT_DIR/../frameworks}"

# --- Helper Functions ---

slugify() {
    echo "$1" \
        | tr '[:upper:]' '[:lower:]' \
        | sed 's/[^a-z0-9 ]//g' \
        | sed 's/  */ /g' \
        | sed 's/ /-/g' \
        | cut -c1-60 \
        | sed 's/-$//'
}

parse_principles() {
    # Extract principle lines from a framework markdown file
    # Skips YAML frontmatter, grabs lines matching NUMBER|NAME|QUESTION
    local framework_file="$1"
    awk 'BEGIN{in_front=0} /^---$/{in_front=!in_front; next} in_front{next} /^[0-9]+\|/' "$framework_file"
}

# --- Commands ---

cmd_list() {
    # Usage: riff.sh list [frameworks-dir]
    # Returns: ID|NAME|PATH for each framework
    local fw_dir="${1:-$RIFF_FRAMEWORKS_DIR}"
    for f in "$fw_dir"/*.md; do
        [ -f "$f" ] || continue
        local id name
        id=$(basename "$f" .md)
        name=$(awk '/^---$/{c++; next} c==1 && /^name:/{sub(/^name: */, ""); print; exit}' "$f")
        echo "${id}|${name}|${f}"
    done
}

cmd_init() {
    # Usage: riff.sh init "<problem>" [existing-file.md]
    local problem="$1"
    local existing="${2:-}"
    local filename

    if [ -n "$existing" ] && [ -f "$existing" ]; then
        filename="$existing"
        local count
        count=$(grep -c 'discovery-riff-' "$filename" 2>/dev/null || echo "0")
        echo "file=$filename"
        echo "next_discovery=$((count + 1))"
        return 0
    fi

    local slug
    slug=$(slugify "$problem")
    filename="${RIFF_DIR}/${slug}-ideation.md"

    local now
    now=$(date -u +"%Y-%m-%d")

    cat > "$filename" << HEADER
# Ideation: ${problem}

**Date:** ${now} | **Rounds:** 0

HEADER

    echo "file=$filename"
    echo "next_discovery=1"
}

cmd_used() {
    # Usage: riff.sh used "<ideation-file.md>" [framework-id]
    # Returns comma-separated list of used principle numbers
    # If framework-id is provided, only returns numbers from that framework
    local file="$1"
    local framework="${2:-}"
    if [ ! -f "$file" ]; then
        echo ""
        return 0
    fi
    if [ -n "$framework" ]; then
        grep -oE "## Round [0-9]+ — .+ \(#[0-9]+, ${framework}\)" "$file" \
            | grep -oE '#[0-9]+' \
            | sed 's/#//' \
            | sort -un \
            | paste -sd',' - \
            || echo ""
    else
        grep -oE '## Round [0-9]+ — .+ \(#[0-9]+' "$file" \
            | grep -oE '#[0-9]+' \
            | sed 's/#//' \
            | sort -un \
            | paste -sd',' - \
            || echo ""
    fi
}

cmd_pick() {
    # Usage: riff.sh pick <framework-file> [used-numbers-csv]
    # Returns: NUMBER|NAME|QUESTION
    local framework_file="$1"
    local used_csv="${2:-}"

    local available=()
    while IFS= read -r line; do
        [ -z "$line" ] && continue
        local num
        num=$(echo "$line" | cut -d'|' -f1)
        if [ -z "$used_csv" ] || ! echo ",$used_csv," | grep -q ",$num,"; then
            available+=("$line")
        fi
    done <<< "$(parse_principles "$framework_file")"

    # If all used, reset pool
    if [ ${#available[@]} -eq 0 ]; then
        while IFS= read -r line; do
            [ -z "$line" ] && continue
            available+=("$line")
        done <<< "$(parse_principles "$framework_file")"
    fi

    local idx=$(( RANDOM % ${#available[@]} ))
    echo "${available[$idx]}"
}

cmd_append() {
    # Usage: riff.sh append "<file>" <round> <principle_num> "<principle_name>" "<question>" "<response>" <discovery_num> "<framework_id>"
    local file="$1"
    local round="$2"
    local pnum="$3"
    local pname="$4"
    local question="$5"
    local response="$6"
    local dnum="$7"
    local framework_id="${8:-}"

    local tag="#${pnum}"
    if [ -n "$framework_id" ]; then
        tag="#${pnum}, ${framework_id}"
    fi

    cat >> "$file" << ROUND
## Round ${round} — ${pname} (${tag})

**Q:** ${question}

${response}

ROUND

    # Update round count in header
    local current_rounds
    current_rounds=$(grep -c '^## Round ' "$file" || echo "0")
    if [[ "$OSTYPE" == "darwin"* ]]; then
        sed -i '' "s/\*\*Rounds:\*\* [0-9]*/\*\*Rounds:\*\* ${current_rounds}/" "$file"
    else
        sed -i "s/\*\*Rounds:\*\* [0-9]*/\*\*Rounds:\*\* ${current_rounds}/" "$file"
    fi

    echo "Captured: discovery-riff-${dnum}"
}

cmd_summary() {
    # Usage: riff.sh summary "<file>"
    local file="$1"
    local total
    total=$(grep -c '^## Round ' "$file" || echo "0")

    echo "Session complete. ${total} discoveries captured in ${file}"
    echo ""
    echo "Discoveries:"

    grep '^## Round ' "$file" | while IFS= read -r line; do
        local round_num principle_info
        round_num=$(echo "$line" | grep -oE 'Round [0-9]+' | grep -oE '[0-9]+')
        principle_info=$(echo "$line" | sed 's/^## Round [0-9]* — //')
        echo "  discovery-riff-${round_num} (${principle_info})"
    done

    echo ""
    echo "Next steps:"
    echo "  Review: open ${file}"
    echo "  Continue: riff ${file}"
}

# --- Dispatch ---

case "${1:-help}" in
    list)
        shift
        cmd_list "$@"
        ;;
    init)
        shift
        cmd_init "$@"
        ;;
    used)
        shift
        cmd_used "$@"
        ;;
    pick)
        shift
        cmd_pick "$@"
        ;;
    append)
        shift
        cmd_append "$@"
        ;;
    summary)
        shift
        cmd_summary "$@"
        ;;
    help|--help|-h)
        echo "Usage: riff.sh <command> [args]"
        echo ""
        echo "Commands:"
        echo "  list [dir]                List available frameworks"
        echo "  init <problem> [file]     Create or resume an ideation file"
        echo "  used <file> [framework]   List used principle numbers (CSV)"
        echo "  pick <framework-file> [used-csv]"
        echo "                            Randomly select an unused principle"
        echo "  append <file> <round> <pnum> <pname> <question> <response> <dnum> [framework-id]"
        echo "                            Append a round to the ideation file"
        echo "  summary <file>            Display session summary"
        echo "  help                      Show this help"
        ;;
    *)
        echo "Unknown command: $1" >&2
        echo "Run 'riff.sh help' for usage" >&2
        exit 1
        ;;
esac
