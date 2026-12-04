SIPMOpSensorSim.fcl: "Reflected" instance names, PDFastSimAr module label

PDFastSim writes its reflected-light products with the instance name
"Reflected" (capital R). The three *_refl configurations asked for
"reflected", and xarapuca_ar_refl for the module label PDFastSim, which
FD-VD calls PDFastSimAr. A job using them would find no input.

Fix: "Reflected", and PDFastSimAr for xarapuca_ar_refl.

No current job uses these configurations: no output change.
