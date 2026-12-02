# Google Play Reviews ETL (Airflow + MongoDB)

A two-stage Apache Airflow ETL pipeline that ingests Google Play review CSV files, cleans and deduplicates records, loads them into MongoDB, and runs analytical queries.

## Architecture & Pipeline Flow

1. **Ingestion & Validation (`dags/process_csv_dag.py`):**
   * Waits for an incoming CSV file using a sensor configured with `default_args` (retries and retry delay).
   * Checks whether the file is empty and routes execution along labeled branches (`Label`) to either log the empty state or run the processing task group.
2. **Cleaning & Deduplication:**
   * Cleans review text fields while keeping URLs and non-target fields intact.
   * Normalizes empty strings and `NaN` values to preserve data integrity.
   * Deduplicates records by `reviewId` using `keep="last"` so the latest record wins.
3. **Loading & Analytics (`dags/load_to_mongo_dag.py`, `mongo_queries.js`):**
   * Connects to MongoDB via Airflow `BaseHook` instead of hardcoding credentials in DAG code.
   * Loads cleaned records into MongoDB and provides analytical queries in `mongo_queries.js`.

## Project Structure

```text
.
├── dags/
│   ├── process_csv_dag.py
│   └── load_to_mongo_dag.py
├── data/
│   └── .gitkeep
├── docker-compose.yaml
├── mongo_queries.js
├── README.md
└── .gitignore
```

## Configuration

Create a `.env` file in the project root (excluded from Git via `.gitignore`) before starting the stack and replace all placeholders with your own values:

```env
POSTGRES_USER=your_postgres_user
POSTGRES_PASSWORD=your_postgres_password
POSTGRES_DB=airflow

MONGO_INITDB_ROOT_USERNAME=your_mongo_user
MONGO_INITDB_ROOT_PASSWORD=your_mongo_password

AIRFLOW_JWT_SECRET=your_random_jwt_secret
AIRFLOW_ADMIN_USER=your_airflow_admin_user
AIRFLOW_ADMIN_PASSWORD=your_airflow_admin_password
```

In the Airflow UI (`http://localhost:8080`), configure the MongoDB connection referenced by `BaseHook` in `load_to_mongo_dag.py`.

## Quick Start

1. Create `.env` in the repository root.
2. Start PostgreSQL, MongoDB, `airflow-init`, and Airflow components:
   ```bash
   docker compose up -d
   ```
3. Wait until `airflow-init` finishes and healthchecks report healthy services.
4. Place a Google Play reviews CSV file in the data directory and run the DAGs from the Airflow UI.
5. Inspect the loaded collection in MongoDB and run the queries in `mongo_queries.js`.