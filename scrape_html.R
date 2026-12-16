# ==============================================================================
# File: scrape_html.R
# Purpose: Parse locally saved Beehive.govt.nz Health portfolio search-result
#          HTML pages into a tidy tibble.
# Author: Haoyuan Liu (STATS 220, University of Auckland)
# Dependencies: rvest, dplyr, purrr, stringr, tibble (loaded via tidyverse/rvest)
# ==============================================================================

scrape_search_results <- function(page_path) {
  # Read saved local HTML file
  html_doc <- read_html(page_path)

  # Extract each Beehive search-result teaser card
  nodes <- html_doc %>%
    html_elements("article.node--view-mode-teaser")

  # Parse each card into one structured row
  map_df(nodes, function(node) {
    content_type <- node %>%
      html_element(".meta__content-type") %>%
      html_text2() %>%
      str_squish()

    title_element <- node %>%
      html_element(".field--name-node-title a")

    title <- title_element %>%
      html_text2() %>%
      str_squish()

    url <- title_element %>%
      html_attr("href")

    url <- if_else(
      is.na(url),
      NA_character_,
      paste0("https://www.beehive.govt.nz", url)
    )

    date_element <- node %>%
      html_element("time")

    datetime <- date_element %>%
      html_attr("datetime")

    date_text <- date_element %>%
      html_text2() %>%
      str_squish()

    summary <- node %>%
      html_element(".field--name-body") %>%
      html_text2() %>%
      str_squish()

    # Collapse multiple ministers/portfolios per release with ';' for later separation
    minister <- node %>%
      html_elements(".tag--minister a") %>%
      html_text2() %>%
      str_squish() %>%
      paste(collapse = ";")

    portfolio <- node %>%
      html_elements(".taxonomy-term--type-portfolios a") %>%
      html_text2() %>%
      str_squish() %>%
      paste(collapse = ";")

    tibble(
      source_file = basename(page_path),
      content_type = content_type,
      datetime = datetime,
      date_text = date_text,
      title = title,
      url = url,
      ministers = minister,
      portfolios = portfolio,
      summary = summary
    )
  })
}
