# Delivery Optimization Platform

An end-to-end data project for food delivery operations: data modelling with dbt, machine learning, orchestration with Airflow and a Streamlit dashboard.

> **Note:** all data in this project is **synthetic** (50,000 orders, 200 captains, 80 restaurants). Results describe the generated data, not a real business.

## What it does

| Feature | Description |
|---|---|
| Delay prediction | XGBoost model that predicts whether an order will be delayed |
| Demand forecasting | Model that forecasts order volume by district and hour |
| Zone analysis | dbt mart and district-level metrics |
| Captain analytics | Tracks captain performance |
| Automated pipeline | Airflow DAG scheduled daily at 01:00 UTC |

## Architecture

~~~mermaid
flowchart LR
    G[generator.py] --> D[(DuckDB)]
    D --> T[dbt: staging and marts]
    D --> M[ML models]
    D --> S[Streamlit dashboard]
    A[Airflow] -.runs.-> T
    A -.runs.-> M
~~~

## Pipeline

Airflow runs three tasks in order: `dbt_build` → `train_delay_model` → `train_demand_model`.

![Airflow pipeline](docs/airflow-pipeline.jpeg)


## Dashboard

![Dashboard](docs/dashboard.jpeg)

## Results

Delay prediction (XGBoost), on a test set of 10,000 orders:

| Accuracy | Precision | Recall | F1 |
|---|---|---|---|
| 72.9% | 76.3% | 72.8% | 74.5% |

## Tech stack

Python, DuckDB, dbt, XGBoost, scikit-learn, Apache Airflow, Docker, Streamlit, Plotly

## Getting started

~~~bash
git clone https://github.com/meshal-ahmad/delivery-optimization-platform.git
cd delivery-optimization-platform
pip install -r requirements.txt

# Check the database
python src/check_data.py

# Build and test the dbt models
(cd delivery_dbt && dbt build --profiles-dir .)

# Start the dashboard
streamlit run src/dashboard.py
~~~

### Airflow (requires Docker)

~~~bash
bash run_airflow.sh
~~~

Open port 8080 and sign in as `admin`. The script prints how to get the password.

To regenerate the synthetic data, run `python src/generator.py`. This may overwrite the existing data.

## Optional cloud integrations

- `src/upload_to_s3.py` uploads the raw CSV files to AWS S3 (credentials in `.env`).
- `src/dashboard_snowflake.py` is a Snowflake version of the dashboard. It also needs `snowflake-connector-python`.

## Author

Meshal Ahmad, Data Engineer. [GitHub](https://github.com/meshal-ahmad)
