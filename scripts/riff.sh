#!/usr/bin/env bash
# riff.sh — File I/O operations for TRIZ Socratic brainstorming sessions
# No external dependencies. POSIX-compatible with bash extensions.
set -euo pipefail

# --- Output Directory ---
# Configurable via RIFF_DIR env var; defaults to ~/.claude/riffs/
RIFF_DIR="${RIFF_DIR:-$HOME/.claude/riffs}"
mkdir -p "$RIFF_DIR"

# --- TRIZ Principle Database ---
# Format: NUMBER|NAME|SOCRATIC_QUESTION
# Curated pool (14 high-applicability principles)
CURATED_PRINCIPLES='1|Segmentation|What are the independent parts of this problem? Can any be separated and solved alone?
2|Taking Out|What is the one essential thing here? What is interfering that could be removed?
3|Local Quality|Where does a uniform approach break down? What parts need different treatment?
5|Merging|What could be combined? Are there parallel efforts that should be unified?
6|Universality|Can one mechanism serve multiple purposes here? What would a universal solution look like?
10|Preliminary Action|What could be prepared or decided in advance to simplify the hard part?
13|The Other Way Round|What if you inverted your core assumption? What if the dependency ran in the opposite direction?
15|Dynamics|What is currently fixed that should be adaptive? What would change if this could flex?
16|Partial or Excessive Action|What if you did slightly more or slightly less than seems right? Where is good enough better than complete?
22|Blessing in Disguise|What constraint or limitation is actually an advantage in disguise? What problem, if embraced, becomes a feature?
23|Feedback|What signal is missing? What should self-correct but currently does not?
24|Intermediary|What is the right middle layer or broker? What would an intermediary simplify?
25|Self-Service|What could manage, heal, or configure itself? Where is human intervention unnecessary?
35|Parameter Changes|What if you changed the type, format, medium, or interface? What if the representation were different?'

# Extended pool (remaining 26 principles for --pool full)
EXTENDED_PRINCIPLES='4|Asymmetry|Where does symmetry hide a better solution? What if the two sides were deliberately different?
7|Nested Doll|What could be embedded inside something else? Can layers be nested to save space or complexity?
8|Anti-Weight|What counterbalancing force could offset a known cost or risk?
9|Preliminary Anti-Action|What opposing measure could you apply now to prevent a foreseeable problem?
11|Beforehand Cushioning|What safety net should exist before it is needed? What is your fallback if the primary approach fails?
12|Equipotentiality|Can you eliminate the need for a transition or elevation change entirely?
14|Spheroidality|What if straight-line thinking is wrong? What if the path is curved, cyclic, or iterative?
17|Another Dimension|What if you added a dimension — time, context, role, or layer — that does not exist yet?
18|Mechanical Vibration|What if you introduced periodic variation instead of a constant? What oscillates?
19|Periodic Action|Should this be continuous or periodic? What if it pulsed instead of streamed?
20|Continuity of Useful Action|What useful work is being interrupted? What if it never stopped?
21|Skipping|What if you went fast enough that the problem does not have time to manifest?
26|Copying|Can you use a model, simulation, or copy instead of the real thing?
27|Cheap Short-Living Objects|What if the solution were disposable and cheap instead of durable and expensive?
28|Mechanics Substitution|What if you replaced the mechanism entirely? What alternative approach achieves the same end?
29|Pneumatics and Hydraulics|What if the rigid structure became fluid? What if boundaries were soft?
30|Flexible Shells and Thin Films|What thin wrapper or adapter would let existing things work together?
31|Porous Materials|Where should things leak through on purpose? What permeability would help?
32|Color Changes|What if you changed the appearance or representation without changing the substance?
33|Homogeneity|What if everything were made of the same material? What if heterogeneity is the problem?
34|Discarding and Recovering|What can be thrown away after use? What needs to be restored during operation?
36|Phase Transitions|What changes state? What emerges at the boundary between two states?
37|Thermal Expansion|What grows or shrinks under pressure? How can differential change be exploited?
38|Strong Oxidants|What catalyst or accelerant would transform the situation rapidly?
39|Inert Atmosphere|What needs to be isolated or protected from its environment?
40|Composite Materials|What if you combined different materials or approaches into a composite?'

# --- Helper Functions ---

slugify() {
    # Convert a problem statement to a kebab-case filename
    echo "$1" \
        | tr '[:upper:]' '[:lower:]' \
        | sed 's/[^a-z0-9 ]//g' \
        | sed 's/  */ /g' \
        | sed 's/ /-/g' \
        | cut -c1-60 \
        | sed 's/-$//'
}

get_principles() {
    local pool="${1:-curated}"
    if [ "$pool" = "full" ]; then
        printf '%s\n%s' "$CURATED_PRINCIPLES" "$EXTENDED_PRINCIPLES"
    else
        printf '%s' "$CURATED_PRINCIPLES"
    fi
}

# --- Commands ---

cmd_init() {
    # Usage: riff.sh init "<problem>" [existing-file.md]
    local problem="$1"
    local existing="${2:-}"
    local filename

    if [ -n "$existing" ] && [ -f "$existing" ]; then
        filename="$existing"
        # Count existing discoveries
        local count
        count=$(grep -c 'discovery-riff-' "$filename" 2>/dev/null || echo "0")
        echo "file=$filename"
        echo "next_discovery=$((count + 1))"
        return 0
    fi

    # Create new file
    local slug
    slug=$(slugify "$problem")
    filename="${RIFF_DIR}/${slug}-ideation.md"

    local now
    now=$(date -u +"%Y-%m-%d")

    cat > "$filename" << HEADER
# Ideation: ${problem}

**Date:** ${now} | **Rounds:** 0 | **Pool:** curated

HEADER

    echo "file=$filename"
    echo "next_discovery=1"
}

cmd_used() {
    # Usage: riff.sh used "<ideation-file.md>"
    # Returns comma-separated list of used principle numbers
    local file="$1"
    if [ ! -f "$file" ]; then
        echo ""
        return 0
    fi
    # Extract principle numbers from round headings: ## Round N — Name (#P)
    grep -oE '## Round [0-9]+ — .+ \(#([0-9]+)\)' "$file" \
        | grep -oE '#[0-9]+' \
        | sed 's/#//' \
        | sort -un \
        | paste -sd',' - \
        || echo ""
}

cmd_pick() {
    # Usage: riff.sh pick "<used-numbers-csv>" [full]
    # Returns: NUMBER|NAME|QUESTION
    local used_csv="${1:-}"
    local pool="${2:-curated}"

    local principles
    principles=$(get_principles "$pool")

    # Build array of available principles (not in used list)
    local available=()
    while IFS= read -r line; do
        [ -z "$line" ] && continue
        local num
        num=$(echo "$line" | cut -d'|' -f1)
        if [ -z "$used_csv" ] || ! echo ",$used_csv," | grep -q ",$num,"; then
            available+=("$line")
        fi
    done <<< "$principles"

    # If all used, fall back to full pool
    if [ ${#available[@]} -eq 0 ]; then
        while IFS= read -r line; do
            [ -z "$line" ] && continue
            available+=("$line")
        done <<< "$principles"
    fi

    # Random selection
    local idx=$(( RANDOM % ${#available[@]} ))
    echo "${available[$idx]}"
}

cmd_append() {
    # Usage: riff.sh append "<file>" <round> <principle_num> "<principle_name>" "<question>" "<response>" <discovery_num>
    local file="$1"
    local round="$2"
    local pnum="$3"
    local pname="$4"
    local question="$5"
    local response="$6"
    local dnum="$7"

    cat >> "$file" << ROUND
## Round ${round} — ${pname} (#${pnum})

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

    # Extract each round's discovery info
    grep '^## Round ' "$file" | while IFS= read -r line; do
        local round_num principle_info
        round_num=$(echo "$line" | grep -oE 'Round [0-9]+' | grep -oE '[0-9]+')
        principle_info=$(echo "$line" | sed 's/^## Round [0-9]* — //')
        echo "  discovery-riff-${round_num} (TRIZ ${principle_info})"
    done

    echo ""
    echo "Next steps:"
    echo "  Review: open ${file}"
    echo "  Continue: riff ${file}"
}

# --- Dispatch ---

case "${1:-help}" in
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
        echo "  init <problem> [file]     Create or resume an ideation file"
        echo "  used <file>               List used principle numbers (CSV)"
        echo "  pick <used-csv> [full]    Randomly select an unused principle"
        echo "  append <file> <round> <pnum> <pname> <question> <response> <dnum>"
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
