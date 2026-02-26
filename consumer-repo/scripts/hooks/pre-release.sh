#!/usr/bin/env bash
# scripts/hooks/pre-release.sh
#
# Optional pre-release hook — runs inside the GitHub Actions release job
# BEFORE the git tag is created.
#
# Use this for project-specific steps such as:
#   - Bumping a version file (go.mod, package.json, pyproject.toml, etc.)
#   - Running code generation
#   - Validating the build
#
# The hook receives the version string as $1 (e.g. "v1.2.3" or "v1.2.3-rc1").
# Any non-zero exit code will abort the release.
#
# To enable this hook, uncomment 'pre-release-hook' in .github/workflows/release.yml.

set -euo pipefail

VERSION="${1:-}"

if [[ -z "$VERSION" ]]; then
  echo "Error: version argument is required" >&2
  exit 1
fi

echo "→ pre-release hook: $VERSION"

# Example for a Go project — uncomment and adapt as needed:
#
# echo "→ Updating go.mod version..."
# go mod tidy
# git add go.mod go.sum
# git commit -m "chore: tidy go.mod for $VERSION" || true
