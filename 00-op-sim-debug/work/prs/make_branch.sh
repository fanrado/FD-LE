#!/bin/bash
# Make the branch of one PR in a clone of DUNE/duneopdet (or of your fork), one commit per patch, with your own git
# identity. Nothing is pushed.
#
#   ./make_branch.sh <duneopdet clone> <PR folder> [base]
#   ./make_branch.sh ~/duneopdet 1-late-light-reference             # base: develop
#   ./make_branch.sh ~/duneopdet 5-xe-doped-argon-decay              # N4, against develop
#   ./make_branch.sh ~/duneopdet 5-xe-doped-argon-decay pr156        # N4 on top of #156: only if asked (CONFLICT.md)
#
# Each <NNNN>-*.patch is applied in order and committed with the message of the .msg file with the same NNNN (and the
# same bug id). Then push the branch to your fork and open the PR with the text of PR.md.

set -e
REPO=$1; PR=$2; BASE=${3:-develop}
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[ -d "$REPO/.git" ] && [ -d "$HERE/$PR" ] || { echo "usage: $0 <duneopdet clone> <PR folder> [develop|pr156]"; exit 2; }

cd "$REPO"
git fetch -q https://github.com/DUNE/duneopdet.git develop
if [ "$BASE" = pr156 ]; then
  git fetch -q https://github.com/DUNE/duneopdet.git pull/156/head
  PATCHES=$(ls "$HERE/$PR"/0001-*-after-PR156.patch)
else
  PATCHES=$(ls "$HERE/$PR"/[0-9][0-9][0-9][0-9]-*.patch | grep -v after-PR156)
fi
git checkout -q -b "fdvd-light-$PR" FETCH_HEAD
for patch in $PATCHES; do
  n=$(basename "$patch" | cut -d- -f1-2)                      # e.g. 0002-N1
  msg=$(ls "$HERE/$PR/$n"*.msg | head -n 1)
  git apply --index "$patch"
  git commit -q -F "$msg"
  git log --oneline -1
done
echo "branch fdvd-light-$PR ready (base $BASE); push it to your fork and open the PR with $HERE/$PR/PR.md"
