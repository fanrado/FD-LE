# SIPMOpSensorSim: detect each photon with probability QE (binomial)

**Base:** `develop` (4a3dd8f). One commit: `SIPMOpSensorSim_module.cc`, `SIPMOpSensorSim.fcl`.
New parameter `BinomialQE`, default `true`. `false` = current code, bit for bit.

Independent of the other SIPMOpSensorSim PRs (late-light reference, dark noise, "Reflected" names). They merge in any order.

# 1. Bug fix

**The code.** `PhotonsToPE`,
[L290](https://github.com/DUNE/duneopdet/blob/4a3dd8f752798e34c0e9d8281b26895a687f013a/duneopdet/OpticalDetector/SIPMOpSensorSim_module.cc#L290):

```cpp
int nphot = fRandPoissPhot.fire(fQE * (double)sdp.numPhotons * lateScale);
```

**What is wrong.**
- `sdp.numPhotons` (N) = photons that arrived. PDFastSim already drew it from a Poisson.
- Each photon is detected or not: Binomial(N, q), q = QE × lateScale.
- The code draws a second Poisson(qN): right mean, wrong fluctuations.

| N fixed, q = 0.373 (xenon) | Poisson (current) | Binomial |
|---|---|---|
| P(0 detected \| N = 1) | 0.689 | 0.627 |
| P(≥ 2 detected \| N = 1) | 0.054 | **0** (impossible) |
| variance/mean of the PE (cross-talk 0.2) | 1.50 | 1.03 |

**How to reproduce.**
- Rerun detsim with `physics.producers.sipmXe10ppm.CrossTalk: 0`.
- Compare the `PDFastSimXe` BTR with the `sipmXe10ppm` DivRec, per (OpDet, ns, track).
- Current code: 5.4% of the one-photon cells have ≥ 2 PE. Impossible without cross-talk.

**The fix.** `BinomialQE: true` → `RandBinomial(N, min(1, q))`, on the same engine.

# 2. Impact

- **Bug:** PE fluctuations too large (spread × 1.20 at fixed photons). Mean light unchanged.
  Affects energy resolution from light and the efficiency for small signals.
- **Fix:** variance/mean 1.50 → 1.03. Total PE unchanged (±0.1%).
- New samples are not bit-identical to old ones (new random sequence).

# 3. Test

- **Code:** dunesw v10_26_00d00, duneopdet rebuilt with this change.
- **Geometry:** FD-VD 1x8x14 (`dunevd10kt_1x8x14_3view_30deg`), 10 ppm Xe.
- **Events:** solar-only (`prodmarley_solar_cc_flat_dunevd10kt_1x8x14_3view_30deg.fcl`) and mixed = MARLEY + radiological background (`prodmarley_solar_cc_flat_radiological_decay0_dunevd10kt_1x8x14_3view_30deg.fcl`).
- Before and after: the same Geant4 output, only `BinomialQE` changed.

| Events | Result |
|---|---|
| 20 solar-only + 20 mixed (38 M one-photon cells) | P(0 PE) 0.689 → 0.627; P(≥ 2 PE) 10.6% → 7.5%; variance/mean 1.50 → 1.03 |
| same | total PE ±0.1%, both signs |
| 20 solar-only + 5 mixed, `CrossTalk: 0` (4.3 M cells) | cells with more PE than photons: **232,169 (5.43%) → 0** |
