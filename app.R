library(shiny)
library(DBI)
library(RSQLite)
library(DT)

# UI
ui <- fluidPage(
  titlePanel("SQLite Database Explorer (Read-Only)"),

  sidebarLayout(
    sidebarPanel(
      h4("Database Connection"),
      textInput("db_path", "Database Path:", value = "sample_database.db"),
      actionButton("connect_btn", "Connect", class = "btn-primary"),
      hr(),

      conditionalPanel(
        condition = "output.connected",
        h4("Available Tables"),
        selectInput("table_select", "Select Table:", choices = NULL),
        actionButton("load_table", "Load Table Data", class = "btn-success"),
        hr(),

        h4("Custom SQL Query"),
        textAreaInput("sql_query", "SQL Query:",
                      placeholder = "SELECT * FROM table_name LIMIT 100",
                      rows = 4),
        actionButton("run_query", "Run Query", class = "btn-info"),
        helpText("Note: Only SELECT queries are allowed (read-only mode)")
      )
    ),

    mainPanel(
      tabsetPanel(
        id = "main_tabs",
        tabPanel("Table Schema",
                 h3(textOutput("schema_title")),
                 DTOutput("schema_table")
        ),
        tabPanel("Table Data",
                 h3(textOutput("data_title")),
                 fluidRow(
                   column(6, textOutput("row_count")),
                   column(6, align = "right",
                          downloadButton("download_data", "Download as CSV"))
                 ),
                 hr(),
                 DTOutput("data_table")
        ),
        tabPanel("Query Results",
                 h3("Custom Query Results"),
                 fluidRow(
                   column(6, textOutput("query_row_count")),
                   column(6, align = "right",
                          downloadButton("download_query", "Download as CSV"))
                 ),
                 hr(),
                 DTOutput("query_table")
        )
      )
    )
  )
)

# Server
server <- function(input, output, session) {

  # Reactive values
  rv <- reactiveValues(
    con = NULL,
    connected = FALSE,
    current_data = NULL,
    query_data = NULL,
    current_table = NULL
  )

  # Connect to database
  observeEvent(input$connect_btn, {
    tryCatch({
      if (!is.null(rv$con)) {
        dbDisconnect(rv$con)
      }

      if (!file.exists(input$db_path)) {
        showNotification("Database file not found!", type = "error")
        return()
      }

      rv$con <- dbConnect(RSQLite::SQLite(), input$db_path)
      rv$connected <- TRUE

      # Get list of tables
      tables <- dbListTables(rv$con)
      updateSelectInput(session, "table_select", choices = tables)

      showNotification("Connected successfully!", type = "message")
    }, error = function(e) {
      showNotification(paste("Connection error:", e$message), type = "error")
      rv$connected <- FALSE
    })
  })

  # Check if connected
  output$connected <- reactive({
    rv$connected
  })
  outputOptions(output, "connected", suspendWhenHidden = FALSE)

  # Load selected table
  observeEvent(input$load_table, {
    req(rv$con, input$table_select)

    tryCatch({
      rv$current_table <- input$table_select

      # Get table schema
      schema_query <- sprintf("PRAGMA table_info(%s)", input$table_select)
      schema <- dbGetQuery(rv$con, schema_query)
      output$schema_table <- renderDT({
        datatable(schema, options = list(pageLength = 20), rownames = FALSE)
      })

      # Get table data
      data_query <- sprintf("SELECT * FROM %s LIMIT 1000", input$table_select)
      rv$current_data <- dbGetQuery(rv$con, data_query)

      output$data_table <- renderDT({
        datatable(rv$current_data,
                  options = list(pageLength = 25, scrollX = TRUE),
                  rownames = FALSE)
      })

      # Update titles
      output$schema_title <- renderText({
        paste("Schema:", input$table_select)
      })

      output$data_title <- renderText({
        paste("Data Preview:", input$table_select)
      })

      # Get row count
      count_query <- sprintf("SELECT COUNT(*) as count FROM %s", input$table_select)
      row_count <- dbGetQuery(rv$con, count_query)$count
      output$row_count <- renderText({
        paste("Total rows:", format(row_count, big.mark = ","))
      })

      showNotification("Table loaded successfully!", type = "message")

    }, error = function(e) {
      showNotification(paste("Error loading table:", e$message), type = "error")
    })
  })

  # Run custom SQL query
  observeEvent(input$run_query, {
    req(rv$con, input$sql_query)

    # Validate that query is read-only (starts with SELECT)
    query <- trimws(input$sql_query)
    if (!grepl("^SELECT", query, ignore.case = TRUE)) {
      showNotification("Only SELECT queries are allowed!", type = "error")
      return()
    }

    tryCatch({
      rv$query_data <- dbGetQuery(rv$con, query)

      output$query_table <- renderDT({
        datatable(rv$query_data,
                  options = list(pageLength = 25, scrollX = TRUE),
                  rownames = FALSE)
      })

      output$query_row_count <- renderText({
        paste("Rows returned:", format(nrow(rv$query_data), big.mark = ","))
      })

      # Switch to query results tab
      updateTabsetPanel(session, "main_tabs", selected = "Query Results")

      showNotification("Query executed successfully!", type = "message")

    }, error = function(e) {
      showNotification(paste("Query error:", e$message), type = "error")
    })
  })

  # Download handlers
  output$download_data <- downloadHandler(
    filename = function() {
      paste0(rv$current_table, "_", Sys.Date(), ".csv")
    },
    content = function(file) {
      write.csv(rv$current_data, file, row.names = FALSE)
    }
  )

  output$download_query <- downloadHandler(
    filename = function() {
      paste0("query_results_", Sys.Date(), ".csv")
    },
    content = function(file) {
      write.csv(rv$query_data, file, row.names = FALSE)
    }
  )

  # Clean up connection on exit
  session$onSessionEnded(function() {
    if (!is.null(rv$con)) {
      dbDisconnect(rv$con)
    }
  })
}

# Run the app
shinyApp(ui = ui, server = server)
