# NZ Beehive Health Portfolio: Policy Theme Analysis (R)

An end-to-end R data pipeline that parses official New Zealand Government ([Beehive.govt.nz](https://www.beehive.govt.nz/portfolio/nationalactnew-zealand-first-coalition-government-2023-2026/health)) Health portfolio releases (96 records across 4 saved search pages), joins minister metadata from Wikipedia, classifies releases into 7 health policy themes via regex rules, and visualises minister-level theme distribution.

Developed by **Haoyuan Liu** as part of STATS 220 (Data Technologies) at the University of Auckland.

## Output Visualisation

![Health policy themes in recent Beehive releases](my_viz.png)

## Pipeline Overview

1. **HTML Parsing (`scrape_html.R`)**: Custom `rvest` + `purrr::map_df` parser extracting content type, title, URL, timestamp, summary, ministers, and portfolios from locally saved Beehive HTML pages.
2. **Cleaning & Multi-Source Collection (`01_collect_and_clean.R`)**: Deduplicates records (`distinct()`), parses ISO timestamps, audits missing values across key fields, expands multi-minister entries (`separate_rows()`), and queries Wikipedia minister infobox metadata.
3. **Text Classification & Visualisation (`02_classify_and_visualise.R`)**: Joins Beehive and Wikipedia datasets (`left_join()`), classifies titles and summaries into 7 health policy themes using `case_when()` and `str_detect()`, and exports a ranked horizontal stacked bar chart (`ggplot2`).

## Repository Structure

- `scrape_html.R` — Custom `rvest` parser function for Beehive search-result teaser cards
- `01_collect_and_clean.R` — Data ingestion, cleaning, missing-value checks, and Wikipedia API lookup
- `02_classify_and_visualise.R` — Dataset merge, keyword-based theme classification, and `ggplot2` chart generation
- `my_viz.png` — Final exported visualisation (300 DPI)
- `index.html` — Full rendered RMarkdown HTML report (with collapsible code blocks)

## Notes on Reproducibility & Data Ethics

- **Local HTML input**: To respect Beehive.govt.nz scraping protections and avoid automated over-requesting, the four source search pages were saved manually to a local `html/` directory prior to parsing. Raw HTML snapshots are omitted from this repository in accordance with [Beehive copyright guidelines](https://www.beehive.govt.nz/copyright).
- **Course helper script**: `01_collect_and_clean.R` sources `get_wikipedia_infobox.R`, a helper utility provided in STATS 220 for querying the [MediaWiki API](https://www.mediawiki.org/wiki/API:Main_page). All parsing, cleaning, joining, classification, and visualisation code in this repository is my own work.
