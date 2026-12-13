Diesel / OME3 blend, 75 / 25 vol%
Test date: 3 December 2026

Engine:     Hatz 1D90E single-cylinder diesel, engine 2
Speed:      1500 rpm
Loads:      1.5, 3.0 and 4.5 bar IMEP
SOI sweep:  14 to 20 deg CA bTDC at each load (see list of runs below)
Group:      4CBLB10 Group 3

Files
- *_fdaq.txt / .mat : fast data, 0.2 deg CA resolution, 200 consecutive cycles
    column 1: crank angle [deg CA]
    column 2: cylinder pressure [bar] (not pegged, pegging done in post-processing)
    column 3: injector current signal [-]
- *_sdaq.txt / .mat : slow data, logged during the same 200 cycles
    column 1: fuel mass flow [g/s]
    column 2: intake temperature [C]
    column 3: exhaust temperature [C]
    column 4: intake pressure [bar]
    column 5: air mass flow [g/s] (NOT measured on engine 2: logged as a fixed value of 12.5 g/s)
- emissions.csv : exhaust gas analyser and smoke meter readings per run
  (not in the fdaq/sdaq files). CO, CO2, O2 in vol%, NOx in ppm, HC as shown
  on the analyser display, soot as FSN, lambda as shown by the analyser.

File names: <date>_<run number>_<label>_<load>_<SOI>_fdaq/sdaq

Runs 1 to 11 (load / SOI): 1-4 = 1.5 bar at 14/16/18/20, 5-8 = 3.0 bar at
14/16/18/20, 9-11 = 4.5 bar at 14/16/18. 4.5 bar at SOI 20 was not run.
Folder OME25_Photos: photos of the control panel, gas analyser and smoke
meter for every run (three photos per run, in run order).
