# Resolving the conflict of this PR (N4) with #156

## What conflicts

Only one line conflicts: `dunevd_pdfastsim_pvs_ar_external.ScintTimeTool.SlowDecayTime: 502.23`.
The other line (`dunevd_pdfastsim_par_ar.ScintTimeTool.SlowDecayTime`) merges cleanly.

The cause is text, not physics. #156 (Patrick Green) changes the spacing and the order of the lines in the
`dunevd_pdfastsim_pvs_ar_external` block:
- `DoSlowComponent` now comes before `DoFastComponent`;
- `DoReflectedLight` moves to the end of the block, before `# Xe`.

Our line was placed after `DoSlowComponent`, before `DoReflectedLight`. Those two lines are no longer next to each
other, so git cannot place it on its own. #156 does not set `SlowDecayTime`, so our line is still needed after #156.

## The rule for the resolution

Keep #156's block exactly as it is. Add our line once, as the **last line of the argon block**: after
`dunevd_pdfastsim_pvs_ar_external.DoReflectedLight:   false`, before `# Xe`.

The line must stay **above** `dunevd_1x8x14_pdfastsim_pvs_ar_external: @local::dunevd_pdfastsim_pvs_ar_external`.
That copy keeps only what was set before it, and dunesw #272 makes the 1x8x14 jobs use it.

The resolved block, which is the same as `0001-N4-after-PR156.patch`:

```
# Ar
dunevd_pdfastsim_pvs_ar_external:                    @local::standard_pdfastsim_pvs
dunevd_pdfastsim_pvs_ar_external.OnlyActiveVolume:   false
dunevd_pdfastsim_pvs_ar_external.IncludePropTime:    true
dunevd_pdfastsim_pvs_ar_external.SimulationLabel:    IonAndScintExternal
dunevd_pdfastsim_pvs_ar_external.DoSlowComponent:    true
dunevd_pdfastsim_pvs_ar_external.DoFastComponent:    true
dunevd_pdfastsim_pvs_ar_external.GeoPropTimeOnly:    false
dunevd_pdfastsim_pvs_ar_external.VUVTiming:	         @local::dunevd_vuv_timing_parameterization # use argon propogation time model.
dunevd_pdfastsim_pvs_ar_external.DoReflectedLight:   false
dunevd_pdfastsim_pvs_ar_external.ScintTimeTool.SlowDecayTime: 502.23   # see dunevd_pdfastsim_par_ar
# Xe
```

## Case 1: #156 is merged first, our PR is open (GitHub says "This branch has conflicts")

We resolve it on our branch.

```bash
cd <duneopdet clone>
git fetch upstream                                   # upstream = DUNE/duneopdet
git checkout fdvd-light-5-xe-doped-argon-decay
git rebase upstream/develop
```

The rebase stops on `duneopdet/PhotonPropagation/PDFastSim_dune.fcl` with:

```
dunevd_pdfastsim_pvs_ar_external.DoSlowComponent:    true
<<<<<<< ...
dunevd_pdfastsim_pvs_ar_external.ScintTimeTool.SlowDecayTime: 502.23   # see dunevd_pdfastsim_par_ar
dunevd_pdfastsim_pvs_ar_external.DoReflectedLight:   false
=======
dunevd_pdfastsim_pvs_ar_external.DoFastComponent:    true
>>>>>>> ...
dunevd_pdfastsim_pvs_ar_external.GeoPropTimeOnly:    false
```

Git may label the two sides differently. Identify them by their content, not by the labels.

1. Replace everything from `<<<<<<<` to `>>>>>>>` with #156's single line:
   `dunevd_pdfastsim_pvs_ar_external.DoFastComponent:    true`.
   This drops our `DoReflectedLight`, because #156 already has it at the end of the block.
2. Add our line after `dunevd_pdfastsim_pvs_ar_external.DoReflectedLight:   false`, before `# Xe`, as in the block
   above.
3. Check, then continue:

```bash
F=duneopdet/PhotonPropagation/PDFastSim_dune.fcl
grep -c -E '^(<<<<<<<|=======|>>>>>>>)' $F           # 0: no markers left
grep -n -E 'SlowDecayTime|DoReflectedLight|1x8x14_pdfastsim_pvs_ar_external' $F
#   expect: par_ar SlowDecayTime once; pvs_ar_external DoReflectedLight once, then our SlowDecayTime line right
#   after it; the 1x8x14_pdfastsim_pvs_ar_external copy BELOW both SlowDecayTime lines
git diff upstream/develop -- $F                      # exactly 4 added lines: 2 comments + 2 SlowDecayTime
git add $F
git rebase --continue
git push --force-with-lease origin fdvd-light-5-xe-doped-argon-decay
```

A shortcut, with the same result: start the branch again from the new develop with the after-#156 patch.

```bash
git checkout -B fdvd-light-5-xe-doped-argon-decay upstream/develop
git apply --index <FD-LE>/00-op-sim-debug/work/prs/5-xe-doped-argon-decay/0001-N4-after-PR156.patch
git commit -F <FD-LE>/00-op-sim-debug/work/prs/5-xe-doped-argon-decay/0001-N4.msg
git push --force-with-lease origin fdvd-light-5-xe-doped-argon-decay
```

If #156 changed again before it was merged, the shortcut patch may not apply. Then use the rebase above.

Optional, in the SL7 container with dunesw set up and the new fcl on `FHICL_FILE_PATH`: check that both buffer
configurations get 502.23.

```bash
cat > n4check.fcl <<'EOF'
#include "PDFastSim_dune.fcl"
a: @local::dunevd_pdfastsim_pvs_ar_external
b: @local::dunevd_1x8x14_pdfastsim_pvs_ar_external
EOF
fhicl-dump n4check.fcl | grep SlowDecayTime     # both 502.23
```

## Case 2: our PR is merged first, #156 is still open

#156 then shows the conflict, and Patrick Green resolves it on his branch. Leave a comment on #156 so the line is
not lost:

> Our N4 PR (#<number>) added `dunevd_pdfastsim_pvs_ar_external.ScintTimeTool.SlowDecayTime: 502.23` to the argon
> buffer block, which #156 reorders. When you rebase, please keep it as the last line of the
> `dunevd_pdfastsim_pvs_ar_external` block (after `DoReflectedLight`, before `# Xe`), above the
> `dunevd_1x8x14_pdfastsim_pvs_ar_external` copy, so the 1x8x14 configuration inherits it.

After #156 is merged, check upstream `develop` with the `grep` of Case 1. If the line was lost, open a one-line
follow-up PR using `0001-N4-after-PR156.patch`.

## Tested

On 2026-12-03 we simulated Case 1 (in a worktree of `tmp/patchsplit/base`): our patch on `develop`
4a3dd8f, with #156 (1c16b5b) merged into it.
- The conflict is the one shown above, the only one.
- Resolving it by the rule gives a `PDFastSim_dune.fcl` identical to #156 + `0001-N4-after-PR156.patch`.
- Our line ends at line 174, the 1x8x14 copy at line 209.

Not tested: `fhicl-dump`.
