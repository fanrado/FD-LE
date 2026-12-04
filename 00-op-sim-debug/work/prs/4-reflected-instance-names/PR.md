# SIPMOpSensorSim.fcl: "Reflected" instance names in the *_refl tables

**Base:** `develop` (4a3dd8f). One commit: `SIPMOpSensorSim.fcl` only. No output change.

Independent of the other SIPMOpSensorSim PRs (late-light reference, binomial detection, dark noise). They merge in any order.

# 1. Bug fix

**The fcl.**

```
xarapuca_ar_refl.InputTag:               "PDFastSim:reflected"      # L13
xarapuca_xe_xe10ppm_refl.InputTag:       "PDFastSimXe:reflected"    # L36
xarapuca_xetuned_xe10ppm_refl.InputTag:  "PDFastSimXe:reflected"    # L46
```

**What is wrong.**
- PDFastSim writes the instance `"Reflected"`, capital R (larsim `PDFastSimPAR_module.cc`, `PDFastSimPVS_module.cc`).
- art matches instance names exactly → `ProductNotFound`.
- `xarapuca_ar_refl` also asks for module `PDFastSim`; FD-VD calls it `PDFastSimAr`.

**The fix.** `"PDFastSimAr:Reflected"`, `"PDFastSimXe:Reflected"`.

# 2. Impact

- **Today:** none. No job uses these tables, and FD-VD runs `DoReflectedLight: false`.
- **Fix:** avoids a job failure once reflected light is turned on with these tables.

# 3. Test

- Not run: there is no reflected-light product in FD-VD jobs to test with.
- Checked in the code: the instance name in larsim PDFastSim.
- Checked the users: no fcl in dunesw, duneopdet, dunesim, dunecore, duneprototypes, dunereco, duneana v10_26_00d00.
