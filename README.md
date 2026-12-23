# Retro Rentals — Relational Database & Streaming Transition

A normalized Microsoft SQL Server relational database designed to transition a legacy 1980s brick-and-mortar movie rental store into a modern digital streaming platform.

> **Course:** CIS 3750 — Appalachian State University  
> **Tech Stack:** Microsoft SQL Server · T-SQL · SSMS 21 · VS Code

---

## Project Overview

Rather than tracking physical VHS inventory, **Retro Rentals** uses a subscription and `StreamHistory` watch model to support digital streaming operations, content licensing compliance, and customer analytics.

### Key Features
- **Normalized Relational Schema (7 Tables):**
  1. `MovieCustomers` — Customer profiles, unique contact info, age, and join date
  2. `Genres` — Reference lookup table of movie genres
  3. `Movies` — Movie catalog including release year, director, and `LicenseExpirationDate`
  4. `MovieGenres` — Bridge table resolving the many-to-many relationship between movies and genres
  5. `SubscriptionPlans` — Tiered pricing plans (`Cost`, `DurationDays`)
  6. `Subscriptions` — Customer plan assignments with status constraints (`Active`, `Canceled`, `Expired`)
  7. `StreamHistory` — Event-level viewing log with optional 1–5 `UserRating` validation
- **Automated License Compliance:** Tracks streaming contract expiration dates and flags titles needing renewal within 30, 60, or 90 days.
- **Business Intelligence Queries:** Demonstrates revenue normalization, customer demographic segmentation, and genre popularity reporting.

---

## Entity-Relationship Diagram

![Retro Rentals ER Diagram](docs/erd_diagram.png)

*(If the image preview doesn't render for your file format, see `docs/ER_Diagram.docx`.)*

---

## Repository Structure

```text
retro-rentals-sql-database/
├── README.md
├── .gitignore
├── sql/
│   ├── 00_drop_tables.sql                  # Clean teardown script
│   ├── 01_schema.sql                       # CREATE TABLE statements & constraints
│   ├── 02_seed_movies.sql                  # Movie catalog seed data
│   ├── 03_seed_movie_genres.sql            # Movie-to-genre mappings
│   ├── 04_assign_license_dates.sql         # Simulates streaming license expirations
│   ├── 05_seed_customers_and_activity.sql  # Sample customers, subscriptions & streams
│   ├── 06_analytics_queries.sql            # Executive, legal & marketing demo queries
│   └── all_in_one.sql                      # Combined setup script
├── docs/
│   ├── ER_Diagram.docx
│   ├── Database_Documentation.docx
│   ├── Retro_Rentals_Project_Paper.docx
│   └── Retro_Rentals_Presentation.pptx
└── screenshots/                            # Add SSMS query result screenshots here
```

---

## Sample Analytical Queries

### 1. Monthly Recurring Revenue & Share by Subscription Plan
Normalizes annual plans (`Cost / 12`) to compare true monthly revenue across active subscription tiers:

```sql
SELECT 
    sp.PlanName,
    COUNT(s.CustomerID) AS ActiveSubscribers,
    FORMAT(
        SUM(CASE WHEN sp.DurationDays = 365 THEN sp.Cost / 12 ELSE sp.Cost END),
        'C', 'en-US'
    ) AS TrueMonthlyRevenue,
    FORMAT(
        SUM(CASE WHEN sp.DurationDays = 365 THEN sp.Cost / 12 ELSE sp.Cost END) /
        (SELECT SUM(CASE WHEN sp2.DurationDays = 365 THEN sp2.Cost / 12 ELSE sp2.Cost END)
         FROM Subscriptions s2
         JOIN SubscriptionPlans sp2 ON s2.PlanID = sp2.PlanID
         WHERE s2.Status = 'Active'),
        'P'
    ) AS RevenueShare
FROM Subscriptions s
JOIN SubscriptionPlans sp ON s.PlanID = sp.PlanID
WHERE s.Status = 'Active'
GROUP BY sp.PlanName
ORDER BY TrueMonthlyRevenue DESC;
```

### 2. Upcoming License Expiration Alert
Identifies movies whose streaming rights expire within the next 90 days and assigns renewal priority:

```sql
SELECT 
    m.Title,
    m.LicenseExpirationDate,
    DATEDIFF(day, GETDATE(), m.LicenseExpirationDate) AS DaysUntilExpiration,
    CASE 
        WHEN DATEDIFF(day, GETDATE(), m.LicenseExpirationDate) < 30 THEN 'CRITICAL - RENEW NOW'
        WHEN DATEDIFF(day, GETDATE(), m.LicenseExpirationDate) < 60 THEN 'High Priority'
        ELSE 'Review Soon'
    END AS Status
FROM Movies m
WHERE m.LicenseExpirationDate BETWEEN GETDATE() AND DATEADD(day, 90, GETDATE())
ORDER BY DaysUntilExpiration ASC;
```

### 3. Most Popular Genres by Age Group
Segments customers into demographic brackets to measure stream volume and average user ratings by genre (see `sql/06_analytics_queries.sql`).

---

## How to Run Locally

1. Open **SQL Server Management Studio (SSMS)** (or Azure Data Studio / VS Code with the MSSQL extension) and connect to a SQL Server instance.
2. Create a new database (e.g., `RetroRentals`).
3. Run the scripts in order inside `sql/`:
   - `01_schema.sql` → creates all 7 tables, keys, constraints, and genres.
   - `02_seed_movies.sql` → populates the movie catalog.
   - `03_seed_movie_genres.sql` → links movies to genres.
   - `04_assign_license_dates.sql` → populates randomized license expiration dates.
   - `05_seed_customers_and_activity.sql` → adds sample customers, subscriptions, and stream history.
   - *(Shortcut: run `all_in_one.sql` to execute setup in a single pass.)*
4. Execute `06_analytics_queries.sql` to view the business intelligence reports.
