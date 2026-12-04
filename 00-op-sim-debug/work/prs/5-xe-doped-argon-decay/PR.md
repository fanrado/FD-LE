# FD-VD: argon slow decay time 502.23 ns with 10 ppm xenon

**Base:** `develop` (4a3dd8f). One commit, fcl only: `PDFastSim_dune.fcl`.

# 1. Bug fix

**The configuration.**
- `PDFastSimAr` (active volume) uses `dunevd_pdfastsim_par_ar`.
- `PDFastSimArExternal` (buffer) uses `dunevd_pdfastsim_pvs_ar_external`.
- Neither sets `ScintTimeTool`, so both inherit larsim's `ScintTimeLAr`: `SlowDecayTime: 1600.0` ns.

**What is wrong.**
- 1600 ns is the triplet lifetime of **pure** argon.
- With 10 ppm Xe the triplet also transfers to xenon (TauAX = 7320 ns·ppm, `ScintTimeXeDoping10ppm`):
  1/(1/1600 + 10/7320) = **502.23 ns**.
- The rest of the chain already uses 502.23 ns:
  - xenon light rises with 502.23 ns;
  - `SIPMOpSensorSim` keeps 0.31 = 502.23/1600 of the late argon light.
- Only the remaining argon light still decays with 1600 ns: it arrives too late.

**How to reproduce.**
- `config_dumper -P` on a Geant4 stage-1 file: both argon modules show `SlowDecayTime: 1600`.
- Rerun stage 1 with the fix as overrides:
  `physics.producers.PDFastSimAr.ScintTimeTool.SlowDecayTime: 502.23` (same for `PDFastSimArExternal`).
- Compare the MARLEY argon PE within 1 µs of the first PE on each OpDet.

**The fix.**

```
dunevd_pdfastsim_par_ar.ScintTimeTool.SlowDecayTime: 502.23
dunevd_pdfastsim_pvs_ar_external.ScintTimeTool.SlowDecayTime: 502.23
```

- Only the emission times change. Same random numbers: each slow photon's time is scaled by 502.23/1600.
- Photon counts unchanged, so the 0.31 in SIPMOpSensorSim stays.
- Xenon light unchanged: `pvs_xe_external` replaces the whole `ScintTimeTool`.
- Users: only `standard_g4_dunevd10kt.fcl`, always with 10 ppm Xe (dunesw v10_26_00d00).

# 2. Impact

- **Bug:** a 1 µs window or the OpHit finder sees too little of the neutrino light. The number of PE is right.
- **Fix:**
  - MARLEY argon PE within 1 µs: 70.6% → 88.3%;
  - all MARLEY PE (Ar + Xe) within 1 µs: 58.5% → 63.5%;
  - neutrino-flash OpHit PE: +5.7% (same noise);
  - number of PE: unchanged (+0.25%).

# 3. Test

- **Code:** dunesw v10_26_00d00 from CVMFS; the fix as job overrides in Geant4 stage 1.
- **Geometry:** FD-VD 1x8x14 (`dunevd10kt_1x8x14_3view_30deg`), 10 ppm Xe.
- **Events:** 20 solar-only (`prodmarley_solar_cc_flat_dunevd10kt_1x8x14_3view_30deg.fcl`).
- Before and after: the same generator output and seeds; stage 1 onwards rerun.

| Check | Result |
|---|---|
| `config_dumper -P` | 1600 → 502.23 on both argon modules |
| photon counts per OpDet | identical; xenon photons identical |
| MARLEY argon PE within 1 µs | 70.6% → **88.3%** |
| all MARLEY PE within 1 µs | 58.5% → 63.5% |
| neutrino-flash OpHit PE, full chain | +9.1% ± 3.3% (noise differs between runs) |
| same, re-digitised with the same noise* | **+5.7%** |
| number of MARLEY PE | 9,791 → 9,815 (+0.25%) |

\* The digitizer and the OpHit finder rerun standalone on the PE of both versions, with identical noise. This standalone run reproduces the stored OpHits of every event.

Not tested: mixed events (the argon light changes the same way); `fhicl-dump` of the patched fcl.

**Overlap with #156.** #156 reorders the `pvs_ar_external` lines, so git flags one line. The values do not conflict (#156 does not set `SlowDecayTime`). Whichever merges second needs a one-line rebase.
