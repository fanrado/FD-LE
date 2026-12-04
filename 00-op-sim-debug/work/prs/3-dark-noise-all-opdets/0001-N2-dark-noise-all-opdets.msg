SIPMOpSensorSim: option to add dark noise to OpDets that saw no photon

produce calls AddDarkNoise only inside the loop over the input
OpDetBacktrackerRecords. PDFastSim writes a record only for an OpDet that
received a photon, so an OpDet that saw no light gets no dark counts.
Also, FD-VD runs four SIPMOpSensorSim instances (argon and xenon, active
and buffer volume) and each adds the full DarkNoiseRate (10 Hz).

Fix: new parameter DarkNoiseAllOpDets (default false = current behaviour).
true also adds dark noise to every OpDet of the geometry without a record.
To get the rate once per OpDet, set it in one instance and DarkNoiseRate:
0 in the others (not changed here).

FD-VD 1x8x14, 10 ppm Xe: in events with radiological background the rate
is 40 Hz on every OpDet, about 61-65 dark counts per event instead of
about 15; in solar-only events it is 0 Hz on the OpDets that saw no
photon.
