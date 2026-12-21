

cor(dfc2$dens, dfc2$speed, use = "complete.obs")

# total inflow of pedestrian in + out
dfc2$sumflow <- dfc2$deaths + dfc2$new


sd(dfc2$speed, na.rm=TRUE)
summary(dfc$speed)

# speed to meters/minute as in evaluated studies
dfc2$speed <- as.numeric(dfc2$speed)
dfc2$speedm <- ((dfc2$speed * 2.25)/1.6)
options(scipen=999)

((0.824 * 2.25)/1.6)

#Bargegol et al. (2017) estimated formula:
#  v=71-28d and R^2=0.17

dfc2$dens <- dfc2$agents.no/500
summary(glm(dfc2$speedm ~ dfc2$dens))


#Bargegol et al. (2017) estimated formula:
#  f = 0.191+59.1d and R^2=0.17
dfc2$dens <- dfc2$agents.no/4000
dfc2$dens2 <- dfc2$dens^2
summary(lm(dfc2$sumflow[1:17300] ~ dfc2$dens[1:17300]))



## flow ~ density  Walking Behavior and Pedestrian Flow
## Characteristics for Different Types
## of Walking Facilities
## Jianhong Ye, Xiaohong Chen, Chao Yang, and Jiaorong Wu
dfc2$dens <- dfc2$agents.no/500

summary(lm(dfc2$sumflow[17600:24700] ~ -1 + dfc2$dens[17600:24700] + dfc2$dens2[17600:24700] ))


dfc2$dens <- dfc2$agents.no/2000
summary(lm(dfc2$time[15200:24000] ~ dfc2$dens[15200:24000]))



## Relationship between Pedestrians’ Speed, Density and Flow Rate of Crossings
##through Urban Intersections (Case Study: Rasht Metropolis)
##I. Bargegola
## , V. Najafi Moghaddam Gilani*b, F. Jamshidpourc

dfc2$sumflow2 <- dfc2$sumflow^2

summary(lm(dfc2$speedm[14600:25700] ~ dfc2$sumflow[14600:25700] + dfc2$sumflow2[14600:25700]))

summary(lm(dfc2$speed ~  -1 + dfc2$new + dfc2$new2))

dfc2$time <- as.numeric(dfc2$time)



dfc2$dens <- dfc2$agents.no/1500
dfc2$times <- dfc2$time*60
summary(lm(dfc2$time[15700:25700]~dfc2$dens[15700:25700]))

dfc2$time <- as.numeric((dfc2$time))
summary(dfc2$time)
sd(dfc2$time, na.rm=T)

