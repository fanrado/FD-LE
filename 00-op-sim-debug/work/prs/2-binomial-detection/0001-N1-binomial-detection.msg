SIPMOpSensorSim: detect each photon with probability QE (binomial)

PhotonsToPE detects Poisson(QE * n * lateScale) photons from each SDP. n
(sdp.numPhotons) is already a Poisson draw made by PDFastSim, so this
second Poisson draw keeps the mean but gives a PE variance/mean of 1
instead of 1 - QE at fixed n, and can detect more photons than arrived.

Fix: new parameter BinomialQE (default true): draw Binomial(n, QE *
lateScale). false gives the previous behaviour.

FD-VD 1x8x14, 10 ppm Xe, 20 solar-only + 20 mixed events, 38 million
cells with one xenon photon (cross-talk 0.2): P(0 PE) 0.689 -> 0.627,
P(>= 2 PE) 10.6% -> 7.5%, PE variance/mean 1.50 -> 1.03. Total PE
unchanged (+-0.1%, random sign).
