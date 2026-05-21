#!/usr/bin/env bash
# init.sh — first-run setup for a project bootstrapped from ai-workflow-starter.
# Replaces template placeholders, optionally links Vercel and creates the GitHub repo.

set -euo pipefail

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

bold() { printf "\033[1m%s\033[0m\n" "$1"; }
dim() { printf "\033[2m%s\033[0m\n" "$1"; }
green() { printf "\033[32m%s\033[0m\n" "$1"; }
red() { printf "\033[31m%s\033[0m\n" "$1" >&2; }

ask() {
  local prompt="$1"
  local default="${2:-}"
  local reply
  if [[ -n "$default" ]]; then
    read -r -p "$prompt [$default]: " reply
    echo "${reply:-$default}"
  else
    read -r -p "$prompt: " reply
    echo "$reply"
  fi
}

require_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    red "Missing required command: $1"
    red "Install it and re-run ./scripts/init.sh"
    exit 1
  fi
}

# ---------------------------------------------------------------------------
# Pre-flight
# ---------------------------------------------------------------------------

bold "ai-workflow-starter — first-run setup"
echo

require_cmd node
require_cmd pnpm
require_cmd git

if ! command -v vercel >/dev/null 2>&1; then
  dim "vercel CLI not found; install with: npm i -g vercel"
fi

if ! command -v gh >/dev/null 2>&1; then
  dim "gh CLI not found; install with: brew install gh"
fi

# ---------------------------------------------------------------------------
# Gather project info
# ---------------------------------------------------------------------------

PROJECT_NAME=$(ask "Project name (slug)" "$(basename "$PWD")")
PROJECT_DESC=$(ask "One-line description" "")
OWNER=$(ask "GitHub owner (user or org)" "$(gh api user --jq .login 2>/dev/null || echo '')")
REPO=$(ask "Repo name" "$PROJECT_NAME")
YEAR=$(date +%Y)

# ---------------------------------------------------------------------------
# Ensure a git repo exists (degit and zip downloads strip .git)
# ---------------------------------------------------------------------------

if [[ ! -d .git ]]; then
  bold "Initializing git repository..."
  git init --quiet
  git add -A
  green "  Repo initialized; all files staged."
fi

# ---------------------------------------------------------------------------
# Replace placeholders
# ---------------------------------------------------------------------------

bold "Replacing template placeholders..."

# macOS sed compatibility: detect and use the right -i syntax
if [[ "$(uname)" == "Darwin" ]]; then
  SED_INPLACE=(sed -i '')
else
  SED_INPLACE=(sed -i)
fi

git ls-files | while read -r f; do
  case "$f" in
    *.png|*.jpg|*.jpeg|*.gif|*.ico|*.woff*|*.ttf) continue ;;
  esac
  if grep -l -q '{{PROJECT_NAME}}\|{{PROJECT_DESCRIPTION}}\|{{OWNER}}\|{{REPO}}\|{{YEAR}}' "$f" 2>/dev/null; then
    "${SED_INPLACE[@]}" "s|{{PROJECT_NAME}}|${PROJECT_NAME}|g" "$f"
    "${SED_INPLACE[@]}" "s|{{PROJECT_DESCRIPTION}}|${PROJECT_DESC}|g" "$f"
    "${SED_INPLACE[@]}" "s|{{OWNER}}|${OWNER}|g" "$f"
    "${SED_INPLACE[@]}" "s|{{REPO}}|${REPO}|g" "$f"
    "${SED_INPLACE[@]}" "s|{{YEAR}}|${YEAR}|g" "$f"
  fi
done

green "  Placeholders replaced."

# ---------------------------------------------------------------------------
# Install dependencies
# ---------------------------------------------------------------------------

bold "Installing dependencies (pnpm install)..."
pnpm install
green "  Done."

# ---------------------------------------------------------------------------
# Create .env.local from .env.example
# ---------------------------------------------------------------------------

if [[ ! -f .env.local ]]; then
  cp .env.example .env.local
  dim "  Created .env.local from .env.example. Fill in the values manually after this script."
fi

# ---------------------------------------------------------------------------
# Vercel link
# ---------------------------------------------------------------------------

if command -v vercel >/dev/null 2>&1; then
  bold "Linking to Vercel..."
  if [[ ! -d ".vercel" ]]; then
    vercel link || dim "  Skipped Vercel link (you can run \`vercel link\` later)."
  else
    dim "  Already linked."
  fi
fi

# ---------------------------------------------------------------------------
# First commit
# ---------------------------------------------------------------------------

if [[ -z "$(git log --oneline 2>/dev/null)" ]]; then
  bold "Creating initial commit..."
  git add .
  git commit -m "chore: initial commit from ai-workflow-starter"
  green "  Done."
fi

# ---------------------------------------------------------------------------
# Optional GitHub repo creation
# ---------------------------------------------------------------------------

if command -v gh >/dev/null 2>&1; then
  GH_CHOICE=$(ask "Create the GitHub repo $OWNER/$REPO now? (Y/n)" "Y")
  if [[ "$GH_CHOICE" =~ ^[Yy]$ ]]; then
    gh repo create "$OWNER/$REPO" --private --source=. --remote=origin --push || dim "  Skipped (repo may already exist)."
  fi
fi

# ---------------------------------------------------------------------------
# Done
# ---------------------------------------------------------------------------

echo
green "Setup complete."
echo
bold "Next steps:"
echo "  1. Fill in .env.local with any service tokens you've added (see .env.example)."
echo "  2. Sync env vars to Vercel: see .cursor/skills/deploy-to-vercel/SKILL.md"
echo "  3. Start dev: pnpm dev"
echo "  4. Capture any setup quirks: see .cursor/skills/compound-learning/SKILL.md"
