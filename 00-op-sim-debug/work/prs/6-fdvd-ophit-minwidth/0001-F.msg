opticaldetectormodules_dune.fcl: FD-VD OpHit MinWidth 30 samples

dunefdvd_ophit takes MinWidth 60 samples (0.96 us) from larana's
standard_algo_sipm: the OpHit finder drops pulses narrower than this as
noise. The simulated FD-VD single-PE pulse (standard_vddaphne: 10 ADC/PE,
13 ns front, 200 ns back) stays above pedestal + 1 ADC for 0.028 + 0.200 x
ln(10) = 0.49 us = 30 samples of 16 ns. A pulse needs about 11 PE arriving
together to be 60 samples wide, so smaller pulses give no OpHit and the
OpHit PE is undercounted.

Fix: dunefdvd_ophit.HitAlgoPset.MinWidth: 30. Other detectors unchanged.

FD-VD 1x8x14, 10 ppm Xe, all other fixes on, 30 events each: OpHit PE /
true PE 0.31 -> 0.49 (solar-only), 0.23 -> 0.38 (with radiological
background). opflash10ppm flashes per event 1.6 -> 4.6 (solar-only), about
5,500 -> 14,700 (with background), mostly single-OpHit flashes of a few
PE.
