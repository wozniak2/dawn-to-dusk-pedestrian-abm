#Sys.setenv(JAVA_HOME='C:/Program Files/Java/jre1.8.0_271')

library(RNetLogo)
#library(ggmap)

#library(ggmapstyles)
require(rgdal)

nl.path     <- "C:/Program Files/NetLogo 6.0.4/app"
model.path  <- "model/sim40o.nlogo"
# model.path  <- "model/sim40o.nlogo"
gc(reset = TRUE) 

# initialize NetLogo
NLStart(nl.path, gui=TRUE, nl.jarname="netlogo-6.0.4.jar")
NLLoadModel(model.path)


num.agents <- 5

no.repeated.sim <- 1

## total 54000 (53999)
ticks <- 40000

# an empty list to save the simulation results

NLCommand("set", "num-agen", num.agents)


frame <- NULL
dfc2 <- NULL
# repeated simulations 
for (i in 1:no.repeated.sim)
{
  
  if (i == 1) {start.time <- Sys.time()}
  # create a random-seed for NetLogo from R, based on min/max of NetLogo's random seed
  
  NLCommand("random-seed",runif(1,-2147483648,2147483647))    
  NLCommand("setup")
  NLCommand("setup")
  
  frame <- NLDoReport(ticks, "go", c("mean-speed", "agent-num", "cum-hourly", "cum-total", 
                                     "mean-time", "inflow","cr","q1-walk","q2-walk",
                                    "q3-walk", "q4-walk", "q1-speed", "q2-speed", "q3-speed", 
                                    "q4-speed", "n","deaths", "h", "m"), as.data.frame=T,
                      
                         df.col.names=c("speed", "agents.no", "agents.flow", "agents.cum",
                                        "time","inflow", "lambda","q1.walk", "q2.walk",
                                        "q3.walk", "q4.walk", "q1.speed", "q2.speed", "q3.speed", 
                                        "q4.speed", "new","deaths", "hour", "m") )
  
#  dfc <- NLDoReport(1, "repeat 9000 [go]", c("mean-speed", "agent-num", "cum-total", "cum-hourly", "h"))
  
  dfc2 <- rbind(dfc2, frame)
#  NLCommand("ca")
  
  end.time <- Sys.time()
}

end.time - start.time

sundays <- dfc2

write.csv(sundays, file="output/sunday7.csv")

###########################################################################
############################ coordinates only #############################
###########################################################################
df <- NULL
for (i in 1:1)
{
  
  NLCommand("setup")
  NLCommand("setup")
  
  df <- NLDoReport(1, "repeat 2250 [go]", "coordxy")
  
  
  NLCommand("ca")
  
}

lon <- NULL
lat <- NULL
dta <- NULL
dfa <- NULL
temp <- NULL
m <- NULL


### TRY CATCH
## for each of agents
for (x in 1:length(df[[1]])) {
# 
  temp <- df[[1]][[x]]
  dta <- NULL
  m <- NULL
  
# for each timestep
  for (i in 1:2250) {
  
    y <- tryCatch({
      lon[i] <- unlist(temp[[i]][[1]])}, error=function(e) { return(0)})
    if (y==0) {lon[i] <- NA} 
    
    
    
    z <-  tryCatch({
      lat[i] <- unlist(temp[[i]][[3]])}, error=function(e){ return(0)})
    if (z==0) {lat[i] <- NA} 

    

  }
  
  m <- rep(x, 2250)
  
  dta <- data.frame(lon=lon, lat=lat, id=m)
  
  
  dfa <- rbind(dfa, dta)
}


#########################################################################
#########################################################################

plot(dfa$lon, dfa$lat)




#############################################################################