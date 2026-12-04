PDFastSim_dune.fcl: FD-VD argon slow decay time 502.23 ns with 10 ppm xenon

dunevd_pdfastsim_par_ar (PDFastSimAr, active volume) and
dunevd_pdfastsim_pvs_ar_external (PDFastSimArExternal, buffer volume) take
ScintTimeLAr from larsim, with the pure-argon SlowDecayTime 1600 ns. With
10 ppm xenon the argon triplet also decays by energy transfer to xenon
(TauAX = 7320 ns x ppm, the constant of ScintTimeXeDoping10ppm), so its
lifetime is 1/(1/1600 + 10/7320) = 502.23 ns. The rest of the FD-VD chain
already uses this: SIPMOpSensorSim keeps 0.31 (= 502.23/1600) of the slow
argon light, and the xenon light rises with 502 ns. Only the residual
argon light was emitted too late.

Fix: ScintTimeTool.SlowDecayTime: 502.23 in both configurations. All their
users (standard_g4_dunevd10kt.fcl) run with 10 ppm Xe.

FD-VD 1x8x14, 20 solar-only events, Geant4 stage 1 rerun with the same
random numbers: share of the neutrino's argon PE within 1 us of the first
PE 70.6% -> 88.3%; OpHit PE of the neutrino flash +5.7% (same noise);
number of PE unchanged (+0.25%).
