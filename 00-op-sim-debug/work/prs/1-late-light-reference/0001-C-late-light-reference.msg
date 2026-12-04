SIPMOpSensorSim: option to count late light from the first photon of each track

PhotonsToPE scales argon photons arriving more than LateLightBoundary
(10 ns) after a reference time by LateLightCorrection (0.31 for 10 ppm Xe).
The reference is the first photon on the OpDet in the whole event (the
earliest time of the OpDetBacktrackerRecord). In an event with radiological
background (+-4.25 ms), that photon comes from a decay milliseconds before
the neutrino, so all argon light of every later interaction, prompt light
included, is scaled by 0.31. The loop meant to find the earliest time also
read only element [0] at every step.

Fix: new parameter LateLightReference. "Event" (default) keeps the current
behaviour; "Track" counts late light from the first photon of the same
track on the OpDet. The loop now reads each time.

FD-VD 1x8x14, 10 ppm Xe, MARLEY argon light, PE per photon: 0.188 in 20
solar-only events, 0.138 in 20 events with radiological background
("Event"), 0.210 with "Track".
