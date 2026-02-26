#!/usr/bin/env bash
# scripts/release.sh
#
# Orchestrates a full release:
#   1. Computes the next version
#   2. Creates a release branch
#   3. Generates CHANGELOG.md via git-cliff
#   4. Commits and pushes the branch
#   5. Opens a GitHub PR with the changelog as body
#
# Callers are expected to have run preflight.sh beforehand.
#
# Usage:
#   ./scripts/release.sh <bump>
#
# Arguments:
#   bump   One of: patch | minor | major
#
# Environment:
#   RC     If set, passed through to next-version.sh for rc<N> suffix.
#
# Examples:
#   ./scripts/release.sh patch
#   RC=1 ./scripts/release.sh minor

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
CLIFF_CONFIG="${REPO_ROOT}/.cliff.toml"

# --- Args ---

BUMP="${1:-}"

if [[ -z "$BUMP" ]]; then
  echo "Usage: $0 <patch|minor|major>" >&2
  exit 1
fi

# --- Compute next version ---

NEXT_VERSION=$(RC="${RC:-}" "$SCRIPT_DIR/next-version.sh" "$BUMP")
TAG="v${NEXT_VERSION}"
BRANCH_NAME="release/${TAG}"

echo "→ version : $TAG"
echo "→ branch  : $BRANCH_NAME"

# --- Create release branch ---

git checkout -b "$BRANCH_NAME"

# Ensure we restore the original branch if anything goes wrong from here
cleanup() {
  local exit_code=$?
  if [[ $exit_code -ne 0 ]]; then
    echo "✗ Release failed — cleaning up branch '$BRANCH_NAME'" >&2
    git checkout main
    git branch -D "$BRANCH_NAME" 2>/dev/null || true
  fi
}
trap cleanup EXIT

# --- Generate CHANGELOG.md ---

echo "→ Generating CHANGELOG.md..."
git-cliff \
  --config  "$CLIFF_CONFIG" \
  --tag     "$TAG" \
  --output  "$REPO_ROOT/CHANGELOG.md"

# --- Commit and push ---

git add CHANGELOG.md
git commit -m "chore(release): ${TAG}"
git push origin "$BRANCH_NAME"

# --- Extract release notes for the PR body ---
#
# --latest   : only the section for this version
# --strip all: no header/footer, just the body — clean markdown for the PR

echo "→ Generating PR body..."
RELEASE_NOTES=$(git-cliff \
  --config "$CLIFF_CONFIG" \
  --tag    "$TAG" \
  --latest \
  --strip  all)

# --- Open GitHub PR ---

echo "→ Opening PR..."
gh pr create \
  --title "chore(release): ${TAG}" \
  --body  "$RELEASE_NOTES" \
  --base  main \
  --head  "$BRANCH_NAME" \
  --label release

# --- Return to main ---

git checkout main
git branch -D "$BRANCH_NAME"

echo "✓ Release PR opened for ${TAG}"
