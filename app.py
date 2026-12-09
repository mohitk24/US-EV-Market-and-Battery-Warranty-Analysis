# %% Import libraries
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns

# %% Load dataset
ev_data = pd.read_csv(r"C:\Users\mohit\Projects\US EV\US EV market.csv")

# %% Check dataset shape
ev_data.shape

# %% Check dataset information
ev_data.info()

# %% Check dataset summary statistics
ev_data.describe(include = 'all')

# %% Normalise
norm = ev_data.columns.str.replace(r"\s+", " ", regex = True).str.strip().str.lower()

def pick(*keywords):
    for col in ev_data.columns:
        name = " ".join(str(col).split()).lower()
        if all(k in name for k in keywords):
            return col
    raise KeyError(f"No column matches {keywords}. Columns are: {list(ev_data.columns)}")

# %% Rename columns for cleaner access
ev_data = ev_data.rename(columns={
    pick('manufacturer'): 'OEM',
    pick('ev year'): 'ev_year',
    pick('warranty', 'years'): 'years',
    pick('warranty', 'retention'): 'battery_retention',
    pick('warranty', 'mileage'): 'miles',
    pick('battery chemistry'): 'battery_chemistry',
    pick('battery capacity'): 'total_capacity',
    pick('useable capacity'): 'usable_capacity',
})

# %% Convert miles + retention (safe to re-run)
ev_data['miles'] = pd.to_numeric(
    ev_data['miles'].astype(str).str.replace(',', '', regex=False), errors='coerce')

ret = pd.to_numeric(
    ev_data['battery_retention'].astype(str).str.replace('%', '', regex=False), errors='coerce')
ev_data['battery_retention'] = ret.where(ret <= 1, ret / 100.0)

# %% Create clean subsets dropping missing values for specific columns
ev_data_m = ev_data.dropna(subset = ['miles']).copy()
ev_data_br = ev_data.dropna(subset = ['battery_retention']).copy()

# %% Set plot style
sns.set_theme(style = "whitegrid")

plt.figure(figsize = (10, 6))
sns.histplot(ev_data['ev_year'], discrete = True, kde = False, color = 'steelblue')
plt.title("Distribution of EV Models by Year")
plt.xlabel("EV Year")
plt.ylabel("Count")
plt.tight_layout()
plt.show()

# %% Warranty mileage over time (faceted by OEM)
g = sns.relplot(
    data = ev_data_m, x = 'ev_year', y = 'miles', hue = 'OEM',
    col = 'OEM', col_wrap = 5, kind = 'scatter',
    s = 40, alpha = 0.5, height = 3, aspect = 1.2, legend = False
)
g.set_titles("{col_name}")
g.set_axis_labels("Year", "Warranty Mileage")
for ax in g.axes.flat:
    ax.tick_params(axis='x', rotation=90)
g.figure.suptitle("Battery Warranty Mileage Over Time", y=1.02)
plt.show()

# %% Tesla: does chemistry affect warranty mileage?
tesla_data = ev_data_m[ev_data_m['OEM'] == "Tesla"]

plt.figure(figsize=(16, 8))
ax = sns.stripplot(  # stripplot = jittered points
    data=tesla_data, x='ev_year', y='miles',
    hue='battery_chemistry', jitter=0.3, size=8, alpha=0.5
)
ax.set(title="Tesla Battery Warranty Mileage", xlabel="Year", ylabel="Warranty Mileage")
plt.tight_layout()
plt.show()

# %% Rivian: same view, narrower range
rivian_data = ev_data_m[ev_data_m['OEM'] == "Rivian"]

plt.figure(figsize=(16, 8))
ax = sns.stripplot(
    data=rivian_data, x='ev_year', y='miles',
    hue='battery_chemistry', jitter=0.05, size=6, alpha=0.5
)
ax.set_yticks(np.arange(120000, 180001, 10000))
ax.set(title="Rivian Battery Warranty Mileage", xlabel="Year", ylabel="Warranty Mileage")
plt.tight_layout()
plt.show()

# %% Which chemistry each manufacturer uses
plt.figure(figsize=(10, 14))
ax = sns.scatterplot(
    data=ev_data, x='battery_chemistry', y='OEM',
    hue='battery_chemistry', s=40, legend=False
)
ax.set(title="Battery Chemistry by Manufacturer", xlabel="Battery Chemistry", ylabel="Manufacturer")
plt.tight_layout()
plt.show()

# %% Guaranteed capacity retention by brand
plt.figure(figsize=(20, 8))
ax = sns.stripplot(
    data=ev_data_br, x='OEM', y='battery_retention',
    hue='battery_chemistry', jitter=0.25, size=6, alpha=0.5
)
ax.tick_params(axis='x', rotation=90)
ax.set(title="Battery Retention by Manufacturer", xlabel="Manufacturer", ylabel="Battery Retention")
plt.tight_layout()
plt.show()

# %% Warranty years offered by brand
plt.figure(figsize=(20, 8))
ax = sns.stripplot(
    data=ev_data_m, x='OEM', y='years', hue='years',
    palette='viridis', jitter=0.2, size=8, alpha=0.7, legend=False
)
ax.tick_params(axis='x', rotation=90)
ax.set(title="Battery Warranty Years by Manufacturer", xlabel="Manufacturer", ylabel="Warranty Years")
plt.tight_layout()
plt.show()

# %% Warranty mileage spread (median, range, outliers)
plt.figure(figsize=(20, 12))
ax = sns.boxplot(data=ev_data_m, x='OEM', y='miles', hue='OEM', legend=False)
ax.set_yticks(np.arange(60000, 180001, 10000))
ax.tick_params(axis='x', rotation=90)
ax.set(title="Battery Warranty Mileage Distribution", xlabel="Manufacturer", ylabel="Warranty Mileage")
plt.tight_layout()
plt.show()

# %% How long each brand has been in the US EV market
plt.figure(figsize=(20, 14))
ax = sns.boxplot(
    data=ev_data, x='OEM', y='ev_year', hue='OEM',
    showfliers=False, legend=False
)
ax.set_yticks(np.arange(2010, 2026, 1))
ax.tick_params(axis='x', rotation=90)
ax.set(title="Model Year Range by Manufacturer", xlabel="Manufacturer", ylabel="Year")
plt.tight_layout()
plt.show()

# %% Does chemistry affect guaranteed retention?
plt.figure(figsize=(12, 8))
ax = sns.stripplot(
    data=ev_data_br, x='battery_chemistry', y='battery_retention',
    hue='battery_chemistry', jitter=0.1, size=8, alpha=0.5, legend=False
)
ax.set(title="Battery Chemistry vs. Battery Retention", xlabel="Battery Chemistry", ylabel="Battery Retention")
plt.tight_layout()
plt.show()

# %% EV variants per chemistry, per manufacturer
g = sns.catplot(
    data=ev_data_br, x='battery_chemistry', col='OEM', col_wrap=5,
    kind='count', hue='battery_chemistry',
    sharey=False, height=3, aspect=1.2, legend=False  # sharey=False = R's scale="free_y"
)
g.set_titles("{col_name}")
g.set_axis_labels("Battery Chemistry", "")
g.figure.suptitle("EV Count by Battery Chemistry", y=1.02)
plt.show()

# %% Total vs. usable capacity by year
# Reshape wide -> long so seaborn can colour by capacity type
cap_long = ev_data_m.melt(
    id_vars=['OEM', 'ev_year'],
    value_vars=['total_capacity', 'usable_capacity'],
    var_name='Capacity Type', value_name='kwh'
)
cap_long['Capacity Type'] = cap_long['Capacity Type'].map(
    {'total_capacity': 'Total Capacity', 'usable_capacity': 'Usable Capacity'}
)

g = sns.relplot(
    data=cap_long, x='ev_year', y='kwh', hue='Capacity Type',
    col='OEM', col_wrap=5, kind='line',
    estimator='mean', errorbar=None,  # one clean line per year
    height=3, aspect=1.2
)
g.set_titles("{col_name}")
g.set_axis_labels("Year", "Battery Capacity (kWh)")
for ax in g.axes.flat:
    ax.tick_params(axis='x', rotation=90)
g.figure.suptitle("Total vs. Usable Battery Capacity by Manufacturer", y=1.02)
plt.show()