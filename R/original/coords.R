###########################################################################
############################ coordinates only #############################
###########################################################################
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


num.agents <- 50

NLCommand("set", "num-agen", num.agents)


df <- NULL
for (i in 1:1) # number of repetitions = 1
{
  
  NLCommand("setup")
  NLCommand("setup")
  
  df <- NLDoReport(1, "repeat 2250 [go]", "coordxy") # 2250 ticks
  
  
  NLCommand("ca")
  
}

# the empty lists to save the simulation results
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
  
  # for each timestep 2250 ticks
  for (i in 1:2250) {
    
    y <- tryCatch({
      lon[i] <- unlist(temp[[i]][[1]])}, error=function(e) { return(0)})
    if (y==0) {lon[i] <- NA} 
    
    
    
    z <-  tryCatch({
      lat[i] <- unlist(temp[[i]][[3]])}, error=function(e){ return(0)})
    if (z==0) {lat[i] <- NA} 
    
    
    
  }
  
  m <- rep(x, 2250) # 2250 ticks
  
  dta <- data.frame(lon=lon, lat=lat, id=m)
  
  
  dfa <- rbind(dfa, dta)
}