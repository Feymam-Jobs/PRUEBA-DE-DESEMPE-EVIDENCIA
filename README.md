# EcoMarket Riwi S.A.S. — Relational Database Project

## Project Description

EcoMarket Riwi S.A.S. is a company that distributes fresh food products to
supermarkets, restaurants, and specialized stores across several cities.
For years the company managed its entire operation in a single Excel
spreadsheet updated by different areas (purchasing, logistics, inventory,
and sales), which led to duplicated clients, inconsistent product and
category names, duplicated distribution centers, inconsistently written
city names, and unreliable reports.

This project transforms that spreadsheet into a normalized relational
database (up to Third Normal Form) that guarantees data consistency,
eliminates redundancy, and enforces referential integrity through primary
keys, foreign keys, `UNIQUE` and `NOT NULL` constraints.

## Technologies

- **Database engine:** PostgreSQL 15+
- **Modeling tool:** draw.io (diagrams.net) / Graphviz
- **Data format for loading:** CSV (loaded via `COPY`)
- **Scripting language:** SQL (DDL, DML, DQL) and PL/pgSQL (stored function)

## Database Engine

PostgreSQL was selected because it offers strong support for `SERIAL`
primary keys, declarative `CHECK` constraints, native `COPY` bulk loading
from CSV files, and `PL/pgSQL` for building stored functions/procedures —
all of which are required by this project.

## Normalization Process

### Initial state

The original spreadsheet (`Dataset_EcoMarketRiwi_Jornada_Tarde.xlsx`) was a
single flat table with the columns: `ClientName, City, Product, Category,
DistributionCenter, OrderID, OrderDate, Quantity, UnitPrice, Stock`.

### Problems found

- **Duplicated clients** written differently: `SuperMax` / `super max` /
  `SuperMax ` (trailing space).
- **Inconsistent city names**: `Bogotá` / `Bogota`, `Barranquilla` /
  `Barranquila`, `Pereira` / `Pereria`, `Manizales` / `Manizalez`, `Cúcuta`
  / `Cucuta`.
- **Duplicated products** with different names for the same item:
  `Apple Gala` / `Gala Apple`, `Whole Milk` / `Milk 1L`, `Rice 1kg` / `Rice`.
- **Inconsistent categories**: `Fruits` / `Fruit`, `Meat` / `Meats`, `Oil` /
  `Oils`, `Grain` / `Grains`.
- **Duplicated distribution centers**: `Center North` used consistently,
  but `Coast DC` / `Coastal DC`, `East Hub` written differently across rows.
- **Mixed, repeating information**: client, product, category, distribution
  center, and stock data were all repeated on every single order row.

### Applied transformations

**1st Normal Form (1NF)** — Each column was reduced to a single atomic
value (no repeating groups); every row already represented a single
order-product event, so the main 1NF work was splitting the flat structure
into distinct subjects instead of mixing client, product, and order data in
one row.

**2nd Normal Form (2NF)** — All non-key attributes were made dependent on
the *whole* primary key of their table. For example, `Quantity` and
`UnitPrice` depend on the combination (order, product), so they were moved
to a dedicated `eco_order_details` table instead of staying in a single
wide `orders` table.

**3rd Normal Form (3NF)** — All transitive dependencies were removed:
- `City` was extracted into its own table because it does not depend on
  the client's ID directly in a 1:1 way — cities are shared across many
  clients and many distribution centers.
- `Category` was extracted from `Product` for the same reason (many
  products share the same category).
- `Stock` was moved out of the product record into `eco_inventory`, since
  stock actually depends on the pair (product, distribution center), not
  on the product alone.

### Final normalized model (8 tables)

`eco_cities`, `eco_categories`, `eco_distribution_centers`, `eco_products`,
`eco_clients`, `eco_orders`, `eco_order_details`, `eco_inventory`.

## Database Schema

Database name: **`bd_isaias_canate_puertadeoro`**

All table and column names are written in English and start with the
`eco_` prefix, as required.

| Table                        | Purpose                                            |
|-------------------------------|-----------------------------------------------------|
| `eco_cities`                  | Master list of unique cities                       |
| `eco_categories`               | Master list of unique product categories           |
| `eco_distribution_centers`    | Logistics centers, linked to a city                |
| `eco_products`                 | Products, linked to a category                     |
| `eco_clients`                  | Customers, linked to a city                         |
| `eco_orders`                   | Order header: client, distribution center, date    |
| `eco_order_details`            | Order lines: product, quantity, unit price          |
| `eco_inventory`                 | Stock per product per distribution center           |

Full DDL with `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `NOT NULL` and
`CHECK` constraints is in [`ddl/01_create_schema.sql`](ddl/01_create_schema.sql).

## Entity Relationship Diagram

Two versions are provided in [`er_diagram/`](er_diagram):

- **MER (conceptual)** — entities and relationships only:
  `eco_market_mer_diagram.png` / `eco_market_mer_diagram.drawio`
- **DER (detailed)** — tables with attributes, PK and FK:
  `eco_market_er_diagram.png` / `eco_market_er_diagram.drawio`

The `.drawio` files can be opened and edited at
[app.diagrams.net](https://app.diagrams.net) (File → Open From → Device).

## Database Creation Instructions

1. Make sure PostgreSQL 15+ is installed and running.
2. Connect with `psql` (or any SQL client) and run the DDL script:

```bash
psql -U <your_user> -f ddl/01_create_schema.sql
```

This creates the database `bd_isaias_canate_puertadeoro` and all 8 tables
with their constraints and indexes.

## Data Loading Instructions

Data was normalized and split into 8 CSV files under
[`load/csv/`](load/csv), one per table, matching the columns of each table
exactly.

**Loading method chosen:** `COPY`, PostgreSQL's native bulk-loading command,
because the data was already cleaned/normalized and `COPY` validates every
row against the table's constraints (PK, FK, UNIQUE, NOT NULL, CHECK)
while loading — proving the model can hold consistent data.

1. Edit the file paths inside [`load/02_load_data.sql`](load/02_load_data.sql)
   to point to your local copy of the `load/csv/` folder.
2. Run:

```bash
psql -U <your_user> -f load/02_load_data.sql
```

Load order (respecting referential integrity — parents before children):

1. `eco_cities`, `eco_categories`
2. `eco_distribution_centers`, `eco_products`
3. `eco_clients`
4. `eco_orders`
5. `eco_order_details`
6. `eco_inventory`

## SQL Query Explanation

All queries are in [`queries/04_business_queries.sql`](queries/04_business_queries.sql).

| # | Query                                   | Business need                                                            |
|---|-------------------------------------------|-----------------------------------------------------------------------------|
| 1 | Available inventory per product          | Purchasing manager needs current stock to plan new purchases              |
| 2 | Order history by city                    | Sales director needs to know which cities generate the most order volume  |
| 3 | Total sold by category                    | Finance manager needs to identify which categories generate more revenue  |
| 4 | Products with lowest inventory            | Logistics coordinator needs to know which products are about to run out   |
| 5 | Clients with most orders                  | Sales director needs to identify the most active clients                  |
| 6 | Inventory economic value per center       | General manager needs to know the value of stock held at each center      |

DML operations (insert client + order, update distribution center, delete
product without orders) are in [`dml/03_dml_operations.sql`](dml/03_dml_operations.sql).

## Extra Points (+20 pts)

Implemented in [`extra/05_views_and_procedures.sql`](extra/05_views_and_procedures.sql):

- **`eco_v_sales_by_category`** — view aggregating orders, units, and
  revenue per category.
- **`eco_v_client_activity`** — view aggregating orders, units, and total
  spend per client.
- **`eco_get_clients(p_client_id INT DEFAULT NULL)`** — stored function
  that returns a single client when given an ID, or all clients when
  given `NULL`.

## Project Structure

```
project/
├── ddl/01_create_schema.sql
├── load/
│   ├── 02_load_data.sql
│   └── csv/            (eco_cities.csv, eco_categories.csv, ...)
├── dml/03_dml_operations.sql
├── queries/04_business_queries.sql
├── extra/05_views_and_procedures.sql
├── er_diagram/
│   ├── eco_market_mer_diagram.png / .drawio
│   └── eco_market_er_diagram.png / .drawio
├── dataset/Dataset_EcoMarketRiwi_Jornada_Tarde.xlsx   (original file)
├── evidence/            (execution screenshots)
└── README.md
```

## Developer Information

- **Name:** Isaías Cañate
- **Clan:** Puerta de Oro
- **Program:** Riwi — Módulo 4, Bases de Datos Relacionales
- **Database:** `bd_isaias_canate_puertadeoro`
