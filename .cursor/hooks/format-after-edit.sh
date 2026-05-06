#!/usr/bin/env bash
# afterFileEdit hook: formats and lints the edited file if it's TS/TSX/JS/JSON/MD.
# Fails open by default — formatting issues should not block the agent.

set -euo pipefail

input=$(cat)

if ! command -v jq >/dev/null 2>&1; then
  echo '{}' && exit 0
fi

file_path=$(echo "$input" | jq -r '.file_path // .path // .input.target_file // empty')

if [[ -z "$file_path" ]]; then
  echo '{}' && exit 0
fi

if [[ ! -f "$file_path" ]]; then
  echo '{}' && exit 0
fi

case "$file_path" in
  *.ts|*.tsx|*.js|*.jsx|*.json|*.md|*.mdx|*.css)
    if command -v pnpm >/dev/null 2>&1 && [[ -f "package.json" ]]; then
      pnpm exec prettier --write "$file_path" >/dev/null 2>&1 || true

      case "$file_path" in
        *.ts|*.tsx|*.js|*.jsx)
          pnpm exec eslint --fix "$file_path" >/dev/null 2>&1 || true
          ;;
      esac
    fi
    ;;
esac

echo '{}'
exit 0
