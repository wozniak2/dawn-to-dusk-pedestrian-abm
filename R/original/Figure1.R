
library(ggmap)
library(ggplot2)
require(gridExtra)
require(rgdal)

# please change path if needed
setwd("model/data")

# load shapefile
b1 <- readOGR(".","bui")

m3 <- ggplot(b1, aes(long, lat, group = group)) + 
  geom_polygon(col="red", fill="green") + 
  geom_point(aes(x=16.9331, y=52.4067), fill="grey48", col="blue", size=5, shape=13, stroke=1.5) +
  
  geom_point(aes(x=16.9308, y=52.4087), fill="blue", col="blue", shape=13, size=5, stroke=1.5) +
  geom_point(aes(x=16.9345, y=52.4099), fill="blue", col="blue", shape=13, size=5, stroke=1.5) +
  geom_point(aes(x=16.9375, y=52.4085), fill="blue", col="blue", shape=13, size=5, stroke=1.5) +
  
  geom_point(aes(x=16.932, y=52.4099), fill="blue", col="blue", shape=13, size=5, stroke=1.5) +
  
  geom_point(aes(x=16.931, y=52.407), fill="blue", col="blue", shape=13, size=5, stroke=1.5) +
  
  geom_point(aes(x=16.9372, y=52.407), fill="blue", col="blue", shape=13, size=5, stroke=1.5) +
  geom_point(aes(x=16.9367, y=52.4098), fill="blue", col="blue", shape=13, size=5, stroke=1.5) +
  
  geom_segment(aes(x = 16.9375, y = 52.4066, xend = 16.9305, yend = 52.4066),
               arrow = arrow(length = unit(0.2, "cm"), ends="both")) +
  annotate("text", x = 16.934, y = 52.40655, label = "~450m") +
  geom_segment(aes(x = 16.9305, y = 52.4068, xend = 16.9305, yend = 52.4098), 
               arrow = arrow(length = unit(0.2, "cm"), ends="both")) +
  annotate("text", x = 16.93035, y = 52.40833, label = "~450m", angle=90) +
 # geom_point(aes(x=16.93444, y=52.40773), col="black", size=5) +
  theme_bw()
m3
# register in GoogleMaps with API
register_google(key = Sys.getenv("GOOGLE_MAPS_API_KEY"))

# download the map
map1 <- get_googlemap(center = c(lon = 16.9335, lat = 52.4084), zoom=17, maptype = "satellite",
                             style=c(feature = "all", element="labels",visibility="off"))

map2 <- get_googlemap(center = c(lon = 16.9335, lat = 52.4084), zoom=17, maptype = "roadmap",
                      style=c(feature = "all", element="labels",visibility="off"))

map3 <- get_googlemap(center = c(lon = 16.934991303944155, lat = 52.43170513178844), zoom=18, maptype = "satellite",
                      style=c(feature = "all", element="labels",visibility="off"))

map4 <- get_googlemap(center = c(lon = 16.923393431783992, lat = 52.40586867602885), zoom=15, maptype = "hybrid",
                      style=c(feature = "all", element="labels",visibility="off"))


m1 <- ggmap(map1)
m2 <- ggmap(map2) + geom_point(aes(x=16.9323, y=52.4073), col="red", size=5)
ggmap(map3)
ggmap(map4)

F3 <- grid.arrange(m1, m3, nrow = 1)
ggsave(file="Figure3.tiff", F3, device='tiff', dpi=300)

############################################################################

mean(as.numeric(dfc$q1.walk) / as.numeric(dfc$agents.no), na.rm=TRUE)
mean(as.numeric(dfc$q2.walk) / as.numeric(dfc$agents.no), na.rm=TRUE)
mean(as.numeric(dfc$q3.walk) / as.numeric(dfc$agents.no), na.rm=TRUE)
mean(as.numeric(dfc$q4.walk) / as.numeric(dfc$agents.no), na.rm=TRUE)

mean(as.numeric(dfc$q1.speed), na.rm=TRUE)

mean(as.numeric(dfc$q2.speed), na.rm=TRUE)
mean(as.numeric(dfc$q3.speed), na.rm=TRUE)
mean(as.numeric(dfc$q4.speed), na.rm=TRUE)

F7 <- ggplot() + 
  geom_sf(data = b1, col="red", fill = "grey", alpha=0.1) +
  geom_segment(aes(x = 16.9373, y = 52.4083, xend = 16.9305, yend = 52.4083), alpha=0.5, lwd=0.5) +
  geom_segment(aes(x = 16.934, y = 52.4067, xend = 16.934, yend = 52.4098), alpha=0.8, lwd=0.5) +
  
  annotate("text", x = 16.9315, y = 52.41, label = "Q1", size=7) +
  annotate("text", x = 16.9315, y = 52.4095, label = "Speed: 1.2 m/s", size=6) +
  annotate("text", x = 16.9315, y = 52.4093, label = "Density: 0.174", size=6) +
  
  annotate("text", x = 16.9315, y = 52.408, label = "Q3", size=7) +
  annotate("text", x = 16.9315, y = 52.4076, label = "Speed: 1.04 m/s", size=6) +
  annotate("text", x = 16.9315, y = 52.4074, label = "Density: 0.355", size=6) +

  annotate("text", x = 16.936, y = 52.41, label = "Q2", size=7) +
  annotate("text", x = 16.936, y = 52.4095, label = "Speed: 1.055 m/s", size=6) +
  annotate("text", x = 16.936, y = 52.4093, label = "Density: 0.282", size=6) +
  
  annotate("text", x = 16.936, y = 52.408, label = "Q4", size=7) +
  annotate("text", x = 16.936, y = 52.4076, label = "Speed: 1.15 m/s", size=6) +
  annotate("text", x = 16.936, y = 52.4074, label = "Density: 0.218", size=6) +
   
#  geom_point(aes(x=16.9331, y=52.4067), alpha=0.1, fill="grey48", col="blue", size=5, shape=13, stroke=1) +
  
#  geom_point(aes(x=16.9308, y=52.4087),alpha=0.1, fill="blue", col="blue", shape=13, size=5, stroke=1) +
#  geom_point(aes(x=16.9345, y=52.4099),alpha=0.1, fill="blue", col="blue", shape=13, size=5, stroke=1) +
#  geom_point(aes(x=16.9375, y=52.4085), alpha=0.1,fill="blue", col="blue", shape=13, size=5, stroke=1) +
  
#  geom_point(aes(x=16.932, y=52.4099), alpha=0.1,fill="blue", col="blue", shape=13, size=5, stroke=1) +
  
#  geom_point(aes(x=16.931, y=52.407),alpha=0.1, fill="blue", col="blue", shape=13, size=5, stroke=1) +
  
#  geom_point(aes(x=16.9372, y=52.407), alpha=0.1,fill="blue", col="blue", shape=13, size=5, stroke=1) +
#  geom_point(aes(x=16.9367, y=52.4098),alpha=0.1, fill="blue", col="blue", shape=13, size=5, stroke=1) +
  
  theme_bw()
  

ggsave(file="Figure7.tiff", F7, device='tiff', dpi=300)






