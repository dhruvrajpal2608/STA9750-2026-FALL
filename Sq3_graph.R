library(dplyr)
library(ggplot2)
library(scales)

# 1. Aggregate cleanly to ONE row per team for the 2023-24 season
plot_clean <- combined_features |>
  filter(Season_End_Year == 2024) |>
  group_by(Squad) |>
  summarise(
    combined_buildup_share = mean(
      cross_share + throughball_share + turnover_share + cutback_proxy_share,
      na.rm = TRUE
    ),
    .groups = "drop"
  ) |>
  # Guardrail: if shares were stored as 0-100 instead of 0-1, rescale to proportions
  mutate(
    combined_buildup_share = ifelse(
      combined_buildup_share > 1,
      combined_buildup_share / 100,
      combined_buildup_share
    )
  )

# 2. Clean, publication-ready horizontal bar chart
ggplot(plot_clean, aes(x = reorder(Squad, combined_buildup_share), y = combined_buildup_share)) +
  geom_col(fill = "green", width = 0.70) +
  geom_text(
    aes(label = percent(combined_buildup_share, accuracy = 0.1)),
    hjust = -0.15,
    size = 3.2,
    fontface = "bold",
    color = "#1f2937"
  ) +
  coord_flip() +
  scale_y_continuous(
    labels = percent_format(accuracy = 1),
    limits = c(0, max(plot_clean$combined_buildup_share) * 1.15)
  ) +
  labs(
    title = "2023–24 EPL Combined Direct Build-Up Share",
    subtitle = "Share of open-play shots via crosses, through balls, high turnovers & cutbacks",
    x = NULL,
    y = "Share of Open-Play Shots"
  ) +
  theme_minimal(base_size = 11) +
  theme(
    # Aligns title/subtitle to the far left edge so they never get cut off
    plot.title.position = "plot",
    plot.title = element_text(face = "bold", size = 13, margin = margin(b = 4)),
    plot.subtitle = element_text(size = 9.5, color = "#4b5563", margin = margin(b = 10)),
    axis.text.y = element_text(size = 9.5, color = "#111827"),
    axis.text.x = element_text(size = 9, color = "#374151"),
    axis.title.x = element_text(size = 10, margin = margin(t = 8)),
    panel.grid.major.y = element_blank(),
    panel.grid.minor = element_blank(),
    plot.margin = margin(t = 12, r = 18, b = 12, l = 12)
  )


# 2. 
plot_df <- combined_features |>
  filter(Season_End_Year == 2024) |>
  select(
    Squad,
    Crosses       = cross_share,
    `Through Balls` = throughball_share,
    `High Turnovers` = turnover_share,
    `Cutbacks (Proxy)` = cutback_proxy_share
  ) |>
  pivot_longer(
    cols = -Squad,
    names_to = "Build_Up_Action",
    values_to = "Share"
  )

# Stacked horizontal bar chart ordered by total combined build-up share
ggplot(plot_df, aes(x = reorder(Squad, Share, FUN = sum), y = Share, fill = Build_Up_Action)) +
  geom_bar(stat = "identity", fill = "red", width = 0.75) +
  coord_flip() +
  scale_y_continuous(labels = percent_format(accuracy = 1)) +
  scale_fill_brewer(palette = "Set2") +
  labs(
    title = "2023–24 EPL Open-Play Shot Creation by Build-Up Action",
    subtitle = "Combined share of open-play shots from crosses, through balls, high turnovers, and cutbacks",
    x = NULL,
    y = "Share of Open-Play Shots",
    fill = "Build-Up Action"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "top",
    panel.grid.major.y = element_blank()
  )