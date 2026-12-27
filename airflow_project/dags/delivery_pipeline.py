from datetime import datetime, timedelta

from airflow import DAG
from airflow.providers.standard.operators.bash import BashOperator

BIN = "/home/airflow/job-venv/bin"

with DAG(
    dag_id="delivery_optimization_pipeline",
    schedule="0 1 * * *",
    start_date=datetime(2026, 1, 1),
    catchup=False,
    default_args={"retries": 1, "retry_delay": timedelta(minutes=1)},
    tags=["delivery", "ml", "pipeline"],
) as dag:
    dbt_build = BashOperator(
        task_id="dbt_build",
        bash_command=f"cd /opt/project/delivery_dbt && {BIN}/dbt build --profiles-dir .",
    )
    delay_model = BashOperator(
        task_id="train_delay_model",
        bash_command=f"cd /opt/project && {BIN}/python src/ml_model.py",
    )
    demand_model = BashOperator(
        task_id="train_demand_model",
        bash_command=f"cd /opt/project && {BIN}/python src/ml_demand.py",
    )

    dbt_build >> delay_model >> demand_model
