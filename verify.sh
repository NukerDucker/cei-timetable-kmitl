#!/usr/bin/env bash
# One command that proves this project still works. The app lives in app/.
set -uo pipefail
cd "$(dirname "$0")/app"
ran=0; fail=0
run() { echo "== $*"; "$@" || fail=1; ran=$((ran+1)); }

for s in test check typecheck; do
  node -e "process.exit('$s' in (require('./package.json').scripts||{})?0:1)" \
    && run npm run "$s" --silent
done

if [ "$ran" -eq 0 ]; then
  echo "verify.sh: no checks detected — put this project's real verify command here" >&2
  exit 2
fi
if [ "$fail" -ne 0 ]; then echo "verify.sh: FAILURES" >&2; exit 1; fi
echo "verify.sh: all checks passed"
