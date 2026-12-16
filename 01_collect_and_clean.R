# ==============================================================================
# File: 01_collect_and_clean.R
# Purpose: Ingest locally saved Beehive Health portfolio HTML pages, clean and
#          audit missing values, and query Wikipedia minister infobox metadata.
# Author: Haoyuan Liu (STATS 220, University of Auckland)
# Inputs:
#   - html/*.html (4 manually saved Beehive search pages; omitted from repo)
#   - scrape_html.R (custom parser in this repository)
#   - get_wikipedia_infobox.R (course-provided STATS 220 MediaWiki API helper)
# Outputs:
#   - beehive.rds, beehive.csv
#   - ministers.rds, ministers.csv
# ==============================================================================

library(tidyverse)
library(jsonlite)
library(rvest)

source("scrape_html.R")

# 1. Locate and parse locally saved Beehive HTML pages -------------------------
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

# Audit missing values across key fields before downstream analysis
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

# 2. Extract unique minister names and fetch Wikipedia infobox data ------------
minister_names <- beehive %>%
  select(ministers) %>%
  separate_rows(ministers, sep = ";") %>%
  mutate(ministers = str_squish(ministers)) %>%
  filter(!is.na(ministers), ministers != "") %>%
  distinct(ministers) %>%
  pull(ministers)

# Course-provided helper querying the MediaWiki API
source("get_wikipedia_infobox.R")

ministers <- map_df(minister_names, get_wikipedia_infobox) %>%
  distinct()

# Verify that Wikipedia API lookups matched the intended minister pages
minister_match_check <- ministers %>%
  distinct(minister, page_name)

saveRDS(ministers, "ministers.rds")
write_csv(ministers, "ministers.csv")
