#!/usr/bin/env bash
# scaffold.sh — clone kita modules at their manifest-pinned SHAs into a new app dir.
#
# Usage:
#   ./scaffold.sh --list                              # show all 16 modules
#   ./scaffold.sh <app-name> <module...>              # scaffold an app
#
# Example:
#   ./scaffold.sh my-app kita-web kita-db kita-auth
#
# Requires: bash, git, gh (authenticated), python3.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

die() { echo "error: $*" >&2; exit 1; }

command -v git >/dev/null || die "git not found"
command -v gh >/dev/null || die "gh not found (needed for private repo clone auth)"
command -v python3 >/dev/null || die "python3 not found"
[ -f "$HERE/kita.json" ] || die "manifest not found: $HERE/kita.json"
[ -f "$HERE/manifest.py" ] || die "manifest.py not found next to scaffold.sh"

if [ "${1:-}" = "--list" ]; then
  python3 "$HERE/manifest.py" list
  exit 0
fi

[ $# -ge 2 ] || { echo "usage: $0 <app-name> <module...> | $0 --list" >&2; exit 1; }

APP_NAME="$1"; shift
MODULES=("$@")

# Validate module names against the manifest.
for m in "${MODULES[@]}"; do
  python3 "$HERE/manifest.py" has "$m" 2>/dev/null \
    || die "unknown module '$m' (run ./scaffold.sh --list)"
done

[ -e "$APP_NAME" ] && die "'$APP_NAME' already exists"

mkdir -p "$APP_NAME"
echo "scaffolding '$APP_NAME' with: ${MODULES[*]}"
echo

for m in "${MODULES[@]}"; do
  repo="$(python3 "$HERE/manifest.py" get "$m" repo)"
  sha="$(python3 "$HERE/manifest.py" get "$m" sha)"
  dest="$APP_NAME/$m"
  echo "--- $m @ ${sha:0:7}"
  # Fetch exactly the pinned SHA (shallow) — works on GitHub for reachable commits.
  git init -q "$dest"
  ( cd "$dest" \
    && git remote add origin "$repo" \
    && git fetch -q --depth 1 origin "$sha" \
    && git checkout -q FETCH_HEAD )
  echo "    -> $dest"
done

cat <<EOF

Done. '$APP_NAME/' now holds your modules at their manifest-pinned SHAs.

Next steps:
  1. cd $APP_NAME
  2. Read each module's README.md — adoption = copy *.template.* files,
     rename {{PLACEHOLDERS}}, prune what you don't need.
  3. Read the kita repo's AGENTS.md (the build-agent briefing) if you haven't.
  4. Reconcile overlapping schemas: kita-db is the source of truth for
     users (03_users.sql) and affiliates (09_affiliates.sql) — don't
     double-apply kita-auth's or kita-affiliate's standalone schemas.
  5. Build your product around the modules. Never edit modules in place;
     improvements that generalize go back upstream.

Happy building.
EOF
