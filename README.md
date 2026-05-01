# Flight Management System

A DBMS-focused airline operations project based on the provided synopsis. The project demonstrates relational design, normalization, constraints, transactions, stored procedures, triggers, SQL reporting, and a Streamlit interface.

## Core Scope

- Flight scheduling and route management
- Aircraft and airport management
- Passenger registration and nationality records
- Ticket booking, fare calculation, payment status, and cancellation
- Employee records assigned to airports
- Revenue, occupancy, route utilization, and transaction reports

## DBMS Concepts Demonstrated

- 9 normalized core tables plus an audit log
- Primary keys, foreign keys, unique constraints, and check constraints
- Third Normal Form documentation in `database/normalization.md`
- Stored functions and procedures for fare calculation and booking workflows
- Triggers for seat validation, automatic fare totals, seat availability, and audit logging
- Transaction examples using `COMMIT`, `ROLLBACK`, and `SAVEPOINT`
- SQL views and analytical queries

## Setup Order

Run the SQL scripts in this order:

```sql
source database/schema.sql;
source database/constraints.sql;
source database/procedures.sql;
source database/triggers.sql;
source database/seed_data.sql;
source database/queries.sql;
```

`procedures.sql` must be loaded before `triggers.sql` because the triggers call the fare calculation function.

## Python Setup

```bash
pip install -r requirements.txt
```

Create a `.env` file or set environment variables:

```bash
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=yourpassword
DB_NAME=flight_management
```

## Run

```bash
streamlit run frontend/streamlit_app.py
```

## Project Structure

```text
database/
  schema.sql
  constraints.sql
  procedures.sql
  triggers.sql
  transactions.sql
  queries.sql
  seed_data.sql
  normalization.md
app/
  db.py
  queries.py
  services.py
frontend/
  streamlit_app.py
```

The frontend is only an interface layer; the core booking and validation behavior lives in SQL.
