# Step 1: Parse local Beehive HTML pages, audit missing values, and fetch Wikipedia minister infobox data
# Author: Haoyuan Liu (STATS 220, University of Auckland)

# Load packages
library(tidyverse)
library(jsonlite)
library(rvest)

# Create a vector of saved HTML files
html_files <- list.files(
  path = "html",
  pattern = "\\.html?$",
  full.names = TRUE
)

html_files
length(html_files)

# Load the Beehive scraping function
source("scrape_html.R")

# Scrape Beehive data from saved HTML files
beehive <- map_df(html_files, scrape_search_results)

# Check the raw Beehive data
glimpse(beehive)
nrow(beehive)
head(beehive)

# Remove duplicate rows
beehive <- beehive %>%
  distinct()

# Create date variables
beehive <- beehive %>%
  mutate(
    date = as.Date(str_sub(datetime, 1, 10)),
    year = as.integer(str_sub(datetime, 1, 4))
  )

# Check the cleaned Beehive data
glimpse(beehive)
nrow(beehive)

# Check missing values in key columns
beehive %>%
  summarise(
    missing_title = sum(is.na(title) | title == ""),
    missing_datetime = sum(is.na(datetime) | datetime == ""),
    missing_ministers = sum(is.na(ministers) | ministers == ""),
    missing_portfolios = sum(is.na(portfolios) | portfolios == ""),
    missing_summary = sum(is.na(summary) | summary == "")
  )

# Save Beehive data
saveRDS(beehive, "beehive.rds")
write_csv(beehive, "beehive.csv")

# Create a vector of unique minister names
minister_names <- beehive %>%
  select(ministers) %>%
  separate_rows(ministers, sep = ";") %>%
  mutate(ministers = str_squish(ministers)) %>%
  filter(!is.na(ministers), ministers != "") %>%
  distinct(ministers) %>%
  pull(ministers)

minister_names
length(minister_names)

# Load the Wikipedia API function
source("get_wikipedia_infobox.R")

# Get minister information from Wikipedia
ministers <- map_df(minister_names, get_wikipedia_infobox)

# Check the raw minister data
glimpse(ministers)
head(ministers)

# Remove duplicate rows
ministers <- ministers %>%
  distinct()

# Check whether Wikipedia matched the correct pages
ministers %>%
  distinct(minister, page_name)

# Save minister data
saveRDS(ministers, "ministers.rds")
write_csv(ministers, "ministers.csv")
