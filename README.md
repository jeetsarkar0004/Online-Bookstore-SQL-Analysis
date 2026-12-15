# Online Bookstore Sales Analysis (SQL)

A MySQL project that loads an online bookstore's data into three related tables and answers 20 questions about its books, customers and orders.

> **About this project:** This began as a SQL course assignment. The business questions and sample data were provided with it. I wrote the original queries, then reviewed, corrected and documented them for this portfolio.

## Problem statement

A bookstore wants to understand what it sells, who buys from it and whether its stock can cover its orders. This analysis uses SQL to answer those questions.

## Dataset

Sample data supplied with the assignment. It appears to be synthetic, so the findings demonstrate analytical method rather than real market behaviour.

| File | Rows | Columns |
|---|---|---|
| `data/Books.csv` | 500 | book ID, title, author, genre, published year, price, stock |
| `data/Customers.csv` | 500 | customer ID, name, email, phone, city, country |
| `data/Orders.csv` | 500 | order ID, customer ID, book ID, order date, quantity, total amount |

`orders` links to `customers` through `customer_id` and to `books` through `book_id`. Orders run from December 2022 to December 2024.

## Business questions

**Basic**
1. Which books are in the Fiction genre?
2. Which books were published after 1950?
3. Which customers are from Canada?
4. Which orders were placed in November 2023?
5. How many books are in stock in total?
6. What is the most expensive book?
7. Which customers ordered more than one copy in a single order?
8. Which orders exceed $20?
9. Which genres does the store carry?
10. Which books have the lowest stock?
11. What is the total revenue?

**Advanced**
1. How many books were sold in each genre?
2. What is the average price of a Fantasy book?
3. Which customers placed at least two orders?
4. Which books were ordered most often?
5. What are the three most expensive Fantasy books?
6. How many books has each author sold?
7. Which cities have customers who spent more than $30 in total?
8. Who is the highest-spending customer?
9. How much stock remains after fulfilling all orders?

## SQL techniques used

- **Table design:** primary keys, foreign keys, data types
- **Data loading:** `LOAD DATA LOCAL INFILE`, date conversion with `STR_TO_DATE`
- **Filtering and sorting:** `WHERE`, `DISTINCT`, `ORDER BY`, `LIMIT`
- **Aggregation:** `SUM`, `AVG`, `COUNT`, `GROUP BY`, `HAVING`
- **Joins:** `INNER JOIN`, `LEFT JOIN`
- **Other:** subquery, CTE, `RANK()` window function, `COALESCE`

## Analysis process

1. Created the database and three related tables.
2. Loaded the CSV files and checked row counts.
3. Answered the basic questions on books, customers and orders.
4. Joined tables to analyse sales, customers and inventory.
5. Reviewed each query against its question and corrected those that did not fully answer it.

## Key findings

**Sales**
- 500 orders covered 2,697 books and brought in **$75,628.66**.
- **Mystery** sold the most copies and **Fiction** the fewest.

| Genre | Copies sold |
|---|---|
| Mystery | 504 |
| Science Fiction | 447 |
| Fantasy | 446 |
| Romance | 439 |
| Non-Fiction | 351 |
| Biography | 285 |
| Fiction | 225 |

**Customers**
- 307 of 500 customers placed an order, and **139** of them ordered at least twice.
- The highest spender was Kim Turner, at $1,398.90.

**Books and inventory**
- Seven books tie as most frequently ordered, with 4 orders each.
- Five books have zero stock.
- **30 books have more copies ordered than recorded in stock.** This is a possible inventory gap. The data does not say whether stock was recorded before or after these orders.

## How to run

**Requirements:** MySQL Server 8.0 or later with the `mysql` command-line client. No other dependencies.

**Warning:** the script drops and recreates any database named `bookstore`.

1. Clone or download this repository.
2. Open a terminal in the project's root folder.
3. Run:

```bash
mysql --local-infile=1 -u root -p -e "source sql/bookstore_analysis.sql"
```

The account needs admin rights, because the script enables `local_infile`. The first result table should show 500 rows for each of the three tables.

**Using MySQL Workbench:** add `OPT_LOCAL_INFILE=1` under the connection's Advanced → Others box, reconnect, and replace the `data/...` paths in the script with full paths.

## Project structure

```
online-bookstore-sql-analysis/
├── data/                       # Books, Customers, Orders CSVs
├── sql/
│   └── bookstore_analysis.sql  # setup, loading and analysis
├── .gitattributes              # preserves CSV line endings
└── README.md
```

## What you can learn from this project

- How `WHERE` (filters rows) differs from `HAVING` (filters groups).
- Why grouping by an ID is safer than grouping by a name.
- How `RANK()` shows ties that `LIMIT 1` would hide.
- How `LEFT JOIN` keeps records that have no sales.

## Limitations

- Small sample dataset that appears synthetic.
- Each order holds only one book title.
- Authors are identified by name only, so two people sharing a name would be combined.
- No cost data, so profit cannot be analysed.
- Stock has no date attached.

## Possible future improvements

- Monthly and yearly sales trends.
- Revenue by genre and country.
- A list of books that have never been ordered.
- Views for recurring reports, and a dashboard in Power BI or Tableau.

## Author

**Jeet Sarkar**
