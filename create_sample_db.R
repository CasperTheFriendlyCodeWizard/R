library(DBI)
library(RSQLite)

# Create/connect to SQLite database
con <- dbConnect(RSQLite::SQLite(), "sample_database.db")

# Create first sample table: employees
employees <- data.frame(
  employee_id = 1:10,
  first_name = c("John", "Jane", "Mike", "Sarah", "Tom", "Emily", "David", "Lisa", "Chris", "Anna"),
  last_name = c("Smith", "Doe", "Johnson", "Williams", "Brown", "Davis", "Miller", "Wilson", "Moore", "Taylor"),
  department = c("Sales", "Engineering", "HR", "Engineering", "Sales", "Marketing", "Engineering", "HR", "Marketing", "Sales"),
  salary = c(55000, 85000, 60000, 92000, 58000, 65000, 88000, 62000, 70000, 56000),
  hire_date = as.Date(c("2020-01-15", "2019-03-22", "2021-06-10", "2018-11-05",
                        "2020-09-18", "2019-07-30", "2018-05-12", "2021-02-28",
                        "2020-04-14", "2021-08-09"))
)

# Create second sample table: sales_transactions
sales_transactions <- data.frame(
  transaction_id = 1:20,
  employee_id = sample(1:10, 20, replace = TRUE),
  product = sample(c("Product A", "Product B", "Product C", "Product D", "Product E"), 20, replace = TRUE),
  amount = round(runif(20, min = 100, max = 5000), 2),
  transaction_date = sample(seq(as.Date("2023-01-01"), as.Date("2023-12-31"), by = "day"), 20),
  region = sample(c("North", "South", "East", "West"), 20, replace = TRUE)
)

# Write tables to database
dbWriteTable(con, "employees", employees, overwrite = TRUE)
dbWriteTable(con, "sales_transactions", sales_transactions, overwrite = TRUE)

# Verify tables were created
print("Tables in database:")
print(dbListTables(con))

# Close connection
dbDisconnect(con)

print("Sample database created successfully!")
