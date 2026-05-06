#!/usr/bin/env bash
# beforeShellExecution hook for `git commit`: runs typecheck and tests.
# Fails CLOSED — a broken commit is worse than a slow commit.

set -uo pipefail

input=$(cat)

if ! command -v jq >/dev/null 2>&1; then
  echo '{ "permission": "allow" }'
  exit 0
fi

command=$(echo "$input" | jq -r '.command // empty')

if [[ "$command" =~ --no-verify ]]; then
  echo '{
    "permission": "ask",
    "user_message": "This commit uses --no-verify. Confirm you want to skip the pre-commit checks (typecheck + tests).",
    "agent_message": "Pre-commit verification was bypassed via --no-verify."
  }'
  exit 0
fi

if [[ ! -f "package.json" ]]; then
  echo '{ "permission": "allow" }'
  exit 0
fi

if ! command -v pnpm >/dev/null 2>&1; then
  echo '{
    "permission": "ask",
    "user_message": "pnpm is not on PATH but the project uses it. Install pnpm or commit with --no-verify.",
    "agent_message": "pnpm missing; pre-commit verification skipped."
  }'
  exit 0
fi

if ! pnpm typecheck >/dev/null 2>&1; then
  echo '{
    "permission": "deny",
    "user_message": "Pre-commit typecheck failed. Run `pnpm typecheck` and fix the errors before committing.",
    "agent_message": "Blocked: typecheck failed. Run `pnpm typecheck` to see errors."
  }'
  exit 0
fi

if ! pnpm test --run >/dev/null 2>&1; then
  echo '{
    "permission": "deny",
    "user_message": "Pre-commit tests failed. Run `pnpm test` and fix the failures before committing.",
    "agent_message": "Blocked: test suite failed. Run `pnpm test` to see failures."
  }'
  exit 0
fi

echo '{ "permission": "allow" }'
exit 0
