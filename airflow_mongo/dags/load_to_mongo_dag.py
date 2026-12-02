from datetime import datetime, timedelta
from pathlib import Path
import pandas as pd
from pymongo import MongoClient
from airflow.hooks.base import BaseHook
from airflow.sdk import Asset, dag, task

FINAL_FILE = Path("/opt/airflow/data/processed/final_data.csv")
processed_data_asset = Asset(f"file://{FINAL_FILE}")


@dag(
    dag_id="load_to_mongo_dag",
    start_date=datetime(2026, 1, 1),
    schedule=[processed_data_asset],
    catchup=False,
    max_active_runs=1,
    default_args={"retries": 2, "retry_delay": timedelta(minutes=1)},
)
def load_to_mongo_dag():

    @task
    def load_csv_to_mongo():
        df = pd.read_csv(FINAL_FILE)
        if df.empty:
            return

        # Catch any strings like "NA" that pandas automatically parses as NaN when reading CSV
        df = df.fillna("-")

        if "reviewId" in df.columns:
            df = df.drop_duplicates(subset=["reviewId"], keep="last")

        records = df.to_dict(orient="records")

        conn = BaseHook.get_connection("mongo_db")
        with MongoClient(
            host=conn.host or "mongodb",
            port=conn.port or 27017,
            username=conn.login,
            password=conn.password,
            authSource="admin",
        ) as client:
            db = client["airflow_db"]
            collection = db["cleaned_reviews"]
            collection.delete_many({})
            collection.insert_many(records)

    load_csv_to_mongo()


load_to_mongo_dag()