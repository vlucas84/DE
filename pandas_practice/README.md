# Pandas Practice — Adult Dataset

Exploratory data analysis of the 1994 Census dataset (`adult.data.csv`) using `pandas` in `assignment_pandas.ipynb`.

## Project Structure

```text
pandas_practice/
├── dataset/
│   └── adult.data.csv          # Source Adult Census dataset
├── assignment_pandas.ipynb     # Analysis notebook with tasks 1–14
└── README.md                   # Project overview and key findings
```

## Setup & Run

1. Activate a Python environment (Python 3.10+ recommended) and ensure `pandas` and `ipykernel` / `jupyter` are installed.
2. Open `assignment_pandas.ipynb` in VS Code.
3. Run the cells from top to bottom.

## Key Findings (Tasks 1–14)

* **Sex (1):** 21,790 men and 10,771 women (32,561 records total).
* **Mean age of men (2):** `39.43`.
* **US citizens share (3):** `89.59%` (29,170 out of 32,561).
* **Age and income (4-5):** `>50K` mean `44.25` (std `10.52`), `<=50K` mean `36.78` (std `14.02`).
* **Higher education among `>50K` (6):** `False` — not all high earners hold the listed degrees.
* **Age by race and sex (7):** summary via `groupby(["race", "sex"])["age"].describe()`; max age for `Asian-Pac-Islander` males is `90.0`.
* **Marital status among men (8):** higher `>50K` share among married men (`44.05%`) than single men (`8.45%`).
* **Working hours (9):** max `99` hrs/week (85 people), with `29.41%` earning `>50K`.
* **Country and income (10):** mean `hours-per-week` by `(native-country, salary)`.
* **Age groups (11-13):** `pd.cut` with half-open intervals (`young` 16–34, `adult` 35–69, `retiree` 70–100); `adult` has the highest `>50K` share (`34.89%`, 6,240 people).
* **Occupation filter (14):** group counts across all `occupation` values; `filter_func` (`mean(age) <= 40` and `min(hours-per-week) > 5`) returns `Armed-Forces`.