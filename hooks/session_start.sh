#!/usr/bin/env bash
# Claude Conversations — SessionStart hook
# Fires at the beginning of every Claude Code session.
# Creates the per-session timestamp baseline and injects the logging instructions.
#
# This hook is the single source of truth for the logging rule: the full format
# lives here (and in README.md), NOT in ~/.claude/CLAUDE.md. That keeps the rule
# out of the context window entirely when logging is switched off.
#
# Switch: set CONVERSATION_LOG=off to disable. When off, this hook emits nothing
# and seeds no timestamp, so zero tokens are added to the session.
#
# Reads session_id from stdin JSON (passed by Claude Code) for per-session timestamp isolation.

# Off switch — emit nothing, do nothing, add no tokens.
[ "${CONVERSATION_LOG:-on}" = "off" ] && exit 0

# Read stdin JSON and extract session_id
INPUT=$(cat)
SESSION_ID=$(echo "$INPUT" | jq -r '.session_id // empty' 2>/dev/null)
[ -z "$SESSION_ID" ] && SESSION_ID=$(echo "$INPUT" | python -c "import sys,json; print(json.load(sys.stdin).get('session_id',''))" 2>/dev/null)

TIMESTAMP_DIR="$HOME/.claude/conversation_timestamps"
mkdir -p "$TIMESTAMP_DIR" 2>/dev/null

if [ -n "$SESSION_ID" ]; then
    touch "$TIMESTAMP_DIR/.conv_last_write_$SESSION_ID" 2>/dev/null
fi

echo "CONVERSATION LOGGING ACTIVE — log this session as a verbatim transcript (not a summary) to <active-working-subfolder>/conversations/$(date +%Y-%m-%d).md. Save to the subfolder you are actually working in; create conversations/ if missing; append (do not overwrite) if the file exists; add conversations/ to .gitignore when the folder is a git repo. Capture: user messages quoted verbatim in blockquotes, your actual replies and reasoning, the tool calls/results that shaped decisions, failed approaches and why they failed, BEFORE/AFTER state transitions with the reason, and an open-threads/TODO section at the end. Write asynchronously (run_in_background or a background agent) — never block the user. Full format spec: README.md in the claude-conversations repo. Disable logging with CONVERSATION_LOG=off."
