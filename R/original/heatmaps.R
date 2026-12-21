library(ggmap)
library(ggplot2)
require(gridExtra)
require(rgdal)
library(sf)
library(readr)
# please change path if needed
setwd("model/data")

# register in GoogleMaps with API
register_google(key = Sys.getenv("GOOGLE_MAPS_API_KEY"))


b1 <- st_read("bui_projected.gpkg")

dfc <- read_csv("output/sunday4.csv")

dfa.8 <- dfa
dfa.9 <- dfa
dfa.15 <- dfa
dfa.11 <- dfa
dfa.12 <- dfa
dfa.13 <- dfa
dfa.14 <- dfa
dfa.17 <- dfa

h1 <- ggplot() + 
  geom_polygon(data=b1, mapping=aes(long, lat, group = group), col="black", fill="grey") +
  geom_path(aes(x = lon, y = lat), col="red", size=0.5, alpha=1, data = dfa.8) +
  stat_density2d(aes(x = lon, y = lat, fill = ..level..), show.legend = FALSE, bins = 5, data = dfa.8, 
                 alpha=0.3, n=100, size=1, contour=T,binwidth=c(1, 10), adjust = c(0.2, 0.2),
                 geom = "polygon" ) + 
  scale_fill_gradient(low = "green", high = "yellow") +
  theme(legend.position = "none") +
  theme_bw() +
  ggtitle("Sunday, 8-9")

h2 <- ggplot() + 
  geom_polygon(data=b1, mapping=aes(long, lat, group = group), col="black", fill="grey") +
  geom_path(aes(x = lon, y = lat), col="red", size=0.1, alpha=0.7, data = dfa.9) +
  stat_density2d(aes(x = lon, y = lat, fill = ..level..), show.legend = FALSE, bins = 5, data = dfa.9, 
                 alpha=0.3, n=100, size=1, contour=T,binwidth=c(1, 10), adjust = c(0.51, 0.5),
                 geom = "polygon" ) + 
  scale_fill_gradient(low = "green", high = "yellow") +
  theme_bw() +
  ggtitle("Sunday, 9-10")

h3 <- ggplot() + 
  geom_polygon(data=b1, mapping=aes(long, lat, group = group), col="black", fill="grey") +
  geom_path(aes(x = lon, y = lat), col="red", size=0.2, alpha=0.2, data = dfa.10) +
  theme(legend.position = "none") +
  stat_density2d(aes(x = lon, y = lat, fill = ..level..), show.legend = FALSE, bins = 5, data = dfa.10, 
                                 alpha=0.3, n=100, size=1, contour=T,binwidth=c(1, 10), adjust = c(2, 1),
                 geom = "polygon" ) + 
                  scale_fill_gradient(low = "green", high = "yellow") +
                   theme_bw() +
  ggtitle("Sunday, 10-11")


h4 <- ggplot() + 
  geom_polygon(data=b1, mapping=aes(long, lat, group = group), col="black", fill="grey") +
  geom_path(aes(x = lon, y = lat), col="red", size=0.2, alpha=0.08, data = dfa.11) +
  stat_density2d(aes(x = lon, y = lat, fill = ..level..), show.legend = FALSE, bins = 7, data = dfa.11, 
                 alpha=0.3, n=100, size=1, contour=T, adjust = c(3, 4),
                 geom = "polygon" ) + 
  scale_fill_gradient(low = "green", high = "yellow") +
  theme_bw() +
  ggtitle("Sunday, 11-12")


h5 <- ggplot() + 
  geom_polygon(data=b1, mapping=aes(long, lat, group = group), col="black", fill="grey") +
  geom_path(aes(x = lon, y = lat), col="red", size=0.2, alpha=0.08, data = dfa.14) +
  stat_density2d(aes(x = lon, y = lat, fill = ..level..), show.legend = FALSE, bins = 7, data = dfa.14, 
                 alpha=0.3, n=100, size=1, contour=T, adjust = c(3, 4),
                 geom = "polygon" ) + 
  scale_fill_gradient(low = "green", high = "yellow") +
  theme_bw() +
  ggtitle("Sunday, 12-13")

h6 <- ggplot() + 
  geom_polygon(data=b1, mapping=aes(long, lat, group = group), col="black", fill="grey") +
  geom_path(aes(x = lon, y = lat), col="red", size=0.2, alpha=0.4, data = dfa.17) +
  stat_density2d(aes(x = lon, y = lat, fill = ..level..), show.legend = FALSE, bins = 7, data = dfa.17, 
                 alpha=0.3, n=100, size=1, contour=T, adjust = c(2, 2),
                 geom = "polygon" ) + 
  scale_fill_gradient(low = "green", high = "yellow") +
  theme_bw() +
  ggtitle("Sunday, 17-18")

require(patchwork)
h1 + h2 + h3 + h4 + plot_layout(ncol = 2)


library(RColorBrewer)
k <- 11
my.cols <- rev(brewer.pal(k, "RdYlBu"))

smoothScatter(dfa.12, nrpoints=100000, colramp=colorRampPalette(my.cols), pch=1,
              cex=0.01)

smoothScatter(dfa.14, nrpoints=100000, colramp=colorRampPalette(my.cols), pch=1,
              cex=0.01)


smoothScatter(dfa.9, nrpoints=100000, colramp=colorRampPalette(my.cols), pch=1,
              cex=0.01)


palette <- hcl.colors(30, palette = "inferno")
smoothScatter(dfa.11,  colramp = colorRampPalette(palette), asp=2, nbin = 150)
