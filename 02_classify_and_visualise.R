# Step 2: Join Beehive releases with Wikipedia metadata, classify health policy themes, and plot results
# Author: Haoyuan Liu (STATS 220, University of Auckland)

# Load packages
library(tidyverse)

# Load saved datasets
beehive <- readRDS("beehive.rds")
ministers <- readRDS("ministers.rds")

# Create one row of Wikipedia information for each minister
minister_info <- ministers %>%
  group_by(minister) %>%
  summarise(
    page_name = first(page_name),
    .groups = "drop"
  )

# Prepare Beehive data for text analysis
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

# Combine Beehive data with Wikipedia minister data
combined_data <- beehive_text %>%
  left_join(minister_info, by = c("minister" = "minister"))

# Classify health policy themes using text data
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

# Count minister involvement by health theme
plot_data <- theme_data %>%
  count(minister, page_name, health_theme, name = "number_of_releases") %>%
  group_by(minister) %>%
  mutate(total_releases = sum(number_of_releases)) %>%
  ungroup() %>%
  mutate(
    minister_label = fct_reorder(str_wrap(page_name, width = 25), total_releases)
  )

# Create the visualisation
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

# Display the visualisation
health_theme_plot

# Save the visualisation
ggsave(
  filename = "my_viz.png",
  plot = health_theme_plot,
  width = 10,
  height = 6,
  dpi = 300
)
