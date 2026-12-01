from datetime import datetime, timedelta
from pathlib import Path
import pandas as pd
from airflow.sdk import Asset, dag, task, task_group
from airflow.sensors.base import PokeReturnValue
from airflow.utils.edgemodifier import Label


DATA_DIR = Path("/opt/airflow/data")
FINAL_FILE = DATA_DIR / "processed" / "final_data.csv"
processed_data_asset = Asset(f"file://{FINAL_FILE}")


@dag(
    dag_id="process_csv_dag",
    start_date=datetime(2026, 1, 1),
    schedule=None,
    catchup=False,
    max_active_runs=1,
    default_args={"retries": 2, "retry_delay": timedelta(minutes=1)},
)
def process_csv_dag():

    @task.sensor(poke_interval=30, timeout=3600, mode="reschedule")
    def wait_for_csv_file() -> PokeReturnValue:
        csv_files = list(DATA_DIR.glob("*.csv"))
        if csv_files:
            return PokeReturnValue(is_done=True, xcom_value=str(csv_files[0]))
        return PokeReturnValue(is_done=False)

    @task.branch
    def check_if_file_empty(file_path: str) -> str:
        with Path(file_path).open(encoding="utf-8") as f:
            non_empty_lines = []
            for line in f:
                if line.strip():
                    non_empty_lines.append(line)
                    if len(non_empty_lines) > 1:
                        break
        return "log_empty_file" if len(non_empty_lines) <= 1 else "data_processing.replace_nulls"

    @task.bash
    def log_empty_file(file_path: str) -> str:
        return f'echo "File {file_path} is empty! Stopping pipeline."'

    @task_group(group_id="data_processing")
    def data_processing_group(raw_path: str):

        @task
        def replace_nulls(file_path: str):
            FINAL_FILE.parent.mkdir(parents=True, exist_ok=True)
            pd.read_csv(file_path, na_values=["null", "NULL"]).fillna("-").to_csv(FINAL_FILE, index=False)

        @task
        def sort_by_date():
            pd.read_csv(FINAL_FILE).sort_values(by="at").to_csv(FINAL_FILE, index=False)

        @task(outlets=[processed_data_asset])
        def clean_content():
            df = pd.read_csv(FINAL_FILE)
            df["content"] = (
                df["content"]
                .fillna("")
                .astype(str)
                .str.replace(r"[^\w\s.,!?:;'\"()\-]", "", regex=True)
                .str.strip()
                .replace("", "-")
            )
            df.to_csv(FINAL_FILE, index=False)

        replace_nulls(raw_path) >> sort_by_date() >> clean_content()

    file_path = wait_for_csv_file()
    branch = check_if_file_empty(file_path)

    branch >> Label("File is empty") >> log_empty_file(file_path)
    branch >> Label("Process data") >> data_processing_group(file_path)


process_csv_dag()