require(ggplot2)
require(dplyr)
library(readr)


###########################
### number of agents  #####
###########################
dfc2 <- read_csv("output/sundays3.csv")
dfc <- read_csv("output/sunday5.csv")

df_mean <- dfc2 %>% 
  group_by(hour) %>% 
  summarize(average = mean(agents.no)) %>%
  ungroup()

p1<-ggplot(dfc2, aes(x=as.factor(hour), y=agents.no)) + 
  geom_boxplot(fill="slateblue", alpha=0.2, outlier.size=1, notch=FALSE,
               outlier.colour = "black",
               outlier.shape = 24,
               outlier.fill = "red") + 
  stat_summary(fun=mean, geom="point", shape=15, lwd=2) +
  scale_x_discrete(limits = c("4", "5", "6",  "7",  "8",  "9", "10", "11", "12", "13", 
                              "14", "15", "16", "17", "18", "19", "20", "21", "22", "23",
                              "0", "1", "2", "3") ) +
  xlab("hour") +
  ylab("number of agents")


df <- subset(df, df$day_of_week==1)
df_mean2 <- df %>% 
  group_by(hour) %>% 
  summarize(average = mean(popularity)) %>%
  ungroup()

p2<- ggplot(df, aes(x=as.factor(hour), y=popularity)) + 
  geom_col(fill="slateblue", alpha=0.2) +
  geom_line(data = df_mean2, mapping = aes(x = as.factor(hour), y = average, group = 1), 
            col = "red", lwd = 1, alpha=1) +
  geom_point(data=df_mean2, mapping = aes(x = as.factor(hour), y = average, group = 1), shape=15, size=2) +
  scale_x_discrete(limits = c("4", "5", "6",  "7",  "8",  "9", "10", "11", "12", "13", 
                              "14", "15", "16", "17", "18", "19", "20", "21", "22", "23",
                              "0", "1", "2", "3") ) +
  xlab("hour") +
  ylab("popularity score")

require(patchwork)
p1 + p2 + plot_layout(ncol = 1)
ggsave(file="Figure7.tiff", F7, device='tiff', dpi=300)


df_mean$average2 <- df_mean2$average

p3 <- ggplot(df_mean, size=3) + 
  geom_line(mapping = aes(x = as.factor(hour), y = average2*10, group = 1, col = "popular_times"),
                    lwd = 1.3, alpha=0.9) +
  geom_line(mapping = aes(x = as.factor(hour), y = average, group = 2, col = "model_output"), 
            lwd = 1.3, alpha=0.9) +
  scale_colour_manual(name="", values=c(popular_times = "black", model_output="violet") ) +
  scale_x_discrete(limits = c("4", "5", "6",  "7",  "8",  "9", "10", "11", "12", "13", 
                              "14", "15", "16", "17", "18", "19", "20", "21", "22", "23",
                              "0", "1", "2", "3") ) +  
  xlab("hour") +
  ylab("pedestrian traffic") + theme(legend.position = c(.9,.95)) +
  ggtitle("Old Market Square")


p4 <- ggplot(zabka_pt, aes(x=as.factor(hour), y=norm)) + 
  geom_line(mapping = aes(x = as.factor(hour), y = norm, group = 1, col = "popular_times"), 
            lwd = 1, alpha=1) +
  geom_line(q2_mean, mapping = aes(x = as.factor(hour), y = average, group = 1, col = "model_output"), 
            lwd = 1, alpha=1 )+
  
  scale_colour_manual(name="", values=c(popular_times = "black", model_output="violet") ) +
  xlab("hour") +
  ylab("pedestrian traffic") + theme(legend.position = c(.9,.95)) +
  ggtitle("Poznan Museum")

p7 <- ggplot(zabka_pt, aes(x=as.factor(hour), y=norm)) + 
  geom_line(mapping = aes(x = as.factor(hour), y = norm, group = 1, col = "popular_times"), 
            lwd = 1, alpha=1) +
  geom_line(q2_mean, mapping = aes(x = as.factor(hour), y = average, group = 1, col = "model_output"), 
            lwd = 1, alpha=1 )+
  
  scale_colour_manual(name="", values=c(popular_times = "black", model_output="violet") ) +
  xlab("hour") +
  ylab("pedestrian traffic") + theme(legend.position = c(.9,.95)) +
  ggtitle("Poznan Museum")

zabka_pt <- subset(zabka_pt, zabka_pt$hour>9 & zabka_pt$hour < 16)


sqrt(mean(((zabka_pt$popularity) - q2_mean$average)^2))
mean(abs(((zabka_pt$popularity)-q2_mean$average)/(zabka_pt$popularity))) * 100
library(Metrics)
df_mean$average2 <- df_mean$average2*10
mae(actual = zabka_pt$popularity, predicted = q2_mean$average)


ggplot(rogal_pt, aes(x=as.factor(hour), y=norm)) + 
  geom_line(mapping = aes(x = as.factor(hour), y = norm, group = 1, col = "popular_times"), 
            lwd = 1, alpha=1) +
  geom_line(q3_mean, mapping = aes(x = as.factor(hour), y = average, group = 1, col = "model_output"), 
            lwd = 1, alpha=1 )+
  
  scale_colour_manual(name="", values=c(popular_times = "black", model_output="violet") ) +
  xlab("hour") +
  ylab("pedestrian traffic") + theme(legend.position = c(.9,.95)) +
  ggtitle("Rogal Museum")


p3 + p4 + p5 + p6 + plot_layout(ncol = 2)


sqrt(mean(((df_mean$average2)*10 - df_mean$average)^2))
mean(abs(((df_mean$average2*10)-df_mean$average)/(df_mean$average2*10))) * 100
df_mean$average2 <- df_mean$average2*10
mae(actual = df_mean$average2, predicted = df_mean$average)

############################
## inflow of new agents  ###
############################

dfc2$inflow[dfc2$inflow==0] <- NA

mean_inflow <- dfc %>% 
  group_by(hour) %>% 
  summarize(average = mean(inflow)) %>%
  ungroup()

dfc2$flow <- dfc2$new + dfc2$deaths

require(Rmisc)
tginf <- summarySE(dfc2, measurevar="inflow", groupvars=c("hour"), na.rm=TRUE)
tgf <- summarySE(dfc2, measurevar="flow", groupvars=c("hour"), na.rm=TRUE)

tginf2 <- aggregate(inflow ~ hour, data = dfc2, max)

tginf2$sd <- tginf$sd - (0.2 * tginf$sd)

### bars

inflow <- ggplot() +
  geom_bar(data = tginf2, aes(x=as.factor(hour), y=inflow), stat='identity', fill="slateblue", alpha=0.6) +
  scale_x_discrete(limits = c("4", "5", "6",  "7",  "8",  "9", "10", "11", "12", "13", 
                              "14", "15", "16", "17", "18", "19", "20", "21", "22", "23",
                              "0", "1", "2", "3") ) +
  ylim(0, 4000) +
  xlab("hour") +
  ylab("inflow of agents") +
  geom_errorbar(data = tginf2, aes(x=as.factor(hour), ymin=inflow - sd, ymax=inflow + sd), 
                width=0.2, colour="slateblue", alpha=0.9, size=0.8)
  

### boxplot

ggplot(dfc2, aes(x=as.factor(hour), y=inflow)) + 
  geom_boxplot(fill="slateblue", alpha=0.2, outlier.size=1, notch=TRUE,
               outlier.colour = "black",
               outlier.shape = 24,
               outlier.fill = "red", notchwidth = 0.2) +
  scale_x_discrete(limits = c("4", "5", "6",  "7",  "8",  "9", "10", "11", "12", "13", 
                              "14", "15", "16", "17", "18", "19", "20", "21", "22", "23",
                              "0", "1", "2", "3") ) +
  xlab("hour") +
  ylab("inflow of agents")

library(dplyr)
by_minute <- group_by(dfc2, hour, m)
summarise(by_minute, newm = sum(new))

m2 <- aggregate(dfc2$new, list(dfc2$m, dfc2$hour), FUN=sum) 

infm <- ggplot() +
  geom_bar(data= m2, aes(x=1:1440, y=x), stat='identity', color="slateblue", alpha=0.8, lwd=0.1) +
  geom_smooth(data = m2, aes(x=1:1440, y=x), method="loess", fill="black", color="red", alpha = 0.4) +
  xlab("minutes (starts from midnight)") +
  ylab("inflow of agents")

plot(m$x, type="l")

#############
## LAMBDA ###
#############
dfc$lambda[dfc$lambda == 0] <- NA
tginfl <- summarySE(dfc2, measurevar="lambda", groupvars=c("hour", "m"), na.rm=TRUE)
lambda <- ggplot() +
  geom_line(data= tginfl, aes(x=1:1440, y=lambda), stat='identity', color="slateblue", alpha=0.8, lwd=0.1) +
  geom_smooth(data = tginfl, aes(x=1:1440, y=lambda), method="loess", fill="black", color="red", alpha = 0.4) +
  xlab("minutes (starts from midnight)") +
  ylab("lambda")

##############
## GAMMA ####
#############
dfc2$death.rate <- dfc2$deaths/dfc2$agents.no
dfc$death.rate <- dfc$deaths/dfc$agents.no
summary(dfc2$deaths)

dfc2$death.rate[!is.finite(dfc2$death.rate)] <- 0
dfc$death.rate[!is.finite(dfc$death.rate)] <- 0
summary(dfc2$death.rate)

require(Rmisc)
tgdeaths <- summarySE(dfc2, measurevar="death.rate", groupvars=c("hour", "m"), na.rm=TRUE)

deaths <- ggplot() +
  geom_line(data= tgdeaths, aes(x=1:1440, y=death.rate), stat='identity', color="slateblue", alpha=0.8, lwd=0.1) +
  geom_smooth(data = tgdeaths, aes(x=1:1440, y=death.rate), method="loess", fill="black", color="red", alpha = 0.4) +
  theme(plot.margin = margin(2, 10, 2, 2, "pt")) +
  xlab("minutes (starts from midnight)") +
  ylab("death rate")


births <- summarySE(dfc2, measurevar="birth.rate", groupvars=c("hour", "m"), na.rm=TRUE)
bir <- ggplot() +
  geom_line(data= births, aes(x=1:1440, y=birth.rate), stat='identity', color="slateblue", alpha=0.8, lwd=0.1) +
  geom_smooth(data = births, aes(x=1:1440, y=birth.rate), method="loess", fill="black", color="red", alpha = 0.4) +
  theme(plot.margin = margin(2, 10, 2, 2, "pt")) +
  xlab("minutes (starts from midnight)") +
  ylab("birth rate")


require(patchwork)
F10 <- bir + lambda + deaths + infm + plot_layout(ncol = 2)
ggsave(file="Figure10.tiff", F10, device='tiff', dpi=300)

############################
## cum_sum of agents     ###
############################

tgs <- summarySE(dfc2, measurevar="agents.cum", groupvars=c("hour"))

tgs2 <- aggregate(agents.cum ~ hour, data = dfc2, max)
tgs2$sd <- tgs$sd

cumsum <- ggplot() +
  geom_bar(data = tgs2, aes(x=as.factor(hour), y=agents.cum), stat='identity', fill="slateblue", alpha=0.6) +
  scale_x_discrete(limits = c("4", "5", "6",  "7",  "8",  "9", "10", "11", "12", "13", 
                              "14", "15", "16", "17", "18", "19", "20", "21", "22", "23",
                              "0", "1", "2", "3") ) +
  ylim(0,30000) +
  xlab("hour") +
  ylab("cumulative sum of agents") +
  geom_errorbar(data = tgs2, aes(x=as.factor(hour), ymin=agents.cum - sd, ymax=agents.cum + sd), 
                width=0.2, colour="slateblue", alpha=0.9, size=0.8)


require(patchwork)
F11 <- inflow + cumsum + plot_layout(ncol = 2)
ggsave(file="Figure11.tiff", F11, dpi=300)
##############################
## average speed of agents ###
##############################

tgs <- summarySE(dfc2, measurevar="speed", groupvars=c("hour"))

speed <- ggplot() +
  geom_point(data = tgs, aes(x=as.factor(hour), y=speed), size=4, shape=23, color="black", fill="black", 
             alpha=0.4) +
  scale_x_discrete(limits = c("4", "5", "6",  "7",  "8",  "9", "10", "11", "12", "13", 
                              "14", "15", "16", "17", "18", "19", "20", "21", "22", "23",
                              "0", "1", "2", "3") ) +
  geom_line(data = tgs, mapping = aes(x = as.factor(hour), y = speed, group = 1), 
            col = "violet", lwd = 1, alpha=1) +
  xlab("hour") +
  ylab("average speed of agents") +
  geom_errorbar(data = tgs, aes(x=as.factor(hour), ymin=speed - sd, ymax=speed + sd), 
                width=0.2, colour="slateblue", alpha=0.9, size=0.8) +
  theme_bw()


##############################
## average time in simulation ###
##############################
dfc$time <- as.numeric(dfc$time)

tgt <- summarySE(dfc, measurevar="time", groupvars=c("hour"), na.rm=T)

time <- ggplot() +
  geom_point(data = tgt, aes(x=as.factor(hour), y=time), size=4, shape=23, color="black", fill="black", 
             alpha=0.4) +
  scale_x_discrete(limits = c("4", "5", "6",  "7",  "8",  "9", "10", "11", "12", "13", 
                              "14", "15", "16", "17", "18", "19", "20", "21", "22", "23",
                              "0", "1", "2", "3") ) +
  geom_line(data = tgt, mapping = aes(x = as.factor(hour), y = time, group = 1), 
            col = "violet", lwd = 1, alpha=1) +
  xlab("hour") +
  ylab("average time in the simulation") +
  geom_errorbar(data = tgt, aes(x=as.factor(hour), ymin=time - sd, ymax=time + sd), 
                width=0.2, colour="slateblue", alpha=0.9, size=0.8) +
  theme_bw()

require(patchwork)
speed + time + infm + out + plot_layout(ncol = 2)




################
## LAMBDA
#################
tgl <- summarySE(dfc, measurevar="lambda", groupvars=c("hour"), na.rm=T)

ggplot() +
  geom_point(data = tgl, aes(x=as.factor(hour), y=lambda), size=3, shape=21, color="black", fill="black", alpha=0.9) +
  scale_x_discrete(limits = c("4", "5", "6",  "7",  "8",  "9", "10", "11", "12", "13", 
                              "14", "15", "16", "17", "18", "19", "20", "21", "22", "23",
                              "0", "1", "2", "3") ) +
  geom_line(data = tgl, mapping = aes(x = as.factor(hour), y = lambda, group = 1), 
            col = "violet", lwd = 1, alpha=1)

ggplot(dfc, aes(x=as.factor(hour), y=lambda)) + 
  geom_boxplot(fill="slateblue", alpha=0.2, outlier.size=1, notch=FALSE,
               outlier.colour = "black",
               outlier.shape = 24,
               outlier.fill = "red") +
  scale_x_discrete(limits = c("4", "5", "6",  "7",  "8",  "9", "10", "11", "12", "13", 
                              "14", "15", "16", "17", "18", "19", "20", "21", "22", "23",
                              "0", "1", "2", "3") )

##############
## Births ####
##############

dfc2$birth.rate <- dfc2$new/dfc2$agents.no
dfc2$birth.rate[!is.finite(dfc2$birth.rate)] <- 0

dfc$birth.rate <- dfc$new/dfc$agents.no

m2 <- aggregate(dfc2$new, list(dfc2$hour), FUN=sum) 

m2$x[m2$x==0] <- mean(m2$x)

############################
####### Cor plots
###########################

plot(dfc$lambda, type='l')


# Load RColorBrewer
library(RColorBrewer)

# Classic palette BuPu, with 4 colors
coul <- brewer.pal(4, "PuOr") 

# Add more colors to this palette :
coul <- colorRampPalette(coul)(5)

my_fn2 <- function(data, mapping, method="p", use="pairwise", ...){
  
  # grab data
  x <- eval_data_col(data, mapping$x)
  y <- eval_data_col(data, mapping$y)
  
  # calculate correlation
  corr <- cor(x, y, method=method, use=use)
  
  # calculate colour based on correlation value
  # Here I have set a correlation of minus one to blue, 
  # zero to white, and one to red 
  # Change this to suit: possibly extend to add as an argument of `my_fn`
  colFn <- colorRampPalette(c("yellow2","goldenrod","darkred"), interpolate ='spline')
  fill <- colFn(100)[findInterval(corr, seq(-1, 1, length=100))]
  
  ggally_cor(data = data, mapping = mapping, ...) + 
    theme_void() +
    theme(panel.background = element_rect(fill=fill))
}

my_fn <- function(data, mapping, ...){
  p <- ggplot(data = data, mapping = mapping) + 
    geom_point(alpha=0.05, size=0.3)  
    geom_smooth(method="gam", fill="red", color="red", ...)
  p
}

library(GGally)
ggp <- select(dfc2, speed, time, inflow, lambda, birth.rate, death.rate, agents.no) 
ggp$speed <- as.numeric(ggp$speed)
ggp$time <- as.numeric(ggp$time)
summary(ggp$death.rate)

F6 <- ggpairs(ggp, lower = list(continuous = wrap(my_fn)),
        diag = list(continuous = wrap("densityDiag", colour = "slateblue", lwd=1)),
        upper = list(continuous = wrap("cor", size = 4)), cardinality_threshold = 15) +
                                       
  #      upper = list(continuous=my_fn2)) +
  
  theme(axis.text.x = element_text(angle=90, hjust=1, vjust = 0.5, size=10))


ggsave(file="Figure6.tiff", F6, dpi=300)

##################
#### Regression ##
##################
frame$speed <- as.numeric(frame$speed)
summary(frame$speed)
options(scipen = 999)
summary(lm(dfc$speed~dfc$agents.no))

m <- lm(dfc$speed ~ dfc$agents.no)

summary(m)
dfc2$time <- as.numeric(dfc2$time)
sd(dfc2$time, na.rm=TRUE)
