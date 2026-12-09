library(tidyverse)

theme_set(theme_minimal(base_size = 12))
rot_x <- theme(
  axis.text.x = element_text(angle = 90, hjust = 1, vjust = 0.5)
)
no_legend <- theme(legend.position = "none")

dir.create("outputs", showWarnings = FALSE)

# Show the plot and save it
show_plot <- function(p, name, w = 12, h = 7) {
  path <- file.path("outputs", paste0(name, ".png"))
  ggplot2::ggsave(path, p, width = w, height = h, dpi = 150)
  print(p)
}

# Load data
data_path <- file.path(
  "C:/Users/mohit/Projects/US EV/US EV market.csv"
)
stopifnot(file.exists(data_path))
ev_data <- read_csv(data_path, show_col_types = FALSE)

# Rename columns
rename_col <- function(df, new, pattern) {
  if (new %in% names(df)) {
    return(df)
  }
  clean <- tolower(gsub("\\s+", " ", trimws(names(df))))
  hit <- grepl(pattern, clean)
  if (sum(hit) != 1) {
    stop(sprintf(
      "'%s': expected 1 match for /%s/, got %d. Columns: %s",
      new, pattern, sum(hit), paste(names(df), collapse = " | ")
    ))
  }
  names(df)[hit] <- new
  df
}

ev_data <- ev_data |>
  rename_col("OEM", "^(manufacturer|oem)$") |>
  rename_col("ev_year", "^ev year$") |>
  rename_col("years", "warranty.*(length|years)") |>
  rename_col("battery_retention", "retention") |>
  rename_col("miles", "mileage") |>
  rename_col("battery_chemistry", "^battery chemistry$") |>
  rename_col("total_capacity", "^battery capacity") |>
  rename_col("usable_capacity", "^(useable|usable) capacity")

# Clean mileage data
ev_data$miles <- suppressWarnings(as.numeric(gsub(",", "", ev_data$miles)))

# Convert percent (70%) to a ratio (0.70)
ret <- suppressWarnings(as.numeric(gsub("%", "", ev_data$battery_retention)))
ev_data$battery_retention <- ifelse(ret > 1, ret / 100, ret)

# Drop rows where the key value is missing
ev_data_m <- ev_data |> filter(!is.na(miles))
ev_data_br <- ev_data |> filter(!is.na(battery_retention))

# Fail loudly if the cleaning step went wrong
stopifnot(
  nrow(ev_data) > 0,
  all(c("OEM", "ev_year", "miles", "battery_retention") %in% names(ev_data)),
  is.numeric(ev_data$miles),
  is.numeric(ev_data$battery_retention)
)

# Visualizations

# 1. Warranty mileage over Time, by Manufacturer
p1 <- ggplot(ev_data_m, aes(ev_year, miles, color = OEM)) +
  geom_point(size = 2, alpha = 0.5) +
  facet_wrap(~OEM) +
  labs(
    title = "Battery Warranty Mileage Over Time",
    x = "Year", y = "Warranty Mileage"
  ) +
  rot_x +
  no_legend
show_plot(p1, "01_Mileage_vs_Time", 20, 14)

# 2. Tesla: does Battery Chemistry affect Warranty Mileage?
tesla_data <- filter(ev_data_m, OEM == "Tesla")
p2 <- ggplot(tesla_data, aes(ev_year, miles, color = battery_chemistry)) +
  geom_jitter(height = 0, width = 0.3, size = 3, alpha = 0.5) +
  scale_x_continuous(breaks = seq(2012, 2025, by = 1)) +
  labs(
    title = "Tesla Battery Warranty Mileage",
    x = "Year", y = "Warranty Mileage", color = "Chemistry"
  )
show_plot(p2, "02_Tesla_Mileage", 16, 8)

# 3. Rivian: same view, narrower range of years
rivian_data <- filter(ev_data_m, OEM == "Rivian")
p3 <- ggplot(rivian_data, aes(ev_year, miles, color = battery_chemistry)) +
  geom_jitter(height = 0, width = 0.05, size = 3, alpha = 0.5) +
  scale_x_continuous(breaks = seq(2021, 2025, by = 1)) +
  scale_y_continuous(breaks = seq(120000, 180000, by = 10000)) +
  labs(
    title = "Rivian Battery Warranty Mileage",
    x = "Year", y = "Warranty Mileage", color = "Chemistry"
  )
show_plot(p3, "03_Rivian_Mileage", 16, 8)

# 4. Which Battery Chemistry each Manufacturer uses
p4 <- ev_data |>
  drop_na(battery_chemistry) |>
  distinct(OEM, battery_chemistry) |>
  ggplot(aes(battery_chemistry, OEM, color = battery_chemistry)) +
  geom_point(size = 4) +
  labs(
    title = "Battery Chemistry by Manufacturer",
    x = "Battery Chemistry", y = "Manufacturer"
  ) +
  no_legend
show_plot(p4, "04_Chemistry_vs_Manufacturer", 10, 14)

# 5. Guaranteed Battery Capacity Retention by Manufacturer
p5 <- ggplot(
  ev_data_br,
  aes(OEM, battery_retention, color = battery_chemistry)
) +
  geom_jitter(height = 0, width = 0.25, size = 3, alpha = 0.5) +
  scale_y_continuous(labels = scales::percent) +
  labs(
    title = "Battery Retention by Manufacturer",
    x = "Manufacturer", y = "Battery Retention", color = "Chemistry"
  ) +
  rot_x
show_plot(p5, "05_Retention_vs_Manufacturer", 20, 8)

# 6. Warranty Years by Manufacturer
p6 <- ggplot(ev_data_m, aes(OEM, years, color = years)) +
  geom_jitter(height = 0, width = 0.2, size = 3, alpha = 0.7) +
  labs(
    title = "Battery Warranty Years by Manufacturer",
    x = "Manufacturer", y = "Warranty Years", color = "Years"
  ) +
  rot_x
show_plot(p6, "06_Warranty_Years_vs_Manufacturer", 20, 8)

# 7. Warranty Mileage spread
p7 <- ggplot(ev_data_m, aes(OEM, miles, color = OEM, fill = OEM)) +
  geom_boxplot(alpha = 0.4) +
  scale_y_continuous(breaks = seq(60000, 180000, by = 10000)) +
  labs(
    title = "Battery Warranty Mileage Distribution",
    x = "Manufacturer", y = "Warranty Mileage"
  ) +
  rot_x +
  no_legend
show_plot(p7, "07_Mileage_Boxplot", 20, 12)

# 8. How long each brand has been in the US EV market
p8 <- ggplot(ev_data, aes(OEM, ev_year, fill = OEM)) +
  geom_boxplot(outlier.shape = NA) +
  scale_y_continuous(breaks = seq(2010, 2025, by = 1)) +
  labs(
    title = "Model Year Range by Manufacturer",
    x = "Manufacturer", y = "Year"
  ) +
  rot_x +
  no_legend
show_plot(p8, "08_Model_Year_Range", 20, 14)

# 9. Does Battery Chemistry affect guaranteed Battery Retention?
p9 <- ggplot(
  ev_data_br,
  aes(battery_chemistry, battery_retention, color = battery_chemistry)
) +
  geom_jitter(height = 0, width = 0.1, size = 3, alpha = 0.5) +
  scale_y_continuous(labels = scales::percent) +
  labs(
    title = "Battery Chemistry vs. Battery Retention",
    x = "Battery Chemistry", y = "Battery Retention"
  ) +
  no_legend
show_plot(p9, "09_Chemistry_vs_Retention", 12, 8)

# 10. EV variants per Chemistry, per Manufacturer
p10 <- ggplot(ev_data_br, aes(battery_chemistry, fill = battery_chemistry)) +
  geom_bar() +
  facet_wrap(~OEM, scales = "free_y") +
  labs(
    title = "EV Count by Battery Chemistry",
    x = "Battery Chemistry", y = NULL, fill = "Chemistry"
  ) +
  rot_x
show_plot(p10, "10_EV_Count_vs_Chemistry", 20, 14)

# 11. Total vs Usable Capacity by Year
cap_long <- ev_data_m |>
  pivot_longer(
    c(total_capacity, usable_capacity),
    names_to = "type", values_to = "kwh"
  ) |>
  mutate(
    type = recode(
      type,
      total_capacity = "Total Capacity",
      usable_capacity = "Usable Capacity"
    )
  ) |>
  group_by(OEM, ev_year, type) |>
  summarise(kwh = mean(kwh, na.rm = TRUE), .groups = "drop") |>
  drop_na(kwh)

p11 <- ggplot(cap_long, aes(ev_year, kwh, color = type)) +
  geom_line(linewidth = 0.8) +
  geom_point(size = 1.5) +
  facet_wrap(~OEM) +
  labs(
    title = "Total vs. Usable Battery Capacity by Manufacturer",
    x = "Year", y = "Battery Capacity (kWh)", color = "Capacity Type"
  ) +
  rot_x
show_plot(p11, "11_Total_vs_Usable", 20, 16)