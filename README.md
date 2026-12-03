# 🌍 Global Energy Shock 2026
## Oil, Trade & Economic Exposure Analysis

**An End-to-End Data Analytics & Business Intelligence Project**

A data-driven decision-support platform that explores how global crude oil price shocks affect countries' economies, international oil trade, and financial exposure.

Developed as a graduation project under the **Digital Egypt Pioneers Initiative (DEPI) – Data Analytics Track**.

---

## 📌 1. Project Overview

Global oil price fluctuations can have significantly different economic consequences across countries. While oil-importing countries may face rising import costs and increased financial pressure, oil-exporting countries may benefit from higher export revenues.

However, understanding these impacts requires combining information from multiple sources, including oil prices, crude oil production, international trade, GDP, oil consumption, and exchange rates.

**Global Energy Shock 2026** addresses this challenge by integrating multiple datasets into a centralized analytical environment and transforming them into meaningful economic indicators through SQL, Python, Excel, and Power BI.

The project covers **150 countries** and provides an interactive analytical platform that helps users explore:

- Which countries are most exposed to rising crude oil prices?
- Which economies are more dependent on crude oil imports?
- Which countries benefit from higher oil export revenues?
- How significant is oil trade compared with national GDP?
- How do exchange rates influence countries' local-currency import bills?
- How would different oil price shock scenarios affect countries financially?

**The ultimate goal is to turn fragmented energy and economic data into actionable insights that support better decision-making.**

---

## 🎯 2. Project Objectives

The project focuses on six main objectives:

1. **Data Integration:** Combine eight datasets containing approximately 38,922 records into a structured analytical database.
2. **Economic Classification:** Classify countries as Net Importers or Net Exporters based on their crude oil trade balance.
3. **Economic Exposure Analysis:** Calculate crude oil import burden, export dependence, and oil intensity.
4. **Currency Impact Assessment:** Estimate crude oil import bills in local currencies using official exchange rates.
5. **Scenario Simulation:** Evaluate the financial implications of hypothetical oil price increases of 10%, 25%, and 50%.
6. **Interactive Visualization:** Develop a comprehensive Power BI dashboard to explore global energy exposure and compare countries, regions, and economic groups.

---

## 🗂️ 3. Dataset Overview

The project integrates eight CSV datasets from the Kaggle dataset:

**Global Energy Shock 2026: Oil, Trade & Economic Exposure**

The datasets combine information from several internationally recognized data providers.

| Dataset | Description |
|---|---|
| Countries | Country identifiers, ISO3 codes, regions, and income groups |
| Monthly Oil Production | Monthly crude oil and total liquids production |
| Monthly Oil Prices | Historical Brent and WTI crude oil prices |
| Annual Macro Indicators | GDP, GDP per capita, inflation, and economic indicators |
| Annual Oil Trade | Annual crude oil imports and exports |
| Annual Oil Consumption | Country-level oil consumption measured in TWh |
| Annual Exchange Rates | Official exchange rates against the USD |
| Country Exposure Scores | Country-level oil exposure and trade indicators |

### Data Coverage

- **Countries:** 150
- **Monthly Data:** January 2010 – May 2026
- **Annual Data:** 2010 – 2025
- **Source Files:** 8 CSV datasets
- **Integrated Records:** Approximately 38,922

### Data Sources

The underlying data originates from publicly available information provided by:

- **U.S. Energy Information Administration (EIA):** Oil production and crude oil prices.
- **World Bank:** GDP and macroeconomic indicators.
- **UN Comtrade:** International crude oil trade.
- **Our World in Data / Energy Institute:** Oil consumption and energy statistics.

---

## ⚙️ 4. Project Workflow

The project follows an end-to-end data analytics workflow, starting with raw data inspection and ending with interactive business intelligence reporting.

### Step 1 – Data Profiling & Cleaning | Excel

- Inspecting all eight source datasets.
- Identifying missing values and duplicate records.
- Reviewing data types and inconsistencies.
- Checking country identifiers and ISO3 codes.
- Documenting data quality issues and cleaning decisions.

### Step 2 – Database Development & Analysis | SQL

- Designing a structured relational database.
- Implementing a Star Schema data model.
- Creating primary and foreign key relationships.
- Integrating datasets using ISO3 country codes and time dimensions.
- Building analytical views for country-level economic exposure.
- Calculating financial and economic KPIs.
- Applying aggregations, joins, CTEs, and window functions.

### Step 3 – Data Validation & Statistical Analysis | Python

- Performing additional data quality checks.
- Validating calculations and analytical outputs.
- Conducting exploratory data analysis.
- Examining historical oil and economic trends.
- Supporting analytical findings with statistical analysis and visualizations.

### Step 4 – Dashboard Development | Power BI

- Building an analytical data model.
- Developing DAX measures and calculated indicators.
- Designing interactive dashboard pages.
- Implementing filters, slicers, and drill-through functionality.
- Creating What-If parameters for oil price shock scenarios.
- Presenting country-level and regional economic exposure.

### Step 5 – Validation & Quality Assurance

- Comparing SQL and Python calculations with Power BI results.
- Testing scenario calculations.
- Reviewing missing-value handling.
- Checking KPI accuracy and dashboard interactions.
- Documenting assumptions and analytical limitations.

---

## 📊 5. Key Performance Indicators (KPIs)

The project uses six major KPIs to measure countries' exposure to oil price fluctuations.

| KPI | Formula | Business Meaning |
|---|---|---|
| Net Crude Trade | Imports − Exports | Identifies net oil importers and exporters |
| Crude Import Burden | (Imports / GDP) × 100 | Measures the economic weight of crude oil imports |
| Crude Export Dependence | (Exports / GDP) × 100 | Measures dependence on crude oil export revenues |
| Oil Intensity | Oil Consumption / GDP | Measures oil consumption relative to economic output |
| Local Currency Oil Import Bill | Imports × Exchange Rate | Estimates the import bill in local currency |
| Price Shock Exposure | Net Crude Trade × Shock % | Estimates the financial impact of hypothetical price increases |

### Country Classification

Countries are classified according to their net crude oil trade:

- **Net Importers:** Countries where crude oil imports exceed exports.
- **Net Exporters:** Countries where crude oil exports exceed imports.

This classification helps distinguish countries that may face additional import costs from those that may benefit from increased export revenues.

---

## 📈 6. Oil Price Shock Scenario Analysis

One of the project's main features is its interactive What-If scenario simulator.

The platform evaluates three hypothetical crude oil price increases:

| Scenario | Price Increase |
|---|---:|
| Scenario 1 | +10% |
| Scenario 2 | +25% |
| Scenario 3 | +50% |

The model estimates:

**Additional Import Cost**

Crude Oil Imports × Shock Percentage

**Additional Export Revenue**

Crude Oil Exports × Shock Percentage

**Net Financial Exposure**

Net Crude Trade × Shock Percentage

The results help users understand how different countries may be financially affected under different oil price scenarios.

The dashboard also supports examining the estimated impact in both USD and local currencies.

---

## 📊 7. Dashboard & Visualization

The Power BI dashboard transforms the analytical results into an interactive environment for exploring global economic exposure.

Key analytical areas include:

- Global crude oil trade and economic exposure.
- Net importer and exporter classification.
- Crude oil import burden and export dependence.
- Historical oil price trends.
- Country-level economic vulnerability.
- Regional and income-group comparisons.
- Local-currency import exposure.
- Hypothetical oil price shock scenarios.

Users can interact with the dashboard using filters, slicers, and scenario parameters to investigate specific countries and compare their economic exposure.

---

## 🛠️ 8. Technology Stack

| Technology | Purpose |
|---|---|
| Microsoft Excel | Data profiling, cleaning, PivotTables, and dashboard development |
| SQL Server | Database design, data integration, transformations, and KPI calculations |
| Python | Data validation, statistical analysis, and exploratory data analysis |
| Power BI | Data modeling, DAX, interactive dashboards, and scenario simulation |
| Git & GitHub | Version control, collaboration, and project documentation |

---

## 📁 9. Repository Structure

The repository is organized into dedicated folders for each stage of the project.

```text
Global-Energy-Shock-2026/
│
├── Excel Project Data Clean/
│   └── Excel cleaning and analysis files
│
├── Final Projects Documents/
│   └── Project planning and documentation
│
├── Power BI Dashboard/
│   └── Power BI reports and dashboard files
│
├── PowerPoint Presentation/
│   └── Final project presentation
│
├── Python/
│   └── Python scripts and analysis files
│
├── Raw Data/
│   └── Original source datasets
│
├── SQL/
│   └── Database scripts, queries, and analytical views
│
└── README.md
```

---

## 👥 10. Project Team & Responsibilities

This project was developed collaboratively by a six-member team.

| Team Member | Role & Responsibilities |
|---|---|
| **Kareem Hassan Ahmad** | Project Leader, Data Cleaning, and Excel PivotTables |
| **Mahmoud Essam Salah** | Python Analysis, SQL Development, and Data Modeling |
| **Shrouk Mesbah Elsayed Mahdy** | Power BI Development and Excel Dashboard Design |
| **Manar Farag Ahmad Allam** | Power BI Development and Excel Dashboard Design |
| **Abdelrahman Sherif Mohammad** | Historical & Economic Analysis, DAX and BI Development |
| **Ahmed Abdelrahman Mohammad** | Scenario Analysis and Quality Assurance (QA) |

All team members contributed to reviewing analytical results and preparing the final project deliverables.

---

## ⚠️ 11. Methodology & Limitations

To maintain analytical accuracy and transparency, the project follows several methodological rules:

**1. Missing Values Are Not Zero**

Missing source values are preserved. Missing trade values are not automatically treated as zero, and ratios are calculated only when the required inputs are available.

**2. Scenario Assumptions**

The oil price shock simulator assumes that traded quantities remain constant. It estimates financial exposure based on observed trade values rather than predicting actual future market behavior.

**3. Historical Analysis vs. Forecasting**

The project analyzes historical relationships and hypothetical financial scenarios. It does not forecast future oil prices or claim that a specific event directly caused an economic outcome.

**4. Exchange Rate Interpretation**

Local-currency import bills are estimates based on official annual exchange rates. They should not be interpreted as government expenditure or direct measurements of inflation.

**5. Import and Export Valuation**

Crude oil imports and exports may use different valuation bases (CIF and FOB), which should be considered when interpreting net trade balances.

---

## 🎓 12. Project Context

**Program:** Digital Egypt Pioneers Initiative (DEPI)

**Track:** Data Analytics

**Project Type:** Graduation / Capstone Project

**Project Title:** Global Energy Shock 2026: Oil, Trade & Economic Exposure Analysis

This project demonstrates the practical application of data analytics concepts, database management, statistical analysis, data visualization, and business intelligence to a real-world economic challenge.

---

## ⭐ 13. Final Outcome

The final deliverable is an integrated analytical solution that connects fragmented global energy and economic datasets, transforms them into meaningful indicators, and presents the results through an interactive Power BI dashboard.

By combining Excel, SQL, Python, and Power BI, the project demonstrates how data analytics can help explain complex economic relationships and support more informed decisions.

**From Raw Data to Economic Insights.**

---

*Developed as part of the Digital Egypt Pioneers Initiative (DEPI) – Data Analytics Track.*
