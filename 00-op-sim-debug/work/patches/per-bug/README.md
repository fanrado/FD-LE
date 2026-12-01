# One patch per bug, for the duneopdet pull requests

Each patch fixes one bug, against DUNE/duneopdet `develop` (4a3dd8f, 2026-11-30). Each also applies to the tags
v10_26_00d00 and v10_26_00d05 (the release the grid jobs use: `../../scripts/build_perbug.sh`, JOBSUB
`submit_perbug.sh`). None needs another patch, including the fixes James Shen already merged upstream (B, D, E, N3).

| Patch | Bug | Files | Kind |
|---|---|---|---|
| `A-flash-stores-ophit-indices.patch` | A: flashes built from the wrong OpHits | OpFlashFinderVerticalDrift(.fcl, _module.cc), opticaldetectormodules_dune.fcl | code, switch `StoreHitIndices` (default true) |
| `F-fdvd-ophit-minwidth-30.patch` | F: OpHit finder MinWidth 60 | opticaldetectormodules_dune.fcl (`dunefdvd_ophit` only) | config |
| `C-late-light-reference-per-track.patch` | C: late-light reference = first photon of the event | SIPMOpSensorSim(.fcl, _module.cc) | code, switch `LateLightReference` (default "Event" = legacy) |
| `N1-binomial-detection.patch` | N1: Poisson draw in the detection | SIPMOpSensorSim(.fcl, _module.cc) | code, switch `BinomialQE` (default true) |
| `N2-dark-noise-all-opdets.patch` | N2: dark noise only on OpDets with light | SIPMOpSensorSim(.fcl, _module.cc) | code, switch `DarkNoiseAllOpDets` (default false = legacy) |
| `N4-xe-doped-argon-slow-decay-502ns.patch` | N4: argon slow decay 1600 ns with 10 ppm Xe | PDFastSim_dune.fcl (`dunevd_pdfastsim_par_ar`, `dunevd_pdfastsim_pvs_ar_external`) | config |
| `N7.2-buffer-xe-light-timing.patch` | N7.2: buffer Xe light timing | PDFastSim_dune.fcl (`dunevd_pdfastsim_pvs_xe_external`) | config |
| `N7.3-reflected-instance-names.patch` | N7.3: "reflected" instance names | SIPMOpSensorSim.fcl | config, no output change |

N5 has no patch: SPEShift stays 0.43, and SPEArea is waiting for expert input.

The defaults are those of `../duneopdet-bug-fixes.patch`: LateLightReference "Event" and DarkNoiseAllOpDets false
keep the legacy behaviour. The evaluation (`scripts/eval_switches.sh`) sets them to "Track" and true.

N4 (checked in dunesw v10_26_00d00): `dunevd_pdfastsim_par_ar` and `dunevd_pdfastsim_pvs_ar_external` are used only by
`standard_g4_dunevd10kt.fcl`, which always runs them with PDFastSimXe, so all their users are 10 ppm Xe. Other
repositories were not checked.

## Tests (clean clone, tmp/patchsplit)

- Each patch alone: `git apply --check` passes on develop and on v10_26_00d00.
- As separate branches from develop: all 28 pairs merge with no conflict, and all eight merge together. The merged
  tree holds every line each patch adds.
- One after the other with `git apply --3way`, in either order: no conflict, same tree as the merge.
  Plain `git apply` or `patch` one after the other fails for C, N1 and N2, because their context lines are each
  other's neighbours. Use git branches or `--3way`.
- C, N1 and N2 add their lines at different places in SIPMOpSensorSim, at least one unchanged line apart, so that
  git can merge them.
- Not tested: compiling and running. The code is the same as in `../duneopdet-bug-fixes.patch`, which was built and
  run for the evaluation; only where the lines sit changed. The fcl changes were not run through fhicl-dump.

## Which ones touch the same files

- SIPMOpSensorSim: C, N1, N2, N7.3. The physics also meets: N1 draws with probability QE × lateScale, and C sets
  lateScale.
- opticaldetectormodules_dune.fcl: A (`protodunevd_opflash`) and F (`dunefdvd_ophit`), different blocks.
- PDFastSim_dune.fcl: N4 (argon) and N7.2 (xenon buffer).
