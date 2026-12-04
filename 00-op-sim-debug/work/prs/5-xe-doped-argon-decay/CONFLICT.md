# If #156 is merged before this PR: resolving the conflict

## What conflicts

- One line: `dunevd_pdfastsim_pvs_ar_external.ScintTimeTool.SlowDecayTime: 502.23`.
- The `dunevd_pdfastsim_par_ar` line merges cleanly.
- Cause: #156 reorders the lines of the `dunevd_pdfastsim_pvs_ar_external` block. Our line sat between
  `DoSlowComponent` and `DoReflectedLight`, which are no longer neighbours.
- #156 does not set `SlowDecayTime`: our line is still needed.

## The rule

- Keep #156's block as it is.
- Add our line once, as the last line of the argon block: after `...DoReflectedLight:   false`, before `# Xe`.
- It must stay **above** `dunevd_1x8x14_pdfastsim_pvs_ar_external: @local::dunevd_pdfastsim_pvs_ar_external`.
  The copy only takes what is set before it.

## Steps

```bash
git fetch upstream                                   # upstream = DUNE/duneopdet
git checkout fdvd-light-5-xe-doped-argon-decay
git rebase upstream/develop
```

Git stops on `duneopdet/PhotonPropagation/PDFastSim_dune.fcl` with:

```
dunevd_pdfastsim_pvs_ar_external.DoSlowComponent:    true
<<<<<<< ...
dunevd_pdfastsim_pvs_ar_external.ScintTimeTool.SlowDecayTime: 502.23   # see dunevd_pdfastsim_par_ar
dunevd_pdfastsim_pvs_ar_external.DoReflectedLight:   false
=======
dunevd_pdfastsim_pvs_ar_external.DoFastComponent:    true
>>>>>>> ...
```

1. Replace everything from `<<<<<<<` to `>>>>>>>` with #156's line: `dunevd_pdfastsim_pvs_ar_external.DoFastComponent:    true`.
2. Add our line after `dunevd_pdfastsim_pvs_ar_external.DoReflectedLight:   false`, before `# Xe`.
3. Check and continue:

```bash
F=duneopdet/PhotonPropagation/PDFastSim_dune.fcl
grep -c -E '^(<<<<<<<|=======|>>>>>>>)' $F           # 0
grep -n -E 'SlowDecayTime|1x8x14_pdfastsim_pvs_ar_external' $F   # both SlowDecayTime lines above the 1x8x14 copy
git diff upstream/develop -- $F                      # 4 added lines: 2 comments + 2 SlowDecayTime
git add $F
git rebase --continue
git push --force-with-lease origin fdvd-light-5-xe-doped-argon-decay
```

## If this PR is merged first

#156 gets the conflict; Patrick Green resolves it. Ask him to keep our line by the rule above.

## Tested

2026-12-03: our patch on `develop` 4a3dd8f, then #156 (1c16b5b) merged into it. Git gives exactly the conflict above.
Resolved by the rule: our line at L174, the 1x8x14 copy at L209. Not tested: `fhicl-dump`.
