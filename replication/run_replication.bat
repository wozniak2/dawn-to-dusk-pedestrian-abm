@echo off
REM Replicates the benchmark simulations of the paper: 10 runs of one Sunday
REM (54,000 ticks = 24 hours from 4 am, 1 tick = 1.6 s). Each run uses random-seed = run number.
REM Set NETLOGO to your NetLogo folder (tested with NetLogo 6.4.0; needs Java 17+ on PATH or JAVA_HOME).
if not defined NETLOGO set "NETLOGO=C:\Program Files\NetLogo 6.4.0"
if not defined THREADS set "THREADS=10"
cd /d "%~dp0.."
if not exist replication\output mkdir replication\output
call "%NETLOGO%\netlogo-headless.bat" --model model\sim40o.nlogo --setup-file replication\experiment_sunday.xml --experiment sunday --table replication\output\sunday_runs.csv --threads %THREADS%
where Rscript >nul 2>nul && (Rscript replication\summarise.R replication\output\sunday_runs.csv) || echo Rscript is not on PATH: start R in this folder and run source("replication/summarise.R")
