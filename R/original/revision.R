library(populartimes)
library(tidyverse)


sw <- c(52.40878355363612, 16.933731988355028)
ne <- c(52.40878355363612, 16.933731988355028)

Sys.setenv("GOOGLE_KEY" = Sys.getenv("GOOGLE_MAPS_API_KEY"))

rynek <- search_pop_times(sw, ne)
rogal_museum <- rogal[40,]
avanti <- rogal[22,]

old_pt <- df
avanti_pt <- data.frame(avanti$popular_times)
avanti_pt$time <- rep(1:18, 7)
avanti_pt <- subset(avanti_pt, avanti_pt$day_of_week==1)
#rogal_pt <- subset(rogal_pt, rogal_pt$hour > 10 & rogal_pt$hour < 16)
avanti_pt$norm <- (avanti_pt$popularity-min(avanti_pt$popularity))/(max(avanti_pt$popularity)-min(avanti_pt$popularity))





#rogal_museum <- poptimes_from_address("Grocery store", "Szyperska 1, 61-754 Poznań")
rogal_pt <- data.frame(rogal_museum$popular_times)
rogal_pt$time <- rep(1:18, 7)
rogal_pt <- subset(rogal_pt, rogal_pt$day_of_week==1)
#rogal_pt <- subset(rogal_pt, rogal_pt$hour > 10 & rogal_pt$hour < 16)
rogal_pt$norm <- (rogal_pt$popularity-min(rogal_pt$popularity))/(max(rogal_pt$popularity)-min(rogal_pt$popularity))


zabka <- poptimes_from_address("Muzeum Powstania Wielkopolskiego", "Stary Rynek 3, 61-772 Poznań")
zabka_pt <- data.frame(zabka$popular_times)
zabka_pt$time <- rep(1:18, 6)
zabka_pt <- subset(zabka_pt, zabka_pt$day_of_week==1)
zabka_pt$norm <- (zabka_pt$popularity-min(zabka_pt$popularity))/(max(zabka_pt$popularity)-min(zabka_pt$popularity))


pyra_museum <- poptimes_from_address("Poznańskie muzeum pyry", "Wroniecka 18, 61-763 Poznań")
pyra_pt <- data.frame(pyra_museum$popular_times)
pyra_pt$time <- rep(1:18, 6)
pyra_pt <- subset(pyra_pt, pyra_pt$day_of_week==1)

old_market <- poptimes_from_address("Stary Rynek w Poznaniu", "Stary Rynek, 60-101 Poznań")
old_pt <- data.frame(old_market$popular_times)
old_pt$time <- rep(1:24, 7)

library(plm)
panel_old <- pdata.frame(old_pt, index = c("day_of_week","time"))

z <- c("Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday")
z <- as.factor(z)
panel_old$day <- factor(panel_old$day_of_week, levels=c(1,2,3,4,5,6,7), 
                        labels = c("Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"))
opar <- par(lwd = 0.3)
library(lattice)

barchart(popularity ~ time|day, data=panel_old, type="l", cex=1,layout = c(2,4),
         par.strip.text = list(cex = 0.9), transparent=TRUE, index.cond=list(c(6,7,4,5,2,3,1)),
         strip = strip.custom(bg="grey"),grid=TRUE, lwd=2,
         xlab=list(label="Time", cex=1),border = NA, col = "deepskyblue1",
         scales=list(cex=0.9, x=list(at=seq_along(panel_old$time),labels=panel_old$hour)))
################################################################################

sun_cut <- subset(sunday1, sunday1$hour > 8 &  sunday1$hour < 18)
write.csv(sun_cut, "sun_cut_museum2.csv")

sun_cut <- sun_cut_museum2
sun_cut$q1.walk <- as.numeric(sun_cut$q1.walk)
sun_cut$q2.walk <- as.numeric(sun_cut$q2.walk)
sun_cut$q3.walk <- as.numeric(sun_cut$q3.walk)
sun_cut$q4.walk <- as.numeric(sun_cut$q4.walk)

sun_cut$q1.walk[is.na(sun_cut$q1.walk)] <- 0
sun_cut$q2.walk[is.na(sun_cut$q2.walk)] <- 0
sun_cut$q3.walk[is.na(sun_cut$q3.walk)] <- 0
sun_cut$q4.walk[is.na(sun_cut$q4.walk)] <- 0

sun_cut$q1.walkn <- (sun_cut$q1.walk-min(sun_cut$q1.walk))/(max(sun_cut$q1.walk)-min(sun_cut$q1.walk))
sun_cut$q2.walkn <- (sun_cut$q2.walk-min(sun_cut$q2.walk))/(max(sun_cut$q2.walk)-min(sun_cut$q2.walk))
sun_cut$q3.walkn <- (sun_cut$q3.walk-min(sun_cut$q3.walk))/(max(sun_cut$q3.walk)-min(sun_cut$q3.walk))
sun_cut$q4.walkn <- (sun_cut$q4.walk-min(sun_cut$q4.walk))/(max(sun_cut$q4.walk)-min(sun_cut$q4.walk))

q1_mean <- sun_cut %>% 
  group_by(hour) %>% 
  summarize(average = median(q1.walkn)) %>%
  ungroup()

q2_mean <- sun_cut %>% 
  group_by(hour) %>% 
  summarize(average = median(q2.walkn)) %>%
  ungroup()

q3_mean <- sun_cut %>% 
  group_by(hour) %>% 
  summarize(average = mean(q3.walkn)) %>%
  ungroup()

q4_mean <- sun_cut %>% 
  group_by(hour) %>% 
  summarize(average = median(q4.walkn)) %>%
  ungroup()

q2_mean$average[2] <- 0

rogal_pt <- subset(rogal_pt, rogal_pt$hour>9 & rogal_pt$hour < 20)


p5 <- ggplot(rogal_pt, aes(x=as.factor(hour), y=norm)) + 
  geom_line(mapping = aes(x = as.factor(hour), y = norm, group = 1, col = "popular_times"), 
            lwd = 1, alpha=1) +
  geom_line(q2_mean, mapping = aes(x = as.factor(hour), y = average, group = 1, col = "model_output"), 
            lwd = 1, alpha=1 )+
  
  scale_colour_manual(name="", values=c(popular_times = "black", model_output="violet") ) +
  xlab("hour") +
  ylab("pedestrian traffic") + theme(legend.position = c(.9,.95)) +
  ggtitle("Chocolate Cafe")

sqrt(mean(((rogal_pt$popularity) - q2_mean$average)^2))
mean(abs(((rogal_pt$popularity)-q2_mean$average)/(rogal_pt$popularity))) * 100
library(Metrics)
df_mean$average2 <- df_mean$average2*10
mae(actual = rogal_pt$popularity, predicted = q2_mean$average)    
