# ==============================================================================
# File: 02_classify_and_visualise.R
# Purpose: Join Beehive Health releases with Wikipedia metadata, classify
#          releases into 7 health policy themes via regex rules, and export
#          the minister-level stacked bar chart.
# Author: Haoyuan Liu (STATS 220, University of Auckland)
# Inputs:  beehive.rds, ministers.rds
# Output:  my_viz.png (300 DPI)
# ==============================================================================

library(tidyverse)

# 1. Load cleaned datasets -----------------------------------------------------
beehive <- readRDS("beehive.rds")
ministers <- readRDS("ministers.rds")

# Standardise one Wikipedia page title per minister for consistent chart labels
minister_info <- ministers %>%
  group_by(minister) %>%
  summarise(
    page_name = first(page_name),
    .groups = "drop"
  )

# 2. Reshape multi-minister releases and join metadata -------------------------
beehive_text <- beehive %>%
  separate_rows(ministers, sep = ";") %>%
  mutate(
    minister = str_squish(ministers),
    text = str_to_lower(paste(title, summary))
  ) %>%
  select(
    title,
    date,
    year,
    content_type,
    minister,
    portfolios,
    summary,
    text
  )

combined_data <- beehive_text %>%
  left_join(minister_info, by = c("minister" = "minister"))

# 3. Rule-based health policy theme classification -----------------------------
# Note: Rules are evaluated in priority order (mutually exclusive assignment).
theme_data <- combined_data %>%
  mutate(
    health_theme = case_when(
      str_detect(text, "hospital|\\bed\\b|emergency department|ward|invercargill|wairarapa|palmerston north|nelson") ~ "Hospitals and facilities",
      str_detect(text, "ambulance|emergency|frontline") ~ "Emergency and frontline care",
      str_detect(text, "pharmac|medicine|medicines|vaccine|vaccination|flu") ~ "Medicines and vaccines",
      str_detect(text, "mental health|addiction|suicide") ~ "Mental health",
      str_detect(text, "cancer|screening|endoscopy|diagnostic") ~ "Screening and diagnostics",
      str_detect(text, "appointment|board|commission|authority") ~ "Appointments and governance",
      TRUE ~ "Other health policy"
    )
  )

# 4. Aggregate counts and generate visualisation -------------------------------
plot_data <- theme_data %>%
  count(minister, page_name, health_theme, name = "number_of_releases") %>%
  group_by(minister) %>%
  mutate(total_releases = sum(number_of_releases)) %>%
  ungroup() %>%
  mutate(
    minister_label = fct_reorder(str_wrap(page_name, width = 25), total_releases)
  )

health_theme_plot <- ggplot(
  plot_data,
  aes(
    x = minister_label,
    y = number_of_releases,
    fill = health_theme
  )
) +
  geom_col(width = 0.75) +
  coord_flip() +
  scale_fill_brewer(palette = "Set2") +
  labs(
    title = "Health policy themes in recent Beehive releases",
    subtitle = "Counts show minister involvement in Health portfolio releases saved from Beehive search result pages",
    x = "Minister",
    y = "Number of release involvements",
    fill = "Health policy theme",
    caption = "Data sources: Beehive.govt.nz Health portfolio search results and Wikipedia minister infobox data."
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold"),
    legend.position = "bottom"
  )

health_theme_plot

ggsave(
  filename = "my_viz.png",
  plot = health_theme_plot,
  width = 10,
  height = 6,
  dpi = 300
)
