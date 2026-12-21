# Summarise the BehaviorSpace runs of sim40o.nlogo (experiment "sunday")
# usage (from the repository root): Rscript replication/summarise.R replication/output/sunday_runs.csv
# Writes replication/results/{runs.csv, by_hour.csv, agents_by_hour.png}. Base R only.

args <- commandArgs(trailingOnly = TRUE)
f <- if (length(args)) args[1] else "replication/output/sunday_runs.csv"
out <- "replication/results"
dir.create(out, showWarnings = FALSE, recursive = TRUE)

num <- function(v) suppressWarnings(as.numeric(as.character(v)))
raw <- read.csv(f, skip = 6, check.names = FALSE)
d <- data.frame(run = raw[["[run number]"]], step = raw[["[step]"]],
                agents = num(raw[["agent-num"]]), hour = num(raw$h),
                total = num(raw[["cum-total"]]), speed = num(raw[["mean-speed"]]),
                time = num(raw[["mean-time"]]))
d <- d[d$step > 0, ]

# 1 patch = 2.25 m and 1 tick = 1.6 s, so 1 patch per tick = 5.06 km/h
kmh <- 2.25 / 1.6 * 3.6

runs <- do.call(rbind, lapply(split(d, d$run), function(r) {
  hr <- tapply(r$agents, r$hour, mean)
  data.frame(run = r$run[1], ticks = max(r$step),
             peak_hour = as.numeric(names(hr))[which.max(hr)],
             peak_hour_mean_agents = round(max(hr)), max_agents = max(r$agents),
             pedestrians_per_day = max(r$total, na.rm = TRUE),
             mean_speed_patch_per_tick = round(mean(r$speed, na.rm = TRUE), 3),
             mean_speed_kmh = round(mean(r$speed, na.rm = TRUE) * kmh, 2),
             mean_time_in_area_min = round(mean(r$time, na.rm = TRUE), 1))
}))
write.csv(runs, file.path(out, "runs.csv"), row.names = FALSE)

# hourly mean number of agents per run, then across runs
order_h <- c(4:23, 0:3)
per_run_hour <- tapply(d$agents, list(d$run, d$hour), mean)
per_run_hour <- per_run_hour[, as.character(intersect(order_h, as.numeric(colnames(per_run_hour)))), drop = FALSE]
# maximum number of pedestrians assumed for each hour from the Google popular times scale (Table 3 of the paper)
scale_max <- c(`4` = 25, `5` = 25, `6` = 25, `7` = 25, `8` = 50, `9` = 75, `10` = 250, `11` = 800,
               `12` = 1000, `13` = 675, `14` = 600, `15` = 675, `16` = 675, `17` = 600, `18` = 450,
               `19` = 300, `20` = 175, `21` = 125, `22` = 75, `23` = 50, `0` = 50, `1` = 25, `2` = 25, `3` = 25)
by_hour <- data.frame(hour = as.numeric(colnames(per_run_hour)),
                      mean_agents = round(colMeans(per_run_hour)),
                      min_run = round(apply(per_run_hour, 2, min)),
                      max_run = round(apply(per_run_hour, 2, max)),
                      table3_maximum = scale_max[colnames(per_run_hour)])
write.csv(by_hour, file.path(out, "by_hour.csv"), row.names = FALSE)

png(file.path(out, "agents_by_hour.png"), width = 1600, height = 900, res = 160)
boxplot(per_run_hour, xlab = "hour", ylab = "mean number of agents in the area",
        main = sprintf("Agents by hour, %d runs (boxes) vs maximum from Table 3 (red)", nrow(per_run_hour)),
        col = "#cfd8e6", border = "#3b4f6b")
points(seq_len(ncol(per_run_hour)), by_hour$table3_maximum, pch = 18, col = "#c0392b", cex = 1.4)
dev.off()

cat("Per run:\n"); print(runs, row.names = FALSE)
cat("\nAverage over runs:\n"); print(round(colMeans(runs[, -1]), 2))
cat("\nBy hour:\n"); print(by_hour, row.names = FALSE)
