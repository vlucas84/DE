# SQL Practice: Pagila on PostgreSQL 18

Analytical SQL practice on the **Pagila** sample database (PostgreSQL port of Sakila), covering multi-table `JOIN`s, aggregations, conditional aggregation, window functions (`RANK`, `DENSE_RANK`), and CTEs.

## Tech Stack & Environment

* **Database:** PostgreSQL 18 (`pgvector/pgvector:pg18`)
* **Containerization:** Docker Compose + `.env`
* **SQL Client:** DBeaver / VS Code
* **Dataset:** Pagila (`init/pagila-schema.sql`, `init/pagila-data.sql`)

## Project Structure

```text
sql_practice/
├── init/
│   ├── pagila-schema.sql      # Pagila database schema
│   └── pagila-data.sql        # Pagila seed data
├── queries/
│   └── pagila_practice.sql    # SQL queries for each practice task
├── screenshots/               # Query result screenshots from DBeaver
├── .env                       # Environment variables (do not commit)
├── .gitignore
├── docker-compose.yml
└── README.md
```

## Getting Started

1. Review connection settings in `.env` and service configuration in `docker-compose.yml`.
2. Start the PostgreSQL 18 container:
   ```bash
   docker compose up -d
   ```
3. Connect to the database in DBeaver, run the initialization scripts if setting up a fresh instance, and execute queries from `queries/pagila_practice.sql`.

---

## Queries & Results

### 1. Number of Movies by Category
> Output the number of movies in each category, sorted descending.

![Task 1 result](screenshots/q01.png)

---

### 2. Top 10 Actors by Rental Count
> Output the 10 actors whose movies rented the most, sorted in descending order.

![Task 2 result](screenshots/q02.png)

---

### 3. Highest-Spending Movie Category
> Output the category of movies on which the most money was spent.

![Task 3 result](screenshots/q03.png)

---

### 4. Movies Not in Inventory (Without `IN`)
> Print the names of movies that are not in the inventory. Write a query without using the IN operator.

![Task 4 result](screenshots/q04.png)

---

### 5. Top 3 Actors in the "Children" Category (Including Ties)
> Output the top 3 actors who have appeared the most in movies in the “Children” category. If several actors have the same number of movies, output all of them.

![Task 5 result](screenshots/q05.png)

---

### 6. Cities by Active and Inactive Customer Counts
> Output cities with the number of active and inactive customers (active - customer.active = 1). Sort by the number of inactive customers in descending order.

![Task 6 result](screenshots/q06.png)

---

### 7. Top Movie Category by Total Rental Hours for Cities Starting with "a" or Containing "-"
> Output the category of movies that have the highest number of total rental hours in the city (customer.address_id in this city) and that start with the letter “a”. Do the same for cities that have a “-” in them. Write everything in one query.

![Task 7 result](screenshots/q07.png)