#!/bin/bash
# Build duneopdet v10_26_00d05 with a chosen set of the per-bug patches (patches/per-bug), against dunesw v10_26_00d05.
# This is the build that the grid jobs of JOBSUB/submit_perbug.sh run (bundle: JOBSUB/make_bundle_perbug.sh).
#
#   PATCHES="A C N1 N2 F N4 N7.2 N7.3" scripts/build_perbug.sh     (~15 min with 12 cores; restarts itself inside the
#                                                                  SL7 container)
#
# Why v10_26_00d05: it is the first dunesw release with both fixes of James Shen (duneopdet PR #148, in d04, and dunecore
# PR #186, in d05), so the bugs B, D, E, N3 are fixed by the release itself. Only duneopdet is rebuilt: no per-bug
# patch touches dunecore. Each per-bug patch applies alone on v10_26_00d05 (and on develop).
#
# Steps:
#   1. mrb newDev in $DATA_DIR/perbugdev_<SET>   (SET = the patch ids joined by "+", or "all")
#   2. clone DUNE/duneopdet at tag v10_26_00d05 into srcs/
#   3. apply the patches of PATCHES, in the order given (each one checked with git apply --check first)
#   4. mrb install
#   5. the duneopdet unit test
#
# Steps 2-3 run only once per area: delete $DATA_DIR/perbugdev_<SET>/srcs/duneopdet to start again from a clean clone.
#
# Variables:
#   PATCHES=<ids>     ids of patches/per-bug/<id>-*.patch (default: all eight: A C N1 N2 N7.3 F N4 N7.2)
#   DATA_DIR=<dir>    where the mrb area goes (EDIT the default below; it must exist, it is not created)
#   NJ=<n>            parallel compile jobs (default 12)
#   SL7_HOST=<host>   wcgpu1 or dunegpvm (see env/in-sl7.sh)
#
# Logs, in the mrb area: newdev.log, uc.log, setenv.log, build.log, test.log; applied.txt lists the applied patches
# (one id per line; make_bundle_perbug.sh puts it in the tarball, and the job turns on the switches of these patches).

WORK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DATA_DIR=${DATA_DIR:-/exp/dune/app/users/rrazakam/FD-LE/data}      # EDIT: absolute path, must exist

ALL_IDS="A C N1 N2 N7.3 F N4 N7.2"
PATCHES=${PATCHES:-$ALL_IDS}
PATCH_DIR=$WORK_DIR/patches/per-bug

fail() {
  printf 'build_perbug.sh: %s\n' "$1" >&2
  exit "$2"
}

[ -d "$DATA_DIR" ] || fail "DATA_DIR=$DATA_DIR does not exist: edit DATA_DIR at the top of $0, or set it" 2

# every id must have exactly one patch file
for id in $PATCHES; do
  n=$(ls $PATCH_DIR/$id-*.patch 2> /dev/null | wc -l)
  [ "$n" = 1 ] || fail "patch id \"$id\": $n files $PATCH_DIR/$id-*.patch (ids: $ALL_IDS)" 2
done

if [ "$(tr ' ' '\n' <<< "$PATCHES" | sort | xargs)" = "$(tr ' ' '\n' <<< "$ALL_IDS" | sort | xargs)" ]; then
  SET=all
else
  SET=$(xargs <<< "$PATCHES" | tr ' ' '+')
fi

if [ -z "${APPTAINER_NAME:-}" ]; then
  PATCHES="$PATCHES" DATA_DIR=$DATA_DIR SL7_BINDS=$DATA_DIR SL7_SETUP=none exec $WORK_DIR/env/in-sl7.sh /bin/bash "$0" "$@"
fi

DUNE_VERSION=v10_26_00d05
DUNE_QUALIFIERS=e26:prof
MRB_AREA=$DATA_DIR/perbugdev_$SET
NJ=${NJ:-12}

printf 'patches:   %s\nmrb area:  %s\n' "$PATCHES" $MRB_AREA


# --- set up dunesw and mrb -------------------------------------------------------------------------------------------

source /cvmfs/dune.opensciencegrid.org/products/dune/setup_dune.sh > /dev/null 2>&1

setup dunesw $DUNE_VERSION -q $DUNE_QUALIFIERS > /dev/null 2>&1   || fail "dunesw $DUNE_VERSION setup failed" 3
setup mrb > /dev/null 2>&1
export MRB_PROJECT=larsoft


# --- 1. the mrb area -------------------------------------------------------------------------------------------------

mkdir -p $MRB_AREA
cd $MRB_AREA                                                       || fail "cannot enter $MRB_AREA" 3

if [ ! -d srcs ]; then
  mrb newDev -v $DUNE_VERSION -q $DUNE_QUALIFIERS -f > newdev.log 2>&1   || fail "mrb newDev failed (newdev.log)" 4
fi

source localProducts*/setup > /dev/null 2>&1


# --- 2-3. clone and patch (once) -------------------------------------------------------------------------------------

if [ ! -d srcs/duneopdet ]; then

  git clone -q -b $DUNE_VERSION https://github.com/DUNE/duneopdet.git srcs/duneopdet 2> /dev/null \
    || fail "git clone of duneopdet failed" 5

  rm -f applied.txt
  for id in $PATCHES; do
    patch_file=$(ls $PATCH_DIR/$id-*.patch)
    git -C srcs/duneopdet apply --check $patch_file                || fail "patch $patch_file does not apply" 6
    git -C srcs/duneopdet apply         $patch_file
    printf '%s\n' $id >> applied.txt
  done

  (cd srcs && mrb uc > ../uc.log 2>&1)                             || fail "mrb uc failed (uc.log)" 7
fi

{
  printf 'duneopdet %s, patches:\n' $DUNE_VERSION
  cat applied.txt
  git -C srcs/duneopdet status --porcelain
} > build-source.txt


# --- 4. build --------------------------------------------------------------------------------------------------------

mrbsetenv > setenv.log 2>&1                                        || fail "mrbsetenv failed (setenv.log)" 8

mrb i -j$NJ > build.log 2>&1
build_status=$?
printf 'build:     exit code %s   (%s/build.log)\n' $build_status $MRB_AREA
[ $build_status = 0 ] || exit $build_status


# --- 5. unit test ----------------------------------------------------------------------------------------------------

(cd $MRB_BUILDDIR/duneopdet && ctest --output-on-failure > $MRB_AREA/test.log 2>&1)
test_status=$?
printf 'unit test: exit code %s   (%s/test.log)\n' $test_status $MRB_AREA
exit $test_status
