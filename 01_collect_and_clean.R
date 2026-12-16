# Step 1: Parse local Beehive HTML pages, audit missing values, and query Wikipedia metadata.
# Author: Haoyuan Liu (STATS 220, University of Auckland)
# Requires: html/*.html, scrape_html.R, get_wikipedia_infobox.R (STATS 220 course helper)

library(tidyverse)
library(jsonlite) # Required by get_wikipedia_infobox.R
library(rvest)

source("scrape_html.R")

html_files <- list.files(
  path = "html",
  pattern = "\\.html?$",
  full.names = TRUE
)

beehive <- map_df(html_files, scrape_search_results) %>%
  distinct() %>%
  mutate(
    date = as.Date(str_sub(datetime, 1, 10)),
    year = as.integer(str_sub(datetime, 1, 4))
  )

missing_summary <- beehive %>%
  summarise(
    missing_title = sum(is.na(title) | title == ""),
    missing_datetime = sum(is.na(datetime) | datetime == ""),
    missing_ministers = sum(is.na(ministers) | ministers == ""),
    missing_portfolios = sum(is.na(portfolios) | portfolios == ""),
    missing_summary = sum(is.na(summary) | summary == "")
  )

saveRDS(beehive, "beehive.rds")
write_csv(beehive, "beehive.csv")

minister_names <- beehive %>%
  select(ministers) %>%
  separate_rows(ministers, sep = ";") %>%
  mutate(ministers = str_squish(ministers)) %>%
  filter(!is.na(ministers), ministers != "") %>%
  distinct(ministers) %>%
  pull(ministers)

source("get_wikipedia_infobox.R")

ministers <- map_df(minister_names, get_wikipedia_infobox) %>%
  distinct()

minister_match_check <- ministers %>%
  distinct(minister, page_name)

saveRDS(ministers, "ministers.rds")
write_csv(ministers, "ministers.csv")
