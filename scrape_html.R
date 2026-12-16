# Helper function to parse saved Beehive.govt.nz Health portfolio search result HTML pages
# Author: Haoyuan Liu (STATS 220, University of Auckland)

scrape_search_results <- function(page_path) {
  # Read HTML
  html_doc <- read_html(page_path)
  
  # Extract each Beehive result card
  nodes <- html_doc %>% 
    html_elements("article.node--view-mode-teaser")
  
  # Map over each individual result
  map_df(nodes, function(node) {
    
    # Content type
    content_type <- node %>%
      html_element(".meta__content-type") %>%
      html_text2() %>%
      str_squish()
    
    # Title and link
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
    
    # Date
    date_element <- node %>% 
      html_element("time")
    
    datetime <- date_element %>% 
      html_attr("datetime")
    
    date_text <- date_element %>% 
      html_text2() %>%
      str_squish()
    
    # Summary
    summary <- node %>% 
      html_element(".field--name-body") %>% 
      html_text2() %>%
      str_squish()
    
    # Ministers
    minister <- node %>%
      html_elements(".tag--minister a") %>%
      html_text2() %>%
      str_squish() %>%
      paste(collapse = ";")
    
    # Portfolios
    portfolio <- node %>%
      html_elements(".taxonomy-term--type-portfolios a") %>%
      html_text2() %>%
      str_squish() %>%
      paste(collapse = ";")
    
    # Combine individual results into a tidy tibble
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
