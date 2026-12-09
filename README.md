<div align="center">

# ⚡ US EV Market & Battery Warranty Analysis

### A reproducible exploratory analysis of how 34 automakers warrant their EV batteries - from chemistry adoption to capacity trends, 2010 to 2025

![Python](https://img.shields.io/badge/Python-3.13.3-3776AB?logo=python&logoColor=white)
![Pandas](https://img.shields.io/badge/Pandas-3.1.1-150458?logo=pandas&logoColor=white)
![NumPy](https://img.shields.io/badge/NumPy-2.5.4-013243?logo=numpy&logoColor=white)
![Seaborn](https://img.shields.io/badge/Seaborn-0.13.2-4C72B0)
![Matplotlib](https://img.shields.io/badge/Matplotlib-3.11.2-11557C)

*Built during a research internship at **[Carnegie Mellon University](https://epp.engineering.cmu.edu/)***

*Guided by **[Dr. Hannah Morin](https://www.linkedin.com/in/hhmorin)***

[Overview](#-project-overview) · [How It Works](#-data-pipeline--analysis-methodology) · [Insights](#-key-analytics--insights) · [Structure](#-project-structure) · [Use Cases](#-industry-use-cases--applications)

</div>

---

## 📖 Overview

EV battery warranty terms are scattered across owner manuals, press kits, and spec sheets, making side-by-side comparison nearly impossible. This project pulls those details into **one unified dataset** covering **1,117 model, trim, and year records (2010 to 2025) across 34 OEMs**, then runs a structured **Exploratory Data Analysis (EDA)** to benchmark warranty generosity, chemistry adoption patterns, and pack-capacity growth across the US market.

### Questions this analysis answers

| # | Question | Metric explored |
|---|----------|-----------------|
| 1 | How long has each OEM been selling EVs in the US? | Model year range per OEM |
| 2 | How has warranty mileage changed over time? | Warranty mileage by year, faceted by OEM |
| 3 | Does battery chemistry influence warranty terms? | Mileage and retention split by chemistry (Tesla and Rivian deep dives) |
| 4 | What capacity retention do OEMs guarantee? | Guaranteed retention by OEM and chemistry |
| 5 | How long do warranties last? | Warranty years by OEM |
| 6 | How are battery packs growing? | Total vs. usable capacity (kWh) over time |

> 💡 **Tip:** Each record is one model, trim, and year combination - not one vehicle. Large product lines such as Tesla and Nissan therefore carry more weight in counts than niche OEMs.

---

## 🧠 How It Works

### Step 1 · Data Loading & Statistical Profiling

- Loads `US EV market.csv` (1,117 rows, 19 columns) with **Pandas**.
- Runs `.shape`, `.info()`, and `.describe(include='all')` for initial **statistical profiling** and schema inspection before any transformation.

### Step 2 · Column Normalization

Raw headers contain stray whitespace, line breaks, and typos (for example `Feautures`, `Useable capacity\n(kWh)`). A `pick()` helper matches each column by keyword, ignoring case and whitespace, so the script is robust to header noise. If a column cannot be found, it fails loudly with a `KeyError` listing the available headers.

| Raw header (keyword match) | Normalized name |
|----------------------------|-----------------|
| Manufacturer | `OEM` |
| EV Year | `ev_year` |
| Warranty length in years | `years` |
| Warranty battery health / capacity retention | `battery_retention` |
| Warranty mileage | `miles` |
| Battery Chemistry | `battery_chemistry` |
| Battery capacity (kWh) | `total_capacity` |
| Useable capacity (kWh) | `usable_capacity` |

### Step 3 · Type Coercion & Data Cleaning

- **Mileage:** strips thousands-separator commas and coerces to numeric (`errors='coerce'`).
- **Retention:** strips `%` signs and converts whole percentages (`70`) to ratios (`0.70`), making mixed formats consistent across the dataset.
- Both steps are **idempotent** - safe to re-run in an interactive session without double-transforming values.

### Step 4 · Missing-Value Handling

Rather than dropping rows globally, the pipeline builds two targeted subsets during **data wrangling**:

- `ev_data_m` - rows with a valid warranty mileage value.
- `ev_data_br` - rows with a valid guaranteed retention value.

This preserves as much data as possible for each analytical question independently.

### Step 5 · Faceted Visualization & Comparative Benchmarking

**Seaborn** and **Matplotlib** produce 12 views across facet grids, jittered strip plots, box plots, count plots, and line plots. Capacity data is reshaped from wide to long with `.melt()` (**data aggregation**) so total and usable capacity can be overlaid on a shared axis per OEM.

---

## ⚡ Key Analytics & Insights

Findings below are descriptive observations from this dataset, not causal claims.

### 1 · Warranty mileage is mostly standardized - with notable exceptions

- The majority of OEMs cluster at **100,000 miles**, matching the common federal 8-year / 100,000-mile floor.
- **Tesla** (100,000 to 150,000) and **Rivian** (120,000 to 175,000) show the widest spread of any OEM.
- Other above-average offers: **Lexus** (150,000), **Mercedes-Benz** (155,000 on select EQS and EQE models), **VinFast** (125,000).
- The lowest ceiling in the dataset belongs to **smart** at 62,000 miles.

### 2 · Battery chemistry correlates with mileage tier

- **NMC** is the dominant chemistry across the dataset. **Tesla** is overwhelmingly **NCA** — the single largest chemistry block in the count chart - with a small number of NMC and LFP entries.
- **LFP** appears at Ford, Fisker, Lexus, Rivian, and Tesla. **LMO** appears at Nissan.
- In both the Tesla and Rivian deep-dive views, LFP entries consistently sit at the **lower end** of that OEM's mileage range (Rivian's 2025 LFP trims are at 120,000 miles vs. 150,000 to 175,000 for NMC).

### 3 · Guaranteed capacity retention is nearly uniform across chemistries

- Almost every record guarantees **70% retention**, regardless of chemistry type or OEM.
- **Fisker** is the visible outlier at **75%** - the only manufacturer in the dataset to exceed the 70% standard.

### 4 · Warranty length clusters at 8 or 10 years

- Most OEMs offer **8 years**. **Fisker, Genesis, Hyundai, KIA, Lexus**, and **VinFast** offer **10 years**. **Mercedes-Benz** mixes 8 (EQB) and 10 (EQS, EQE) depending on the model.

### 5 · Battery pack capacity has grown steadily over time

- OEMs with longer US market histories (Nissan, BMW, Ford, Hyundai, KIA, Volkswagen) show a clear upward kWh trend from the early 2010s to 2025.
- Usable capacity sits consistently below total capacity in the line plots. Some OEMs publish only one of the two figures, producing visible gaps.

> 💡 **Tip:** Because retention (70%) and warranty length (8–10 years) are nearly identical across OEMs, the real competitive differentiation lies in **mileage limits** and **battery chemistry** - not the headline warranty term.

### 📊 Chart Breakdown

| # | Chart title | Plot type | What it shows |
|---|-------------|-----------|---------------|
| 1 | Distribution of EV Models by Year | Histogram | Growth in model-trim-year entries over time |
| 2 | Battery Warranty Mileage Over Time | Faceted scatter | Mileage trajectory per OEM, year by year |
| 3 | Tesla Battery Warranty Mileage | Jittered strip plot | Tesla mileage by year, colored by chemistry |
| 4 | Rivian Battery Warranty Mileage | Jittered strip plot | Rivian mileage by year, colored by chemistry |
| 5 | Battery Chemistry by Manufacturer | Scatter | Chemistry types used by each OEM |
| 6 | Battery Retention by Manufacturer | Strip plot | Guaranteed retention % per OEM and chemistry |
| 7 | Battery Warranty Years by Manufacturer | Strip plot | 8-year vs. 10-year spread across OEMs |
| 8 | Battery Warranty Mileage Distribution | Box plot | Median, IQR, and outliers per OEM |
| 9 | Model Year Range by Manufacturer | Box plot | How long each OEM has been in the US EV market |
| 10 | Battery Chemistry vs. Battery Retention | Strip plot | Whether chemistry predicts retention guarantee |
| 11 | EV Count by Battery Chemistry | Faceted count plot | Record counts per chemistry, per OEM |
| 12 | Total vs. Usable Battery Capacity | Faceted line plot | Mean kWh per year, split by capacity type |

---

## 📁 Project Structure

```text
US EV Market & Battery Warranty Analysis/
├── US EV market.csv
├── app.py
├── app.r
└── requirements.txt
```

| File | Description |
|------|-------------|
| `US EV market.csv` | Source dataset - 1,117 rows, 19 columns covering OEM, EV model, version, drivetrain, warranty length / retention / mileage, battery chemistry, gross and usable capacity (kWh), max charge power (kW), and per-record source links |
| `app.py` | End-to-end data cleaning, preprocessing, and **exploratory data analysis** pipeline organized as `# %%` cells |
| `app.r` | End-to-end data cleaning, preprocessing, and **exploratory data analysis** pipeline organized in R Markdown file |
| `requirements.txt` | Pinned Python dependencies for a **reproducible** execution environment |

---

## 💡 Industry Use Cases & Applications

| Audience | How this analysis helps |
|----------|-------------------------|
| 🚗 **EV buyers** | Compare mileage limits, warranty length, and guaranteed retention across brands before purchase - especially where LFP vs. NMC chemistry shifts coverage terms |
| 🏭 **OEM competitive intelligence teams** | Benchmark your warranty package against 33 peers and identify where rivals offer materially longer mileage or higher retention guarantees |
| 📋 **Automotive warranty underwriters** | Use the spread in mileage, retention, and chemistry as a foundation for risk segmentation and extended-coverage pricing models |
| 🔬 **Academic and policy researchers** | Use the structured, source-linked dataset as a base for studying how warranty terms respond to battery technology evolution and regulatory change |

---

## 📜 License & Acknowledgements

This project is released under the **MIT License**. Add a `LICENSE` file to your repository for GitHub to enforce and display it.

### Data sources

Warranty and specification data were compiled from manufacturer websites and official warranty booklets, supplemented by public references including EV Database Europe, EVspecifications, Wikipedia, Car and Driver, and Green Car Reports. Each record in `US EV market.csv` includes a source link column for traceability.

### Acknowledgements

Built during a research internship at **Carnegie Mellon University**.

> ⚠️ **Note:** Warranty terms change frequently and vary by region, trim level, and model year. Always verify current terms directly with the manufacturer before making purchase or underwriting decisions.

Built with [Pandas](https://pandas.pydata.org/) · [NumPy](https://numpy.org/) · [Matplotlib](https://matplotlib.org/) · [Seaborn](https://seaborn.pydata.org/)