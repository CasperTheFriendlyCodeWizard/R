# SQLite Database Explorer - R Shiny App

A read-only Shiny application for exploring SQLite databases with an interactive interface.

## Features

- **Database Connection**: Connect to any SQLite database file
- **Table Browser**: View all available tables in the database
- **Schema Viewer**: Examine table structures and column definitions
- **Data Preview**: Browse table data with pagination (limited to 1000 rows for performance)
- **Custom SQL Queries**: Execute custom SELECT queries
- **Export to CSV**: Download table data or query results
- **Read-Only Mode**: Safe exploration without risk of modifying data

## Prerequisites

Install the required R packages:

```r
install.packages(c("shiny", "DBI", "RSQLite", "DT"))
```

## Setup

### 1. Create Sample Database

Run the `create_sample_db.R` script to create a sample SQLite database with two tables:

```r
source("create_sample_db.R")
```

This will create `sample_database.db` with:
- **employees**: 10 sample employee records with departments, salaries, and hire dates
- **sales_transactions**: 20 sample sales transactions linked to employees

### 2. Launch the Shiny App

Run the app:

```r
shiny::runApp("app.R")
```

Or in RStudio, open `app.R` and click "Run App".

## Usage Guide

### Connecting to a Database

1. Enter the path to your SQLite database file in the "Database Path" field
2. Click the "Connect" button
3. Available tables will appear in the "Select Table" dropdown

### Exploring Tables

1. Select a table from the dropdown menu
2. Click "Load Table Data"
3. Switch between tabs:
   - **Table Schema**: View column names, types, and constraints
   - **Table Data**: Browse the actual data with interactive table

### Running Custom Queries

1. Navigate to the sidebar "Custom SQL Query" section
2. Enter your SELECT query
3. Click "Run Query"
4. Results will appear in the "Query Results" tab

**Note**: Only SELECT queries are allowed for read-only safety.

### Exporting Data

Click the "Download as CSV" button on either the Table Data or Query Results tab to export the current view.

## File Structure

```
.
├── app.R                   # Main Shiny application
├── create_sample_db.R      # Script to generate sample database
├── sample_database.db      # SQLite database (created after running setup)
└── README.md              # This file
```

## Security Notes

- The app enforces read-only mode by validating that queries start with SELECT
- Database connections are properly closed when sessions end
- No write operations (INSERT, UPDATE, DELETE, DROP) are permitted

## Troubleshooting

**"Database file not found" error**:
- Ensure the database path is correct
- Use absolute paths or paths relative to the app directory

**"Package not found" errors**:
- Install all required packages listed in Prerequisites

**Connection issues**:
- Verify the SQLite file is not corrupted
- Check file permissions

## Example Queries

```sql
-- View all employees in Engineering
SELECT * FROM employees WHERE department = 'Engineering';

-- Calculate average salary by department
SELECT department, AVG(salary) as avg_salary
FROM employees
GROUP BY department;

-- Join employees with their sales
SELECT e.first_name, e.last_name, s.product, s.amount, s.transaction_date
FROM employees e
JOIN sales_transactions s ON e.employee_id = s.employee_id
ORDER BY s.transaction_date DESC;
```

## License

Open source - feel free to modify and adapt for your needs.
