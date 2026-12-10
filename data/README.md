# Engine data

All engine runs are at 1500 rpm. Load is IMEP in bar (1.5, 3 or 4.5); start of injection (SOI) is in degrees before TDC.

## measurements/

One folder per test day: `Group_Fuel_Engine_Date`.

| Folder | Group | Fuel | Engine | Runs |
|---|---|---|---|---|
| G55_B7_Engine1_2026-11-23 | 55 | B7 diesel | 1 | 6: 1.5 bar at SOI 14/17/21, 3 bar at 14/17, 4.5 bar at 14 |
| G55_B7_Engine1_2026-12-02 | 55 | B7 diesel | 1 | 2: 1.5 bar at SOI 14 and 17 (no analyser values) |
| G55_B7-OME12.5_Engine1_2026-12-02 | 55 | B7 + 12.5 vol% OME3 | 1 | 6: same points as 23 Nov |
| G55_B7-OME8_Engine1_2026-12-09 | 55 | B7 + 8 vol% OME3 (OME 92/8) | 1 | 6: same points as 23 Nov |
| G55_VPower_Engine1_2026-12-10 | 55 | Shell V-Power | 1 | none yet (placeholder) |
| G21_HVO_Engine1_2026-11-26 | 21 | HVO | 1 | 8: 1.5/3/4.5 bar at SOI 14/15, 1.5/3 bar at 17 |

Every run has two files:

- `..._fdaq.txt`: fast data per crank angle: crank angle [deg], cylinder pressure [bar], injector current [A].
- `..._sdaq.txt`: slow data: fuel flow [g/s], intake temperature [C], exhaust temperature [C], intake pressure [bar], air flow [g/s].

File names are as the lab software saved them: date, run number, then fuel, load and SOI in whatever order that group typed them. Group 21 data come from the Canvas discussion "Experiment Data Repository".

The 2 Dec files had the wrong fuel typed in the lab. Runs 0-1 (typed OME12.5) are plain B7 diesel; they have no analyser values. Runs 2-7 (typed OME25) are the 12.5 vol% OME blend. These files were renamed; `ORIGINAL_FILENAMES.csv` in each 2 Dec folder gives the old names and the reason.

## analyser_photos/

Photos of the exhaust gas analyser and the lab screen, same folder names as above.

- G21_HVO: two photos per run, named `<load>bar<SOI>_<n>.jpg`.
- G55_B7-OME12.5: per run an emissions photo (`Em_`), a pressure screen (`pressure_`) and a values screen (`val_`), named `<load>_<SOI>`.
- G55_B7-OME8: `Em_` and `pressure_` photos per run.
- G55_VPower: empty for now.

Missing: lambda and FSN for the 23 Nov run at SOI 14, 3 bar, and all V-Power data (10 Dec).

## calibration/

`Corioli_calibration_data_final.xlsx`: calibration data (Canvas), used in the code for the air flow fit and its error.

## course_example/

Files from the course: `ExampleDataSet.txt` (example engine measurement) and `NasaThermalDatabase.mat` (NASA thermodynamic property data).
