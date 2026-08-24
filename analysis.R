# ============================================================
# Chicago Population Health & Social Needs Analysis
# CDC PLACES 2025 Census Tract Data
# ============================================================

library(tidyverse)
library(jsonlite)
library(janitor)
library(sf)
library(tidycensus)

# ------------------------------------------------------------
# 1. Pull CDC PLACES data for Illinois
# ------------------------------------------------------------

# ============================================================
# Pull COMPLETE Cook County PLACES dataset
# ============================================================

url <- paste0(
  "https://data.cdc.gov/resource/cwsq-ngmh.json?",
  "$limit=60000",
  "&countyfips=17031"
)

places <- fromJSON(url) %>%
  as_tibble() %>%
  clean_names()

dim(places)

places <- fromJSON(url) %>%
  as_tibble() %>%
  clean_names()

# ------------------------------------------------------------
# 2. Inspect data
# ------------------------------------------------------------

dim(places)

names(places)

places %>%
  distinct(category, measure) %>%
  arrange(category, measure) %>%
  print(n = 200)

cie_measures <- c(
  "Housing insecurity in the past 12 months among adults",
  "Food insecurity in the past 12 months among adults",
  "Lack of reliable transportation in the past 12 months among adults",
  "Current lack of health insurance among adults aged 18-64 years",
  "Frequent mental distress among adults",
  "Fair or poor self-rated health status among adults"
)

cie_data <- places %>%
  filter(measure %in% cie_measures)

cie_data %>%
  count(measure)



# ------------------------------------------------------------
# Clean measure names + reshape
# One row = one Census tract
# ------------------------------------------------------------

cie_wide <- cie_data %>%
  select(
    geoid = locationname,
    measure,
    data_value
  ) %>%
  mutate(
    data_value = as.numeric(data_value),
    
    measure = case_when(
      str_detect(measure, "Housing insecurity") ~ "housing_insecurity",
      str_detect(measure, "Food insecurity") ~ "food_insecurity",
      str_detect(measure, "reliable transportation") ~ "transportation_barrier",
      str_detect(measure, "lack of health insurance") ~ "uninsured",
      str_detect(measure, "Frequent mental distress") ~ "mental_distress",
      str_detect(measure, "Fair or poor") ~ "poor_health"
    )
  ) %>%
  pivot_wider(
    names_from = measure,
    values_from = data_value
  )

dim(cie_wide)

head(cie_wide)





# ------------------------------------------------------------
# Standardize indicators
# Higher score = greater combined need
# ------------------------------------------------------------

cie_index <- cie_wide %>%
  mutate(
    z_housing = as.numeric(scale(housing_insecurity)),
    z_food = as.numeric(scale(food_insecurity)),
    z_transport = as.numeric(scale(transportation_barrier)),
    z_uninsured = as.numeric(scale(uninsured)),
    z_mental = as.numeric(scale(mental_distress)),
    z_health = as.numeric(scale(poor_health))
  ) %>%
  mutate(
    needs_index = rowMeans(
      across(starts_with("z_")),
      na.rm = TRUE
    )
  ) %>%
  arrange(desc(needs_index))

cie_index %>%
  select(
    geoid,
    needs_index,
    housing_insecurity,
    food_insecurity,
    transportation_barrier,
    uninsured,
    mental_distress,
    poor_health
  ) %>%
  slice_head(n = 20)

top_20 <- cie_index %>%
  select(
    geoid,
    needs_index,
    housing_insecurity,
    food_insecurity,
    transportation_barrier,
    uninsured,
    mental_distress,
    poor_health
  ) %>%
  slice_head(n = 20)

print(top_20, n = 20)

cie_index <- cie_index %>%
  mutate(
    needs_percentile = percent_rank(needs_index) * 100,
    
    need_group = case_when(
      needs_percentile >= 90 ~ "Highest Need",
      needs_percentile >= 75 ~ "High Need",
      needs_percentile >= 50 ~ "Moderate Need",
      TRUE ~ "Lower Need"
    )
  )




library(sf)
library(tigris)

# Census tract geometry
cook_tracts <- tracts(
  state = "IL",
  county = "Cook",
  year = 2024,
  cb = TRUE
) %>%
  st_transform(4326) %>%
  transmute(
    geoid = GEOID,
    geometry
  )

# Chicago community areas
community_areas <- st_read(
  "https://data.cityofchicago.org/resource/igwz-8jzy.geojson",
  quiet = TRUE
) %>%
  st_transform(4326)

# Join index to tract geography
cie_sf <- cook_tracts %>%
  left_join(cie_index, by = "geoid")

# Assign Chicago community area using tract representative point
cie_chicago <- cie_sf %>%
  st_point_on_surface() %>%
  st_join(
    community_areas %>%
      select(community),
    join = st_within
  ) %>%
  filter(!is.na(community))







cie_chicago %>%
  st_drop_geometry() %>%
  arrange(desc(needs_index)) %>%
  select(
    geoid,
    community,
    needs_index,
    housing_insecurity,
    food_insecurity,
    transportation_barrier,
    uninsured,
    mental_distress,
    poor_health
  ) %>%
  slice_head(n = 20)


community_needs <- cie_chicago %>%
  st_drop_geometry() %>%
  group_by(community) %>%
  summarise(
    avg_needs_index = mean(needs_index, na.rm = TRUE),
    tracts = n(),
    .groups = "drop"
  ) %>%
  arrange(desc(avg_needs_index))

community_needs %>%
  slice_head(n = 15)


# =========================
# INTERACTIVE OUTPUTS
# =========================
# ============================================================
# INTERACTIVE MAP
# Keep tract POLYGONS while attaching community area names
# ============================================================

library(leaflet)
library(htmlwidgets)

# ------------------------------------------------------------
# 1. Start with original Census tract POLYGONS
# ------------------------------------------------------------

cie_chicago_poly <- cie_sf %>%
  filter(!is.na(needs_index))

# ------------------------------------------------------------
# 2. Use tract points ONLY to determine community area
# ------------------------------------------------------------
# ============================================================
# Create Chicago POLYGON dataset for interactive map
# ============================================================

# Take community names from the POINT dataset
community_lookup <- cie_chicago %>%
  st_drop_geometry() %>%
  select(geoid, community) %>%
  distinct()

# Join them back to the original tract POLYGONS
cie_chicago_poly <- cie_sf %>%
  inner_join(
    community_lookup,
    by = "geoid"
  )

# Confirm
unique(st_geometry_type(cie_chicago_poly))



library(leaflet)

cie_chicago_poly <- cie_chicago_poly %>%
  mutate(
    popup_text = paste0(
      "<b>", community, "</b>",
      "<br>Census Tract: ", geoid,
      "<br><b>Needs Index: ", round(needs_index, 2), "</b>",
      "<br>Housing insecurity: ", housing_insecurity, "%",
      "<br>Food insecurity: ", food_insecurity, "%",
      "<br>Transportation barrier: ", transportation_barrier, "%",
      "<br>Uninsured: ", uninsured, "%",
      "<br>Mental distress: ", mental_distress, "%",
      "<br>Fair/Poor health: ", poor_health, "%"
    )
  )

pal <- colorNumeric(
  palette = "YlOrRd",
  domain = cie_chicago_poly$needs_index
)

needs_map <- leaflet(cie_chicago_poly) %>%
  addProviderTiles(providers$CartoDB.Positron) %>%
  addPolygons(
    fillColor = ~pal(needs_index),
    fillOpacity = 0.8,
    color = "white",
    weight = 0.7,
    popup = ~popup_text,
    label = ~paste0(
      community,
      " | Needs Index: ",
      round(needs_index, 2)
    ),
    highlightOptions = highlightOptions(
      weight = 2,
      color = "black",
      bringToFront = TRUE
    )
  ) %>%
  addLegend(
    position = "bottomright",
    pal = pal,
    values = ~needs_index,
    title = "Health & Social<br>Needs Index"
  )

needs_map


htmlwidgets::saveWidget(
  needs_map,
  "docs/cie_needs_map.html",
  selfcontained = TRUE
)

browseURL("docs/cie_needs_map.html")





dir.create("docs", showWarnings = FALSE)

htmlwidgets::saveWidget(
  needs_map,
  "docs/cie_needs_map.html",
  selfcontained = TRUE
)

browseURL("docs/cie_needs_map.html")





library(plotly)

community_needs_top15 <- community_needs %>%
  slice_head(n = 15) %>%
  arrange(avg_needs_index) %>%
  mutate(
    community = factor(
      community,
      levels = community
    )
  )

bar_plot <- plot_ly(
  data = community_needs_top15,
  x = ~avg_needs_index,
  y = ~community,
  type = "bar",
  orientation = "h",
  text = ~paste0(
    "<b>", community, "</b>",
    "<br>Average needs index: ",
    round(avg_needs_index, 2),
    "<br>Census tracts: ",
    tracts
  ),
  hoverinfo = "text"
) %>%
  layout(
    title = "Top 15 Chicago Community Areas by Health & Social Needs",
    xaxis = list(
      title = "Average Needs Index"
    ),
    yaxis = list(
      title = ""
    )
  )

htmlwidgets::saveWidget(
  bar_plot,
  "docs/cie_top15_bar_chart.html",
  selfcontained = TRUE
)

browseURL("docs/cie_top15_bar_chart.html")

