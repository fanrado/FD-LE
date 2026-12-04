#!/bin/bash
# Make the branch of one PR in a clone of DUNE/duneopdet (or of your fork), one commit per patch, with your own git
# identity. Nothing is pushed.
#
#   ./make_branch.sh <duneopdet clone> <PR folder>
#   ./make_branch.sh ~/duneopdet 1-late-light-reference             # base: develop
#   ./make_branch.sh ~/duneopdet 5-xe-doped-argon-decay
#
# Each <NNNN>-*.patch is applied in order and committed with the message of the .msg file with the same NNNN (and the
# same bug id). Then push the branch to your fork and open the PR with the text of PR.md.

set -e
REPO=$1; PR=$2
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[ -d "$REPO/.git" ] && [ -d "$HERE/$PR" ] || { echo "usage: $0 <duneopdet clone> <PR folder>"; exit 2; }

cd "$REPO"
git fetch -q https://github.com/DUNE/duneopdet.git develop
PATCHES=$(ls "$HERE/$PR"/[0-9][0-9][0-9][0-9]-*.patch)
git checkout -q -b "fdvd-light-$PR" FETCH_HEAD
for patch in $PATCHES; do
  n=$(basename "$patch" | cut -d- -f1-2)                      # e.g. 0002-N1
  msg=$(ls "$HERE/$PR/$n"*.msg | head -n 1)
  git apply --index "$patch"
  git commit -q -F "$msg"
  git log --oneline -1
done
echo "branch fdvd-light-$PR ready (base develop); push it to your fork and open the PR with $HERE/$PR/PR.md"
