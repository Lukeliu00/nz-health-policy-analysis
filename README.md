# NZ Beehive Health Portfolio: Policy Theme Analysis (R)

An R data pipeline parsing 96 New Zealand Government ([Beehive.govt.nz](https://www.beehive.govt.nz/portfolio/nationalactnew-zealand-first-coalition-government-2023-2026/health)) Health portfolio releases across 4 saved search pages, standardising minister names via Wikipedia, and classifying releases into 7 health policy themes.

**Full HTML Report:** [https://lukeliu00.github.io/nz-health-policy-analysis/](https://lukeliu00.github.io/nz-health-policy-analysis/)

![Health policy themes in recent Beehive releases](my_viz.png)

## Key Findings

- **Uneven minister involvement:** Simeon Brown accounts for the most release involvements, followed by Matt Doocey and David Seymour, while Casey Costello, Mark Mitchell, and Brooke van Velden appear in only a few.
- **Infrastructure dominates:** *Hospitals and facilities* is the largest theme overall, driven mainly by Simeon Brown's releases.
- **Distinct ministerial focus:** *Medicines and vaccines* makes up the majority of releases involving David Seymour.

## Files & Usage

- `scrape_html.R` — Custom `rvest` parser (`scrape_search_results()`) extracting metadata, summaries, ministers, and portfolios from local Beehive HTML pages.
- `01_collect_and_clean.R` — Parses `html/*.html`, deduplicates records, audits missing values (`missing_summary`), and fetches Wikipedia infobox titles (`minister_match_check`).
- `02_classify_and_visualise.R` — Joins Beehive and Wikipedia data, classifies text into 7 themes (*Hospitals and facilities*, *Emergency and frontline care*, *Medicines and vaccines*, *Mental health*, *Screening and diagnostics*, *Appointments and governance*, *Other health policy*) via `case_when()`, and exports `my_viz.png`.
- `index.html` — Rendered RMarkdown report with collapsible code blocks.

**Requirements:** `tidyverse`, `rvest`, `jsonlite`. Place saved pages in `html/` and run `01_collect_and_clean.R` then `02_classify_and_visualise.R`.

## Limitations & Attribution

- **Sample scope:** Covers 4 manually saved search pages (96 releases), not the full 2023–2026 term.
- **Classification & label artefacts:** `case_when()` assigns one theme per release in priority order (missing multi-topic overlap), and direct `page_name` joins retain Wikipedia disambiguation suffixes (e.g., `Mark Mitchell (New Zealand politician)`).
- **Data & helper attribution:** Raw HTML snapshots are omitted per [Beehive copyright guidelines](https://www.beehive.govt.nz/copyright). `01_collect_and_clean.R` sources `get_wikipedia_infobox.R`, a STATS 220 course helper for the [MediaWiki API](https://www.mediawiki.org/wiki/API:Main_page); all other code is my own.
