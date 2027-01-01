#!/bin/bash
# tools/tested.sh test: says whether GitHub has already tested the code that is here, with that workflow.
#   passed <run>    the same code passed, on some branch
#   running <run>   the same code is being tested now
#   none            neither
# The code itself is compared, so it doesn't matter how a commit got here. Only the documents that test.yml ignores don't count.
# It looks at the last 100 runs. Older code is simply tested again. Needs the full history, and gh.
set -euo pipefail
cd "$(dirname "$0")/.."
REPO=${GITHUB_REPOSITORY:-plulse/cli-touch}
RUNS=$(gh api "repos/$REPO/actions/workflows/$1.yml/runs?event=push&per_page=100" --jq '.workflow_runs[] | "\(if .status == "completed" then .conclusion else "running" end) \(.id) \(.head_sha)"')
same() { git cat-file -e "$1^{commit}" 2>/dev/null && git diff --quiet "$1" HEAD -- . ':(exclude)README.md' ':(exclude)CLAUDE.md' ':(exclude)CHANGELOG.md'; }
for want in success running; do
  while read -r s id c; do
    if [ "$s" = "$want" ] && same "$c"; then
      [ "$s" = running ] && echo "running $id" || echo "passed $id"
      exit
    fi
  done <<< "$RUNS"
done
echo none
