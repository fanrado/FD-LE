# SIPMOpSensorSim: option to count late light from the first photon of each track

**Base:** `develop` (4a3dd8f). One commit: `SIPMOpSensorSim_module.cc`, `SIPMOpSensorSim.fcl`.
New parameter `LateLightReference`, default `"Event"`: the default output does not change.

Independent of the other SIPMOpSensorSim PRs (binomial detection, dark noise, "Reflected" names). They merge in any order.

# 1. Bug fix

**The code.** `PhotonsToPE`
([L261-L306](https://github.com/DUNE/duneopdet/blob/4a3dd8f752798e34c0e9d8281b26895a687f013a/duneopdet/OpticalDetector/SIPMOpSensorSim_module.cc#L261-L306)),
called once per OpDet with its `OpDetBacktrackerRecord` (BTR):

```cpp
double firstTime = btr.timePDclockSDPsMap()[0].first;          // L269: first photon of the whole BTR
...
if (time > firstTime + fLateLightBoundary)                     // L282: later than 10 ns
  lateScale = fLateLightCorrection;                            // L283: x 0.31 (10 ppm Xe)
```

**What is wrong.**
- The BTR holds every photon of the event on that OpDet, from every interaction.
- So the reference is the first photon of the **event**, not of the interaction.
- Solar-only event: one interaction, the reference is right.
- With radiological background (±4.25 ms): the first photon comes from a decay ms before the neutrino.
  All neutrino light, prompt included, is then "late" and scaled by 0.31.

Example: an electron gives 40 photons on one OpDet → 8.77 PE on average. Add one Ar-39 photon 4.2 ms earlier → 5.44 PE (−38%).

**How to reproduce** (mixed event):
- per OpDet, compare the first time of the `PDFastSimAr` BTR with the first time of the MARLEY tracks;
- e.g. our mixed event 4, OpDet 178: first photon at −4242.1 µs, from an Ar-39 decay;
- MARLEY argon PE (`sipmAr10ppm` DivRec) / MARLEY argon photons (BTR) = 0.136, the "every photon is late" value.

**The fix.** `LateLightReference`:
- `"Event"` (default): current behaviour, bit for bit;
- `"Track"`: each photon is compared with the first photon of its own track on the OpDet.

Note for the PDS group: per track keeps more light than per interaction would (+20% in solar-only events, which have no bug). Hence the default `"Event"`.

# 2. Impact

| MARLEY argon PE per photon | solar-only | mixed |
|---|---|---|
| current code | 0.188 | **0.138** |
| `"Track"` | 0.225 | 0.210 |

- **Bug:** any sample with background (solar, supernova) loses ~1/3 of the neutrino's argon light. The background light too.
- **Fix:** all PE of the sensor simulation in mixed events +20.6%.

# 3. Test

- **Code:** dunesw v10_26_00d00, duneopdet rebuilt with this change.
- **Geometry:** FD-VD 1x8x14 (`dunevd10kt_1x8x14_3view_30deg`), 10 ppm Xe.
- **Events:** solar-only (`prodmarley_solar_cc_flat_dunevd10kt_1x8x14_3view_30deg.fcl`) and mixed = MARLEY + radiological background (`prodmarley_solar_cc_flat_radiological_decay0_dunevd10kt_1x8x14_3view_30deg.fcl`).
- Before and after: the same Geant4 output, only `LateLightReference` changed.

| Events | Result |
|---|---|
| 20 solar-only + 20 mixed | MARLEY argon PE per photon: solar-only 0.188 → 0.225, mixed 0.138 → 0.210 |
| 20 mixed | all PE: 23,435,770 → 28,263,680 (+20.6%) |
| 5 mixed | 280 of 280 OpDets seeing the neutrino have their first photon from the background |
| 40 | `"Event"` identical to the current code; xenon modules unchanged with `"Track"` |
