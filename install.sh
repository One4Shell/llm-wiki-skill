#!/usr/bin/env bash
#
# shell-llm-wiki installer
#
# Installs the llm-wiki agent skill (SKILL.md, references/, scripts/init.sh)
# into your project. Pure shell — no Node/npm required.
#
# Usage (after cloning this repo):
#   ./install.sh [options]
#
# Usage (directly from GitHub, no clone needed):
#   curl -fsSL https://raw.githubusercontent.com/<owner>/<repo>/main/install.sh | bash -s -- [options]
#
# Options:
#   --dir <path>     Project root to install into (default: current directory)
#   --path <path>    Custom install path, relative to --dir
#                     (default: .agents/skills/llm-wiki)
#   --claude         Shorthand for --path .claude/skills/llm-wiki
#   --force          Overwrite existing files (default: skip files that already exist)
#   -h, --help       Show this help
#
# Env vars (only used when running via curl | bash, i.e. no local repo checkout):
#   LLM_WIKI_REPO    GitHub "owner/repo" to fetch from (default: baked in below)
#   LLM_WIKI_BRANCH  Branch/ref to fetch (default: main)

set -euo pipefail

# --- Defaults for the "curl | bash" case (edit after you fork/rename this repo) ---
DEFAULT_REPO="YOUR_GITHUB_USER/shell-llm-wiki"
DEFAULT_BRANCH="main"

# ------------------------------------------------------------------------------

TARGET_DIR="."
REL_PATH=""
USE_CLAUDE=false
FORCE=false

usage() {
  sed -n '2,25p' "${BASH_SOURCE[0]:-$0}" 2>/dev/null | sed 's/^# \{0,1\}//'
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dir) TARGET_DIR="$2"; shift 2 ;;
    --path) REL_PATH="$2"; shift 2 ;;
    --claude) USE_CLAUDE=true; shift ;;
    --force) FORCE=true; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

if [[ -z "$REL_PATH" ]]; then
  if [[ "$USE_CLAUDE" == true ]]; then
    REL_PATH=".claude/skills/llm-wiki"
  else
    REL_PATH=".agents/skills/llm-wiki"
  fi
fi

# --- Locate the skill source: local checkout if available, else download from GitHub ---

SCRIPT_SOURCE="${BASH_SOURCE[0]:-}"
SCRIPT_DIR=""
if [[ -n "$SCRIPT_SOURCE" && -f "$SCRIPT_SOURCE" ]]; then
  SCRIPT_DIR="$(cd "$(dirname "$SCRIPT_SOURCE")" && pwd)"
fi

CLEANUP_TMP=""
cleanup() {
  if [[ -n "$CLEANUP_TMP" && -d "$CLEANUP_TMP" ]]; then
    rm -rf "$CLEANUP_TMP"
  fi
}
trap cleanup EXIT

if [[ -n "$SCRIPT_DIR" && -d "$SCRIPT_DIR/skills/llm-wiki" ]]; then
  # Running from a local clone/checkout of the repo — no download needed.
  SOURCE_DIR="$SCRIPT_DIR/skills/llm-wiki"
else
  # Running via `curl | bash` (or otherwise detached from the repo) — fetch it.
  REPO="${LLM_WIKI_REPO:-$DEFAULT_REPO}"
  BRANCH="${LLM_WIKI_BRANCH:-$DEFAULT_BRANCH}"

  if ! command -v curl >/dev/null 2>&1; then
    echo "Error: curl is required to fetch the skill (not found in PATH)." >&2
    exit 1
  fi
  if ! command -v tar >/dev/null 2>&1; then
    echo "Error: tar is required to unpack the skill (not found in PATH)." >&2
    exit 1
  fi

  CLEANUP_TMP="$(mktemp -d)"
  TARBALL_URL="https://github.com/${REPO}/archive/refs/heads/${BRANCH}.tar.gz"
  echo "Fetching skill from https://github.com/${REPO} (${BRANCH})..."
  if ! curl -fsSL "$TARBALL_URL" -o "$CLEANUP_TMP/repo.tar.gz"; then
    echo "Error: could not download $TARBALL_URL" >&2
    echo "Check that LLM_WIKI_REPO/LLM_WIKI_BRANCH (or the DEFAULT_REPO baked into install.sh) point at a real, public repo." >&2
    exit 1
  fi
  tar -xzf "$CLEANUP_TMP/repo.tar.gz" -C "$CLEANUP_TMP" --strip-components=1

  if [[ ! -d "$CLEANUP_TMP/skills/llm-wiki" ]]; then
    echo "Error: downloaded repo does not contain skills/llm-wiki — is LLM_WIKI_REPO correct?" >&2
    exit 1
  fi
  SOURCE_DIR="$CLEANUP_TMP/skills/llm-wiki"
fi

# --- Copy the skill into the target project ---

mkdir -p "$TARGET_DIR"
DEST_DIR="$TARGET_DIR/$REL_PATH"
mkdir -p "$DEST_DIR"

created=()
overwritten=()
skipped=()

while IFS= read -r -d '' src_file; do
  rel="${src_file#"$SOURCE_DIR"/}"
  dest_file="$DEST_DIR/$rel"
  if [[ -e "$dest_file" && "$FORCE" != true ]]; then
    skipped+=("$dest_file")
    continue
  fi
  existed=false
  [[ -e "$dest_file" ]] && existed=true
  mkdir -p "$(dirname "$dest_file")"
  cp "$src_file" "$dest_file"
  case "$dest_file" in
    *.sh) chmod +x "$dest_file" ;;
  esac
  if [[ "$existed" == true ]]; then
    overwritten+=("$dest_file")
  else
    created+=("$dest_file")
  fi
done < <(find "$SOURCE_DIR" -type f -print0)

echo
echo "llm-wiki skill installed to: $DEST_DIR"
echo
if [[ ${#created[@]} -gt 0 ]]; then
  echo "Created:"
  printf '  %s\n' "${created[@]}"
fi
if [[ ${#overwritten[@]} -gt 0 ]]; then
  echo "Overwritten (--force):"
  printf '  %s\n' "${overwritten[@]}"
fi
if [[ ${#skipped[@]} -gt 0 ]]; then
  echo "Skipped (already existed, use --force to overwrite):"
  printf '  %s\n' "${skipped[@]}"
fi

echo
echo "Next steps:"
echo "  1. Point your agent at the skill (OpenCode/Codex auto-discover .agents/skills/*;"
echo "     for Claude Code use --claude or move it under .claude/skills/)."
echo "  2. To scaffold a new wiki project, run:"
echo "       bash $DEST_DIR/scripts/init.sh --name \"My Wiki\" --domain \"...\""
