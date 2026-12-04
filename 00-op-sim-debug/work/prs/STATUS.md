# FD-VD light simulation bugs: what is already done upstream, what we still submit

The 11 bugs of the 30 Nov 2026 talk ("FD-VD light simulation: potential bugs, impact and fixes"), with their rank
there, against DUNE/duneopdet and dunecore as of 2026-12-03 (duneopdet `develop` 4a3dd8f).

## Summary

| Status | Bugs |
|---|---|
| Fixed and merged upstream | B, D, E, N3 (James Shen) |
| Fixed in an open upstream PR | A (Pierre Granger, #157) |
| To submit (one PR per bug, folders here) | C, N1, N2, N4, F, plus N7.3 |
| Not submitted | N5 (waiting for expert input) |

Not in the talk's 11, but on the same list: N7.2 is fixed in the open PR #156 (Patrick Green); N7.3 has its own PR
(no output change).

## Bug by bug

| Rank | Bug | What is wrong | Status | Upstream / our folder |
|---|---|---|---|---|
| 1 | A | flash built from the wrong OpHits (time ranks stored as OpHit indices) | **open upstream PR** | duneopdet #157 (Pierre Granger, opened 2026-11-23): the same fix (`sorted[pos]`), without a switch, plus optional new flash settings (`dunefdvd_opflash_atmos`). We do not submit ours (it would conflict); we can support #157 with our validation: neutrino flash PE vs true PE correlation 0.09 → 0.80 in mixed events. |
| 2 | F | OpHit finder MinWidth 60 samples | **to submit** | `6-fdvd-ophit-minwidth`: `dunefdvd_ophit.HitAlgoPset.MinWidth: 30`. For discussion in the PR: MinWidth should follow the simulated pulse shapes, and the flash count rises about ×3. |
| 3 | B | overlapping focus ranges stored twice | **merged** | duneopdet #148 (James Shen), in v10_26_00d04 and later |
| 4 | C | late-light reference = first photon of the whole event | **to submit** | `1-late-light-reference`, switch `LateLightReference` (default `"Event"` = today's behaviour) |
| 5 | D | dark-count times in µs stored as ns | **merged** | duneopdet #148 (James Shen) |
| 6 | E | snippet start wraps around near tick 0 | **merged** | duneopdet #148 (James Shen) |
| 7 | N4 | residual argon light decays with 1.6 µs instead of 502 ns | **to submit** | `5-xe-doped-argon-decay`, on `develop`. One line conflicts with #156 in git; resolve it if asked (`CONFLICT.md`). |
| 8 | N2 | dark noise per sensor module, only on OpDets that saw light | **to submit** | `3-dark-noise-all-opdets`, switch `DarkNoiseAllOpDets` (default false); the 10 Hz once per OpDet needs a configuration choice (one module on, rate 0 in the others) |
| 9 | N1 | Poisson draw in the detection | **to submit** | `2-binomial-detection`, switch `BinomialQE` (default true) |
| 10 | N5 | 0.43 PE added to every OpHit (SPEShift) | **not submitted** | SPEShift stays 0.43 (origin unknown); SPEArea waits for expert input |
| 11 | N3 | DivRec credits a ns's PE to its first track (truth only) | **merged** | dunecore #186 (James Shen), in v10_26_00d05 and later |

The first dunesw release with all of James Shen's fixes is v10_26_00d05. Our grid jobs for the per-bug patches use it
(JOBSUB `submit_perbug.sh`).

## The 6 PRs to submit

| Folder | Bug | Files | Conflicts with open PRs |
|---|---|---|---|
| `1-late-light-reference` | C | `SIPMOpSensorSim_module.cc`, `SIPMOpSensorSim.fcl` | none |
| `2-binomial-detection` | N1 | `SIPMOpSensorSim_module.cc`, `SIPMOpSensorSim.fcl` | none |
| `3-dark-noise-all-opdets` | N2 | `SIPMOpSensorSim_module.cc`, `SIPMOpSensorSim.fcl` | none |
| `4-reflected-instance-names` | N7.3 | `SIPMOpSensorSim.fcl` | none |
| `5-xe-doped-argon-decay` | N4 | `PDFastSim_dune.fcl` | one line with #156 |
| `6-fdvd-ophit-minwidth` | F | `opticaldetectormodules_dune.fcl` | none |

The six are independent of each other: each is made from `develop`, and they merge with each other in any order. How
to make the branches, and the full conflict table: `README.md`. The PR texts: `PR.md` in each folder.

## Open upstream PRs we checked (2026-12-03)

| PR | Author | What | Relation to our bugs |
|---|---|---|---|
| #157 | Pierre Granger | Fix OpHit indexing in OpFlashFinderVerticalDrift | fixes A |
| #156 | Patrick Green | Semi-analytical light simulation updates for VD and HD 10kt (needs larsim #189, dunesw #272, dunecore #194) | fixes N7.2; one-line overlap with our N4 |
| #155 | mantheys | Waveform scaling to prevent overflow (`OpHitAlg_deco.cxx`) | none |
| #153 | lpaulucc | Saturation tools + PDVD config | none |
| #159 | lpaulucc | Updating engine for reproducibility (`OpDetDigitizerProtoDUNEVD`) | none |
