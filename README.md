# From dawn to dusk: pedestrian traffic model of the Old Market Square in Poznań

NetLogo model and scripts for:

> Woźniak, M. (2024). From dawn to dusk: daily fluctuations in pedestrian traffic in the city center. *Simulation*, 100(3), 245–263. https://doi.org/10.1177/00375497231212543

The model simulates one Sunday of pedestrian traffic in the Old Market Square in Poznań (Poland) and the historic streets around it. The number of pedestrians follows the hourly scale of Google Places "popular times" for the square. Agents enter and leave the area through eight entry/exit points, visit destinations, avoid buildings and each other, and adjust their speed to the density of the crowd. The paper describes the model in full (Section 4 and Tables 3–4).

## Contents

| Path | What it is |
|---|---|
| `model/sim40o.nlogo` | The model, as used for the final (revised) version of the paper. Built in NetLogo 6.0.4 with the `gis` and `time` extensions. |
| `model/data/bui2.*` | Building footprints of the simulated area (262 polygons, WGS 84), loaded by the model. |
| `replication/experiment_sunday.xml` | BehaviorSpace experiment: 10 runs of 24 hours (54,000 ticks from 4 am; 1 tick = 1.6 s). Run *i* uses `random-seed i`. |
| `replication/run_replication.bat` | Runs the experiment headless (Windows) and summarises it. |
| `replication/summarise.R` | Summarises the runs (base R). Writes `replication/results/`. |
| `replication/results/` | Reference results of the model (see below). `summarise.R` writes the summary of a new run here too. |
| `R/original/` | The R scripts used for the paper (kept as a record, see below). |

## Running the model

Open `model/sim40o.nlogo` in NetLogo (developed in 6.0.4, tested in 6.4.0, which bundles both extensions), press **setup** and **go**. The model clock starts at 4:00 am; one tick is 1.6 seconds.

Parameters on the interface, with the values saved in the file:

| Slider | Value | Meaning |
|---|---|---|
| `num-agen` | 6 | initial number of agents at 4 am |
| `scent-val` | 100 | value of the destination patch |
| `discount` | 0.58 | discount of a direction when a non-walkable patch other than a building is two steps ahead (no such patches in this area, so it has no effect here) |
| `discount2` | 0.59 | discount of a direction when a building is two steps ahead |
| `aversion` | 57 | penalty for a direction blocked directly ahead |
| `sd-mag` | 0.1 | standard deviation of the random deterministic component θ ~ N(0.1, sd-mag), redrawn every 10 ticks |
| `vision-distance` | 3 | how far (in patches) agents look ahead for other pedestrians |

The hourly maximum numbers of pedestrians (Table 3 of the paper) and the matching values of the arrival parameter *a* are set in the procedure `control-number-of-turtles`.

## Replication

Windows: run `replication\run_replication.bat` (set `NETLOGO` if NetLogo is not in `C:\Program Files\NetLogo 6.4.0`; NetLogo's headless launcher needs Java 17 or newer on `PATH` or in `JAVA_HOME`). On macOS or Linux, from the repository root:

```sh
"/path/to/NetLogo 6.4.0/netlogo-headless.sh" --model model/sim40o.nlogo \
  --setup-file replication/experiment_sunday.xml --experiment sunday \
  --table replication/output/sunday_runs.csv --threads 10
Rscript replication/summarise.R replication/output/sunday_runs.csv
```

A full run takes several hours because about 1,000 agents are in the area around midday; the morning hours run in minutes.

### Reference results and test run (December 2026)

`replication/results/` holds reference output of the model:

* `runs_reference.csv`: summary of the 10 runs of one Sunday (24 hours) behind the paper's figures (February 2022), and of one run of this model file (`sim40o.nlogo`, March 2023, 4 am to about 10 pm).
* `agents_by_hour_reference.csv` and `agents_by_hour_reference.png`: the mean number of agents in the area by hour, next to the maximum taken from the Google Places scale (Table 3 of the paper).

In the 10 paper runs, traffic peaks between 12 pm and 1 pm with about 850 agents on average (up to about 950). About 25,000 pedestrians visit the area during the day. Agents walk at 3.9 km/h on average and spend about 10 minutes in the area. The run of `sim40o.nlogo` follows the same daily curve, peaking at about 820 agents between 12 pm and 1 pm.

In December 2026 the model ran without changes in NetLogo 6.4.0. In the 10 test runs (stopped after five to seven hours of model time), the hourly numbers of agents match the reference runs: 12, 16, 16, 15 and 33 agents for 4–8 am, against 12, 14, 14, 14 and 34 in the paper runs.

## Original scripts

`R/original/` holds the R scripts used for the paper. They ran the model from R through the RNetLogo package (NetLogo 6.0.4, R 4.1) and were run interactively, so they refer to intermediate files that are not part of this repository (simulation outputs, Google Places tables). Two changes were made before publishing: absolute file paths were replaced by paths relative to the repository root, and Google Maps API keys were replaced by `Sys.getenv("GOOGLE_MAPS_API_KEY")`.

| Script | Use in the paper |
|---|---|
| `simu.R` | runs the model and records the daily output (agents, speed, inflow, time in area) |
| `coords.R` | records agents' trajectories |
| `figures_analysis.R`, `heatmaps.R`, `Figure1.R` | figures |
| `revision.R`, `evaluation.R` | comparison of model output with Google Places popular times at selected places |
| `remove_outliers.R` | helper |

Google Places popular times were downloaded with the R package `populartimes` (see `revision.R`). The raw Google data are not redistributed here; the model only uses the hourly scale reported in Table 3 of the paper, which is written into the model code.

## Licence and data

Code: MIT licence (see `LICENSE`).

`model/data/bui2.*` is an extract of OpenStreetMap building data, © OpenStreetMap contributors, available under the Open Database License (ODbL) 1.0 (https://www.openstreetmap.org/copyright).

## Citation

Please cite the article above (see also `CITATION.cff`).
