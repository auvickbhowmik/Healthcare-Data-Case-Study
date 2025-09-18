# Healthcare Data Case Study

SQL + Retool dashboard for identifying and analyzing **missing patient encounters** between EHR and imported systems.

---

## Overview

Healthcare organizations often face **data discrepancies** between multiple systems. This project:

* Uses SQL queries to find **missing or mismatched patient encounters**.
* Provides a **Retool dashboard** to explore results interactively.

---

## Features

* Identify encounters present in EHR but missing in imports.
* Highlight mismatches or duplicates.
* Explore results by date, patient, or department via dashboard.

---

## Tools

* **SQL** (PostgreSQL/MySQL)
* **Retool** (for dashboard)
* Sample data & outputs included

---

## Usage

1. Clone the repo:

   ```bash
   git clone https://github.com/auvickbhowmik/Healthcare-Data-Case-Study.git
   cd Healthcare-Data-Case-Study
   ```
2. Import sample data into your DB.
3. Run SQL scripts from `sql_queries/`.
4. (Optional) Connect to **Retool** and build dashboard with provided queries.

---

## Repo Structure

```
data/           -> sample input data
output_data/    -> SQL results
sql_queries/    -> core SQL scripts
HDA-Screenshot.png -> dashboard example
```

---

## Contact

**Author**: [Auvick Bhowmik](https://github.com/auvickbhowmik)
