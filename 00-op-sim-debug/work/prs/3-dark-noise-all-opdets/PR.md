# SIPMOpSensorSim: option to add dark noise to OpDets that saw no photon

**Base:** `develop` (4a3dd8f). One commit: `SIPMOpSensorSim_module.cc`, `SIPMOpSensorSim.fcl`.
New parameter `DarkNoiseAllOpDets`, default `false`: the default output does not change.

Independent of the other SIPMOpSensorSim PRs (late-light reference, binomial detection, "Reflected" names). They merge in any order.

# 1. Bug fix

**The code.** `produce`,
[L242-L255](https://github.com/DUNE/duneopdet/blob/4a3dd8f752798e34c0e9d8281b26895a687f013a/duneopdet/OpticalDetector/SIPMOpSensorSim_module.cc#L242-L255):

```cpp
for (auto const& btr : *btr_handle) {                        // only OpDets with a BTR
  ...
  if (fDarkNoiseRate > 0.0) AddDarkNoise(DivRecPlusNoise);   // L250
}
```

**What is wrong.**
1. **Only OpDets that saw light get dark noise.** PDFastSim creates a BTR with the first photon. No photon → no BTR → no dark count, and no waveform.
2. **Each module adds the full rate.** FD-VD runs four SIPMOpSensorSim modules (Ar, Xe, Ar buffer, Xe buffer). Each adds 10 Hz (`DarkNoiseRate`, fcl L8).

| | current | intended |
|---|---|---|
| OpDet with no photon | 0 Hz | 10 Hz |
| OpDet with photons in n modules | n × 10 Hz | 10 Hz |
| mixed event (all OpDets lit in all 4 modules) | 40 Hz | 10 Hz |

**How to reproduce.**
- Count dark counts (DivRec entries with track ID 0) per OpDet and module.
- Compare with the OpDets that have a BTR in that module's input.
- Current code: no dark count ever on an OpDet without a BTR.

**The fix.** `DarkNoiseAllOpDets: true` adds dark noise to every OpDet without a BTR.
To get 10 Hz once per OpDet, use it in one module and set the rate to 0 in the others:

```
physics.producers.sipmXe10ppm.DarkNoiseAllOpDets: true
physics.producers.sipmAr10ppm.DarkNoiseRate:      0
physics.producers.sipmAr10ppmExt.DarkNoiseRate:   0
physics.producers.sipmXe10ppmExt.DarkNoiseRate:   0
```

The job configuration is not changed here: per OpDet or per channel, and the rate, are for the PDS group to choose.

# 2. Impact

- **Bug, solar-only:** 34% of the OpDets get no dark noise; bright OpDets get 25 Hz.
- **Bug, mixed:** 40 Hz on every OpDet, 4 × too much.
- Today little effect on OpHits: a 1-PE pulse is too narrow for `MinWidth: 60`. With a smaller MinWidth, dark counts make OpHits.
- **Fix:** 10 Hz once on every OpDet.

# 3. Test

- **Code:** dunesw v10_26_00d00, duneopdet rebuilt with this change. Dark-count times in ns in both runs (bug fixed in #148).
- **Geometry:** FD-VD 1x8x14 (`dunevd10kt_1x8x14_3view_30deg`), 10 ppm Xe.
- **Events:** solar-only (`prodmarley_solar_cc_flat_dunevd10kt_1x8x14_3view_30deg.fcl`) and mixed = MARLEY + radiological background (`prodmarley_solar_cc_flat_radiological_decay0_dunevd10kt_1x8x14_3view_30deg.fcl`).
- Before and after: the same Geant4 output, only the dark-noise parameters changed.

| Events | Current code | With the fix (configuration above) |
|---|---|---|
| 20 solar-only + 5 mixed | 0 dark counts on OpDets without a BTR | |
| 20 solar-only | 63 of 184 OpDets per event without dark noise | 312 dark counts (305 expected at 10 Hz) |
| mixed 0 and 4 | 71 and 59 dark counts | 13 and 15 (15.25 expected) |
| solar 0, 1 + mixed 0, 4, `DarkNoiseAllOpDets: false` | identical DivRecs and waveforms | |
