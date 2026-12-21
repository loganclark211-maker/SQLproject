# Ecommerce Project

SQL analysis of the [Olist Brazilian E-Commerce dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) — about 100k orders from 2016–2018. Raw CSVs get loaded into a SQLite database, shaped with SQL, exported to CSV, and visualized in Tableau.

## How it flows

1. `import_data.py` loads each CSV in `data/` into `ecommerce.db` as its own table.
2. `sql/02_dashboard.sql` defines a `dashboard_orders` view: one row per delivered order, with item count, sales, freight, delivery time, and a late-delivery flag.
3. `export_dashboard.py` runs `sql/02_dashboard.sql` to (re)create that view, then exports it to `outputs/dashboard_orders.csv`.
4. `tableau/proj1.twb` reads that CSV and visualizes it.

## What's in each folder

- **`data/`** — the raw Olist CSVs: orders, order items, payments, reviews, customers, sellers, products, geolocation, and a category name translation table. Untouched input data.
- **`sql/`** — the SQL scripts, in order:
  - `00_session_scratch.sql` — leftover scratch queries from the SQL editor (same as `01_explore.sql`)
  - `01_explore.sql` — first look at the data: sample rows, order counts by status, date range
  - `02_dashboard.sql` — creates the `dashboard_orders` view used for the dashboard
  - `03_analysis.sql` — empty, reserved for further analysis
- **`outputs/`** — `dashboard_orders.csv`, the exported view that Tableau reads.
- **`tableau/`** — `proj1.twb`, the Tableau workbook built on that export. It has three sheets: *Monthly Sales*, *Delivery Time by State*, and *Freight Cost vs Delivery Time*. The workbook also adds one calculated field, `Freight Share of Sales = SUM([Freight Total]) / SUM([Product Sales])`.
- **`import_data.py`, `export_dashboard.py`** — the two Python scripts that run the pipeline. `requirements.txt` lists the one package they need (pandas).
- **`.vscode/settings.json`** — a SQLTools connection to `ecommerce.db`, for running the SQL files inside VS Code.
- **`ecommerce.db`** — the SQLite database, rebuilt from `data/` by `import_data.py`.

## Getting the data

The raw data and the SQLite database aren't in this repository: the CSVs total about 120 MB, and `ecommerce.db` is over GitHub's 100 MB file limit. To rebuild them, download the [Olist dataset from Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), put its nine CSVs in `data/`, and run the steps below. The exported `outputs/dashboard_orders.csv` *is* included, so the Tableau workbook opens without rebuilding anything.

## Running it

From the project folder:

```bash
pip install -r requirements.txt
python import_data.py       # build ecommerce.db from data/*.csv
python export_dashboard.py  # create the dashboard_orders view and export it to outputs/dashboard_orders.csv
```

Then open `tableau/proj1.twb` in Tableau.

**Note:** all paths are relative to the project folder, so the project runs wherever you clone it. Keep the folder layout as it is: the scripts look for `data/`, `sql/`, `ecommerce.db` and `outputs/` next to themselves, and the workbook looks for `../outputs/dashboard_orders.csv` relative to `tableau/`. Tableau may write absolute paths back into a `.twb` when it saves, so after editing the workbook, check the `<connection class='textscan' …>` line before committing.

## Results and commentary

The analysis covers 96,478 delivered orders placed between September 2016 and August 2018, with R$13.2M in product sales and R$2.2M in freight. All figures are nominal Brazilian reais. The numbers below come from the three Tableau sheets, which read `outputs/dashboard_orders.csv`.

### 1. Monthly Sales: growth came from more orders, not bigger ones

Monthly sales rose from about R$110K in January 2017 to roughly R$950K a month by spring 2018. The average order value stayed between about R$125 and R$150 for the whole period. So the growth was almost entirely on the *extensive margin*: more customers placing orders. Customers did not spend more per order. Only about 3% of customers ordered more than once, which points the same way: the marketplace grew by reaching new buyers.

The tallest bar is November 2017 (R$988K, 7,289 orders), the Black Friday month. Delivery performance worsened right after it. The late-delivery rate went from about 4% in October to 12% in November, and peaked at 14–19% in February and March 2018. Average delivery time rose from about 12 to 16–17 days. This looks like a demand surge running into fixed short-run logistics capacity. By mid-2018 the system had caught up: average delivery time fell to under 8 days in August 2018, while volume stayed high.

### 2. Delivery Time by State: service depends on distance from São Paulo

Demand is highly concentrated. São Paulo (SP) accounts for 42% of orders, and SP, Rio de Janeiro (RJ) and Minas Gerais (MG) together account for 67%. SP customers waited 8.8 days on average. Customers in the North and Northeast waited 20–29 days: Roraima (RR) 29.4, Amapá (AP) 27.2, Amazonas (AM) 26.4, Alagoas (AL) 24.5. Late rates follow a similar but noisier pattern. Alagoas (21%), Maranhão (17%) and Sergipe (15%) are well above the national 6.8%. Some remote states with long *expected* delivery times, such as Amazonas and Amapá, are rarely late (about 3%). That suggests the estimated delivery dates already build in the distance.

### 3. Freight Cost vs Delivery Time: remote buyers pay more for slower service

Freight equals 16.6% of product value nationally. It ranges from 13.9% in SP to 26–28% in Maranhão and Roraima. Across the 27 states, freight share rises with average delivery time. The fitted line has a slope of about 0.55 percentage points per extra day (R² ≈ 0.58), with delivery time standing in for distance from the seller base in the Southeast. So buyers in peripheral regions face a double penalty: a higher effective price (product plus shipping) and slower, less reliable delivery. In economic terms, transport costs act like a regressive regional tax on e-commerce. They likely hold down demand in poorer northern states and reinforce the market's concentration in the Southeast.

### Caveats

- These are descriptive correlations, not causal estimates. Delivery time stands in for distance, and the state-level regression has only 27 points, unweighted.
- Freight share also depends on product mix. Regions that buy cheaper or bulkier goods will show a higher share for reasons unrelated to distance.
- Only delivered orders are included. Canceled or undelivered orders, which may be concentrated in hard-to-reach states, are excluded, so remote-state performance may look better than it is.
- September–December 2016 and August 2018 are partial or thin months. Figures are not adjusted for inflation.
