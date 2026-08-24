# Chicago Population Health & Social Needs Analysis

## Overview

This project examines population health and health-related social needs across Chicago using Census tract-level estimates from the **CDC PLACES: Local Data for Better Health** program.

The analysis identifies geographic concentrations of overlapping health and social needs and demonstrates how public health data can support community needs assessment, performance measurement, service planning, health-equity initiatives, and continuous improvement.

The project combines data extraction, cleaning, QA/QC, indicator construction, geospatial analysis, visualization, and interpretation in R.

---

## Research Questions

This analysis examines:

- Which Chicago communities experience the highest levels of overlapping health and social need?
- Where are multiple health and social risks geographically concentrated?
- Which individual indicators drive high levels of need within different communities?
- How can population-health data help organizations prioritize service coordination and community interventions?
- Which measures could complement operational performance measures within a continuous-improvement framework?

---

## Data Source

### CDC PLACES: Local Data for Better Health

CDC PLACES provides model-based population health estimates for small geographic areas, including Census tracts.

This project uses Census tract-level estimates for Cook County, Illinois, and focuses the final geographic analysis on Chicago.

**Source:** CDC PLACES 2025 Census Tract Data

---

## Key Measures

Six indicators were selected to represent overlapping population-health and social needs:

1. **Housing insecurity**
2. **Food insecurity**
3. **Lack of reliable transportation**
4. **Current lack of health insurance among adults ages 18–64**
5. **Frequent mental distress**
6. **Fair or poor self-rated health**

These measures capture a combination of health status, healthcare access, behavioral health, and health-related social needs.

---

## Methods

### Data Preparation

CDC PLACES data were retrieved through the public API and processed in R.

The workflow included:

- API data extraction
- Data cleaning and standardization
- Missing-data review
- Variable selection
- QA/QC
- Reshaping data from long to wide format
- Integration with Census tract geography
- Spatial assignment of Census tracts to Chicago community areas

### Community Health & Social Needs Index

Each of the six selected indicators was standardized using a **z-score**.

The standardized values were then averaged to create a composite:

**Community Health & Social Needs Index**

Higher index values represent Census tracts experiencing greater levels of overlapping health and social need relative to other tracts in the analysis.

The index is intended as a **community needs assessment and benchmarking tool**, not as a causal measure of program effectiveness.

---

## Key Findings

### 1. Overlapping health and social needs are geographically concentrated

The highest-ranked Census tracts were concentrated in communities including:

- West Englewood
- Fuller Park
- New City
- Washington Park
- Riverdale
- North Lawndale
- West Garfield Park
- East Garfield Park
- South Chicago
- Englewood

Several communities contained multiple Census tracts among the highest-need areas, indicating that overlapping health and social challenges are geographically concentrated rather than isolated.

### 2. West Englewood contained the highest-ranked Census tract

Census tract **17031670700** in West Englewood had the highest composite needs index.

Estimated prevalence included:

- **67.1%** food insecurity
- **49.4%** housing insecurity
- **35.9%** lack of reliable transportation
- **26.1%** uninsured among adults ages 18–64
- **24.1%** frequent mental distress
- **50.1%** fair or poor self-rated health

The tract illustrates how multiple social and health needs can overlap within the same geographic area.

### 3. Different communities show different patterns of need

Composite rankings alone do not capture every important difference between communities.

For example, a South Lawndale Census tract ranked **15th overall** among the highest-need Chicago tracts but had an estimated **40.5% uninsured rate**, one of the highest rates among the top-ranked tracts.

This suggests that communities with similar overall levels of need may require different service strategies depending on which indicators are driving the pattern.

### 4. Community-area averages identify broader geographic patterns

At the community-area level, the highest average composite index scores were observed in:

1. Riverdale
2. Fuller Park
3. West Garfield Park
4. West Englewood
5. Englewood
6. Washington Park
7. North Lawndale
8. South Lawndale
9. East Garfield Park
10. New City

Community-area averages should be interpreted alongside the number of Census tracts represented, since smaller community areas may contain relatively few tracts.

---

## Implications for Population Health Practice

The analysis highlights several potential applications for health systems, government agencies, nonprofit organizations, and Community Information Exchange initiatives.

### Geographic Prioritization

Population-health data can help identify geographic clusters where multiple health and social needs overlap and where coordinated service delivery may have the greatest relevance.

### Community-Specific Strategies

High-need communities should not necessarily receive identical interventions.

For example:

- Areas with elevated uninsured rates may benefit from healthcare coverage and navigation support.
- Areas with high food and housing insecurity may require stronger connections to social-service providers.
- Transportation barriers may indicate a need for service-access or mobility interventions.
- Elevated mental distress may indicate greater behavioral-health support needs.

### Performance Measurement

Population-level indicators can establish community context and baseline need.

Operational program performance should be evaluated separately using measures such as:

- Referrals initiated
- Referrals completed
- Closed-loop referral rate
- Time from referral to service
- Repeat service needs
- Service utilization
- Outcomes by geography or population group

This distinction separates **community needs assessment** from **program evaluation**.

---

## Interactive Visualizations

### Chicago Health & Social Needs Map

Interactive Census tract-level map displaying the composite index and individual health and social-needs measures.

[View Interactive Map](https://dasegovi19.github.io/chicago-population-health-analysis/cie_needs_map.html)

### Highest-Need Chicago Community Areas

Interactive ranking of the 15 Chicago community areas with the highest average composite needs index.

[View Interactive Bar Chart](https://dasegovi19.github.io/chicago-population-health-analysis/cie_top15_bar_chart.html)

> If GitHub Pages uses a different published URL, update the two links above.

---

## Tools

### Programming & Data Analysis

- R
- tidyverse
- dplyr
- tidyr
- janitor

### Geospatial Analysis

- sf
- tidycensus
- Census tract geography
- Chicago Community Area boundaries

### Visualization

- Leaflet
- Plotly
- htmlwidgets

### Data Access & Reproducibility

- CDC PLACES API
- Git
- GitHub
- GitHub Pages

---

## Analytical Workflow

1. Retrieve CDC PLACES Census tract data through the public API.
2. Filter Cook County observations.
3. Review variables and data completeness.
4. Select six population-health and social-needs indicators.
5. Clean and reshape the analytical dataset.
6. Standardize indicators using z-scores.
7. Construct the Community Health & Social Needs Index.
8. Rank Census tracts by composite need.
9. Integrate Census tract geometry.
10. Assign Chicago community-area geography.
11. Calculate community-area summaries.
12. Develop interactive maps and visualizations.
13. Translate findings into population-health and performance-measurement implications.

---

## Limitations

CDC PLACES estimates are model-based population estimates and should be interpreted as measures of community conditions rather than direct observations of individual residents.

The composite index provides a relative measure of overlapping need and does not establish causal relationships between social conditions and health outcomes.

Community-area averages may also be influenced by the number and distribution of Census tracts within each community.

This analysis is therefore best used for:

- Community needs assessment
- Geographic benchmarking
- Identifying areas for further investigation
- Supporting service-planning discussions

It should not be used by itself to determine whether a specific program or intervention caused changes in health outcomes.

---

## Repository Structure

```text
chicago-population-health-analysis/
├── README.md
├── analysis.R
├── docs/
│   ├── cie_needs_map.html
│   └── cie_top15_bar_chart.html
├── outputs/
│   └── tables/
│       └── community_needs_summary.csv
└── chicago-population-health-analysis.Rproj