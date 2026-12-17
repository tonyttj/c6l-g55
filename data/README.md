# Engine data

All runs at 1500 rpm, Engine 1 unless stated. Load = IMEP [bar], SOI = start of injection [deg before TDC].

## measurements/

One folder per test day (`Group_Fuel_Engine_Date`). Each run has two files:

- `_fdaq.txt`: crank angle [deg], cylinder pressure [bar], injector current [A]
- `_sdaq.txt`: fuel flow [g/s], intake T [C], exhaust T [C], intake p [bar], air flow [g/s]

| Folder | Fuel | Runs |
|---|---|---|
| G55_B7_Engine1_2026-11-23 | B7 diesel | 6 |
| G55_B7_Engine1_2026-12-02 | B7 diesel | 2 (no analyser values, not used) |
| G55_B7-OME12.5_Engine1_2026-12-02 | B7 + 12.5 vol% OME3 | 6 |
| G55_B7-OME8_Engine1_2026-12-09 | B7 + 8 vol% OME3 | 6 |
| G51_VPower_Engine1_2026-12-11 | Shell V-Power (group 51, files named B7V5) | 9 (1.5 bar SOI 14/16/18/21, 3 bar SOI 14/16/18, 4.5 bar SOI 14; run 4 repeat not used) |
| G21_HVO_Engine1_2026-11-26 | HVO (from group 21) | 8 |
| G3_B7-OME25_Engine2_2026-12-03 | B7 + 25 vol% OME3 (group 3, Engine 2) | 11 (air flow not measured; analyser values in emissions.csv) |

On 2 Dec the wrong fuel was typed in the lab, so those files were renamed. The old names are in `ORIGINAL_FILENAMES.csv`.

## analyser_photos/

Photos of the exhaust gas analyser, same folder names as above.

## calibration/

Coriolis calibration data, used for the air flow error.
