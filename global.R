library(shiny)
library(shinydashboard)
library(dashboardthemes)
library(data.table)
library(gsheet)
library(tidyverse)
library(tidygeocoder)
library(leaflet)
library(leaflet.extras)
library(leaflet.providers)
library(leafpop)
library(htmltools)
library(htmlwidgets)
library(lubridate)
library(R.utils)
library(DT)
library(plotly)


data <- setDT(gsheet2tbl('https://docs.google.com/spreadsheets/d/1rayKINN047cT7h65O0fcdtHKUBPjz91gyQuyU2D4XJI/edit?usp=sharing'))
setnames(data, c("Name", "Area", "Address", "latitude", "longitude", "Recommended",
                 "Notes_1", "Visit Date", "Friendliness", "Drink Taste",
                 "Environment", "Experience", "Drink Order", "Visit Notes"))

data <- data[-c(1:2)]

#addresses_coded <- readRDS("data/addresses_coded.RDS")
# addresses_coded <- addresses_coded[, .(Name, latitude, longitude)]
# addresses_coded <- rbindlist(list(addresses_coded,
#                                   data.table(Name = "Workhorse Coffee Bar",
#                                              latitude = 44.9645462495215,
#                                              longitude = -93.19800957447491)))
#saveRDS(addresses_coded, "data/addresses_coded.RDS")

#data <- merge(data, addresses_coded, by = "Name")

image_files <- list.files("www", full.names = TRUE, pattern = "\\.(png|jpg|jpeg|gif)$")
with_images <- gsub("www/", "", image_files)
with_images <- gsub(".jpeg", "", with_images)
images <- data.table(Name = with_images, 
                     image_file = gsub("www/", "", image_files))

data <- merge(data, images, by = "Name", all.x = TRUE)

data[, `Visit Date` := mdy(`Visit Date`)]

data[, visited := ifelse(is.na(`Visit Date`), "Not yet!",
                         ifelse(`Visit Date` <= Sys.Date(), "Yep!", "Up next!"))]

#visited and image
data[!is.na(image_file), popup_text := paste0("Name: ", Name, "<br>", 
                                              "Date of visit: ", `Visit Date`, "<br>",
                                              "Drink Order: ", `Drink Order`, "<br>",
                                              "Notes: ", `Visit Notes`, "<br>",
                                              popupImage(image_file, embed = FALSE, width = 200))]

#visited, no image
data[is.na(image_file) & !is.na(`Visit Date`), popup_text := paste0("Name: ", Name, "<br>", 
                                                                    "Date of visit: ", `Visit Date`, "<br>",
                                                                    "Drink Order: ", `Drink Order`, "<br>",
                                                                    "Notes: ", `Visit Notes`)]

#not visited, no image
data[is.na(image_file) & is.na(`Visit Date`), popup_text := paste0("Name: ", Name, "<br>", 
                                                                   "Recommended Drink or Notes: ", Recommended)]

data[visited == "Up next!", popup_text := paste0("Name: ", Name, "<br>", 
                                                 "Recommended Drink or Notes: ", Recommended)]

to_num <- c("Friendliness", "Drink Taste", "Environment", "Experience")
data[, (to_num) := lapply(.SD, as.numeric), .SDcols = to_num]
data[, `Total Score` := rowSums(.SD), .SDcols = to_num]

data_long <- melt(data[visited == "Yep!", .(Name, Friendliness, `Drink Taste`, Environment, Experience, `Total Score`)],
                id.vars = "Name", 
                measure.vars = c("Friendliness", "Drink Taste", "Environment", "Experience", "Total Score"),
                variable.name = "Measure", 
                value.name = "Score")

pal <- colorFactor(palette = c("#fb9062", "#da668a", "#895b9f"), domain = data$visited)

barbie_theme_colors <- c(
  text    = '#a62675ff',
  panel   = '#fdf6faff',
  border  = '#d74ea2ff',
  lighter = '#f5d1e6ff',
  light   = '#eeb4d7ff',
  medium  = '#d74ea2ff',
  dark    = '#bf2986ff'
)

theme_barbie <- function(){
  
  # CUSTOM THEME:
  ggplot2::theme(
    panel.grid.minor = element_blank(),
    panel.grid.major = element_blank(),
    text = element_text(color = barbie_theme_colors["text"], family = "Verdana"),
    title = element_text(size=20),
    panel.background = element_rect(fill = barbie_theme_colors["panel"]),
    panel.border = element_rect(fill = NA, color = barbie_theme_colors["border"],linewidth=1.2),
    axis.title = element_text(size=17),
    axis.text = element_text(size=13,color = barbie_theme_colors["text"]),
    axis.ticks = element_line(color = barbie_theme_colors["border"],linewidth=1),
    legend.background = element_rect(fill = barbie_theme_colors["panel"], color = NA),
    strip.background = element_rect(fill = barbie_theme_colors["lighter"], colour = barbie_theme_colors["border"]),
    strip.text = element_text(colour = barbie_theme_colors["text"]),
  )
}

scale_fill_barbie <- function(...) {
  ggplot2::scale_fill_gradient(low = '#eeb4d7ff', high = '#bf2986ff', ...)
}
scale_color_barbie <- function(...) {
  ggplot2::scale_color_gradient(low = '#eeb4d7ff', high = '#bf2986ff', ...)
}

data[, latitude := as.numeric(latitude)]
data[, longitude := as.numeric(longitude)]

