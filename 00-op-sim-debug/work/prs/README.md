# Pull requests to DUNE/duneopdet

The fixes in `../patches/per-bug`, one PR per bug, checked against duneopdet `develop` (4a3dd8f) and the
open PRs on 2026-12-03.

## Already in an upstream PR: not submitted again

| Bug | Upstream | Note |
|---|---|---|
| A: flashes built from the wrong OpHits | **#157** (Pierre Granger, open) | The same fix (`sorted[pos]`), without a switch, plus new optional flash settings. Our `A` patch conflicts with it. Instead, support #157 with our validation: correlation of the neutrino flash PE with the true PE, 0.09 → 0.80 (mixed events). |
| N7.2: buffer xenon light at the argon speed | **#156** (Patrick Green, open) | #156 sets `dunevd_pdfastsim_pvs_xe_external.VUVTiming: @local::dunevd_xe_timing_geo`, our fix. Our `N7.2` patch conflicts with it. |
| B, D, E, N3 | #148, dunecore #186 (James Shen, merged) | In v10_26_00d05 and later. |

## To submit: one PR per bug

| Folder | Bug | Files |
|---|---|---|
| `1-late-light-reference` | C: late light counted from the first photon of the whole event | `SIPMOpSensorSim_module.cc`, `SIPMOpSensorSim.fcl` |
| `2-binomial-detection` | N1: photon detection is a second Poisson draw | `SIPMOpSensorSim_module.cc`, `SIPMOpSensorSim.fcl` |
| `3-dark-noise-all-opdets` | N2: dark noise only on OpDets that saw light, once per module | `SIPMOpSensorSim_module.cc`, `SIPMOpSensorSim.fcl` |
| `4-reflected-instance-names` | N7.3: "reflected" instead of "Reflected" (no output change) | `SIPMOpSensorSim.fcl` |
| `5-xe-doped-argon-decay` | N4: argon slow decay 1600 ns with 10 ppm Xe | `PDFastSim_dune.fcl` |
| `6-fdvd-ophit-minwidth` | F: OpHit finder MinWidth 60 | `opticaldetectormodules_dune.fcl` |

N5 is not submitted (SPEShift stays 0.43; SPEArea waits for expert input).

Each folder has one patch (`0001-<bug>-*.patch`), against `develop`, its commit message (`.msg`) and `PR.md`, the PR
text. The four SIPMOpSensorSim PRs touch the same files but are separate PRs: each is made from `develop` on its own,
and they merge with each other in any order.

## Conflicts (git merge of the branches, tested 2026-12-03)

Each branch merged with each other branch and with each open PR:

| | #153 | #155 | #156 | #157 | #159 | the 5 other branches |
|---|---|---|---|---|---|---|
| 1 C | ok | ok | ok | ok | ok | ok |
| 2 N1 | ok | ok | ok | ok | ok | ok |
| 3 N2 | ok | ok | ok | ok | ok | ok |
| 4 N7.3 | ok | ok | ok | ok | ok | ok |
| 5 N4 | ok | ok | **1 line** | ok | ok | ok |
| 6 F | ok | ok | ok | ok | ok | ok |

All six branches also merge together.

- 5 N4 and #156: #156 reorders the `dunevd_pdfastsim_pvs_ar_external` block. We submit the version on `develop`
  (`0001-N4-on-develop.patch`); if asked to resolve the conflict, see `5-xe-doped-argon-decay/CONFLICT.md`
  (`0001-N4-after-PR156.patch` is the resolved version).
- Every patch also applies to v10_26_00d05 (the release of the grid jobs, JOBSUB `submit_perbug.sh`).

## Making a branch

```bash
./make_branch.sh <duneopdet clone> 1-late-light-reference          # base: develop
./make_branch.sh <duneopdet clone> 2-binomial-detection
./make_branch.sh <duneopdet clone> 3-dark-noise-all-opdets
./make_branch.sh <duneopdet clone> 4-reflected-instance-names
./make_branch.sh <duneopdet clone> 5-xe-doped-argon-decay
./make_branch.sh <duneopdet clone> 6-fdvd-ophit-minwidth
```

It fetches `develop`, makes `fdvd-light-<folder>`, and commits the patch with its message and your git
identity. Then push to your fork and open the PR with `PR.md`. Fetch `develop` again just before submitting: the
tests above are for 4a3dd8f.

Not tested on these branches: building and running against v11. The same code was built and run with v10_26_00d00
(the evaluation build).
