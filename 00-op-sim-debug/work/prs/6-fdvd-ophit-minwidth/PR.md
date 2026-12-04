# FD-VD OpHit finder: MinWidth 30 samples

**Base:** `develop` (4a3dd8f). One commit, fcl only: `opticaldetectormodules_dune.fcl`, table `dunefdvd_ophit` (`ophit10ppm`). Other detectors unchanged.

# 1. Bug fix

**The configuration.**
- `dunefdvd_ophit` never sets `MinWidth`.
- It inherits larana's `standard_algo_sipm`: **`MinWidth: 60`** samples (0.96 µs).

**The code.** larana `AlgoSiPM::RecoPulse`
([L37-L125](https://github.com/LArSoft/larana/blob/v10_03_01/larana/OpticalDetector/OpHitFinder/AlgoSiPM.cxx#L37-L125)):
- a stretch starts and ends at pedestal + 1 ADC;
- it becomes an OpHit only if it reaches pedestal + 15 ADC **and** `t_end - t_start ≥ MinWidth` (L74).

**What is wrong.**
- `MinWidth` is a noise cut, but 60 is far wider than the FD-VD single-PE pulse.
- FD-VD pulse (`standard_vddaphne`): 10 ADC/PE, 200 ns decay.
  One PE stays above 1 ADC for 0.028 + 0.200 × ln 10 = 0.49 µs = **30 samples**.

| PE arriving together | 1 | 5 | 10 | 20 | 40 |
|---|---|---|---|---|---|
| width, no noise (samples) | 30 | 50 | 59 | 67 | 76 |
| width, with noise, median | 13 | 35 | 45 | 51 | 61 |

- So a pulse needs ~40 PE at once to pass 60 with noise.
- Light arriving a few PE at a time (argon slow light, xenon light) gives no OpHit.

**How to reproduce.**
- Rerun reco on a detsim file with `physics.producers.ophit10ppm.HitAlgoPset.MinWidth: 30`.
- Compare the OpHit PE with the true PE (`OpDetDivRec`).
- Example, one solar-only event: OpDet 149 receives 13 PE, no OpHit with 60.

**The fix.** `dunefdvd_ophit.HitAlgoPset.MinWidth: 30`, the single-PE width.

# 2. Impact

- **Bug:**
  - OpHits keep 33.8% of the neutrino light (solar-only), 22.7% of all light (mixed);
  - dim events are hit hardest: 4 of 20 solar-only events have no OpHit at all.
- **Fix:**
  - 49.6% (solar-only) and 36.7% (mixed);
  - noise OpHits do not rise: 0 (solar-only), 0.01% (mixed);
  - ~3 × more flashes (`opflash10ppm`), mostly single-OpHit flashes of a few PE. Flash thresholds and `SolarOpFlash` should be checked.

**For discussion.** MinWidth should follow the simulated pulse shapes. Today one shape for all channels, so one value. If FBK and HPK are simulated separately, use the measured spread of the single-PE width.

# 3. Test

- **Code:** dunesw v10_26_00d00; larana v10_03_01 (unchanged). MinWidth as a reco override.
- **Geometry:** FD-VD 1x8x14 (`dunevd10kt_1x8x14_3view_30deg`), 10 ppm Xe.
- **Events:** solar-only (`prodmarley_solar_cc_flat_dunevd10kt_1x8x14_3view_30deg.fcl`) and mixed = MARLEY + radiological background (`prodmarley_solar_cc_flat_radiological_decay0_dunevd10kt_1x8x14_3view_30deg.fcl`).
- Before and after: the same detsim output, only reco rerun.
- Other fixes on:
  - 20 + 5 events: digitizer fixes (#148) and binomial detection;
  - 30 + 30 events: also late light per track, dark noise on every OpDet, argon decay 502.23 ns, buffer xenon timing, flash finder index fix (#157).

| Events | MinWidth 60 → 30 |
|---|---|
| 20 solar-only | neutrino light in OpHits 33.8% → **49.6%** |
| 5 mixed | all light in OpHits 22.7% → **36.7%** |
| 20 solar-only / 5 mixed | noise OpHits 0 → 0 / 0.01% → 0.01% |
| 5 mixed | OpHits per event 10.6 k → 60.2 k |
| 30 solar-only / 30 mixed | OpHit PE / true PE 0.31 → 0.49 / 0.23 → 0.38 |
| 30 solar-only / 30 mixed | flashes per event 1.6 → 4.6 / ~5,500 → ~14,700 |
