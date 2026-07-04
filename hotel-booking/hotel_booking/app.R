library(shiny)
library(shinydashboard)
library(ggplot2)
library(dplyr)
library(DT)
library(readxl)
library(leaflet)

# --- CONFIGURACIÓN DE DATOS ---

# SOLUCIÓN 1: Carga condicional - NO cargar datos pesados al inicio
# Los datos se cargarán solo cuando el usuario navegue a las pestañas correspondientes

datos <- NULL  # Se cargará bajo demanda
datos1 <- NULL
datos2 <- NULL
datos3 <- NULL
datos4 <- NULL

# Cargar solo los datasets pequeños que son necesarios para los gráficos
tryCatch({
  datos1 <- read.csv("hotel1.csv", header = TRUE, sep = ",")
  datos2 <- read_excel("hotel2table.xlsx")
  datos4 <- read.csv("hotel4.csv", header = TRUE, sep = ",")
  datos3 <- read.csv("hotel3.csv", header = TRUE, sep = ",")
  
  # Renombrar columnas problemáticas
  names(datos1)[2] <- "reservation_status.hotel"
  names(datos3)[1] <- "Days.between.booking.and.arrival"
  
  message("Datos pequeños cargados exitosamente")
  
}, error = function(e) {
  message("Error al cargar los datos: ", e$message)
  # Crear dataframes de ejemplo
  datos1 <- data.frame(
    Month = c("Jan-15", "Feb-15", "Mar-15"),
    Frec = c(100, 150, 120),
    reservation_status.hotel = c("City Hotel", "Resort Hotel", "City Hotel")
  )
  datos2 <- data.frame(Day = c("Monday", "Tuesday"), Frec = c(1000, 1200))
  datos3 <- data.frame(Days.between.booking.and.arrival = c(10, 20, 30), Frec = c(50, 75, 60))
  datos4 <- data.frame(week = c(1, 2, 3), Frec = c(200, 250, 220), reservation_status.hotel = c("City Hotel", "Resort Hotel", "City Hotel"))
})


# --- INTERFAZ DE USUARIO (UI) ---
ui <- dashboardPage(
  header = dashboardHeader(
    title = "Hotel Flix",
    tags$li(class = "dropdown", tags$a(href = "https://www.linkedin.com/school/ie-business-school/posts/?feedView=all", icon("linkedin"), "LinkedIn", target = "blank")),
    tags$li(class = "dropdown", tags$a(href = "https://www.youtube.com/user/IEBusinessSchool", icon("youtube"), "Youtube", target = "blank")),
    tags$li(class = "dropdown", tags$a(href = "https://events.ie.edu/es/all-events/evento/data-visualization-challenge-with-bayer", icon("laptop"), "IE University", target = "blank"))
  ),
  
  sidebar = dashboardSidebar(
    sidebarMenu(
      id = "sidebarMenuid",
      menuItem("Home", tabName = "Home", icon = icon("home")),
      menuItem("Dashboard", tabName = "dashboard", icon = icon("dashboard")),
      menuItem("Analysis", tabName = "Analysis", icon = icon("bar-chart")),
      menuItem("Data", tabName = "Data", icon = icon("database")),
      menuItem("Map", tabName = "Map", icon = icon("map"))
    )
  ),
  
  body = dashboardBody(
    tabItems(
      # HOME TAB
      tabItem(
        tabName = "Home",
        tabBox(
          id = "t1", width = 12,
          tabPanel(
            "About",
            icon = icon("address-card"),
            fluidRow(
              column(
                width = 8,
                tags$img(src = "flexflex.jpg", width = "100%", style = "max-width: 600px; height: auto;"),
                tags$br(),
                tags$p("Photo FLix Hotel", style = "text-align: center; font-weight: bold; margin-top: 10px;")
              ),
              column(
                width = 4,
                tags$br(),
                tags$p("HotelFlix, a leading figure in data-driven boutique hotel experiences digitalizing the entire booking process, is in search of your strategic expertise. As this innovative company navigates the competitive market, your insights and guidance are crucial to enhancing its market position. This initiative offers you the unique opportunity to work alongside industry leaders, applying your knowledge, expertise, and data-driven strategic thinking to address HotelFlix's challenges. Your participation is more than just attending; it's a pivotal role in shaping HotelFlix's future and revolutionising the boutique hotel booking landscape across Europe. Embark on an engaging data visualization challenge designed to unleash your technical prowess and sharpen your strategic thinking in this data-driven opportunity.")
              )
            )
          ),
          tabPanel("Task1", icon = icon("address-card"), "HotelFlix, a leading figure in data-driven boutique hotel experiences digitalizing the entire booking process, is in search of your strategic expertise. As this innovative company navigates the competitive market, your insights and guidance are crucial to enhancing its market position. This initiative offers you the unique opportunity to work alongside industry leaders, applying your knowledge, expertise, and data-driven strategic thinking to address HotelFlix's challenges. Your participation is more than just attending; it's a pivotal role in shaping HotelFlix's future and revolutionising the boutique hotel booking landscape across Europe. Embark on an engaging data visualization challenge designed to unleash your technical prowess and sharpen your strategic thinking in this data-driven opportunity."),
          tabPanel("Task2", icon = icon("address-card"), "Use the data to see the different more repeated days of stay in the hotel in a barplot. Don't differentiate between weekends and week days. Here you can decide how many packages we need and for how many days. Don't be afraid, maybe if you sum one day more to these just created packages you attract more people."),
          tabPanel("Task3", icon = icon("address-card"), "Use the data to know the number of days that elapsed between the booking date and the arrival data for the cancelled booking. With this information, try to create different periods with different penalties that make sense to you. I.e.:365-100 days 25% penalty, 99-30 days 50% penalty, 29-3 days 75% penalty and 0-2 days 90% penalty. There is no perfect solution here, it is about thinking about grouping the cancellations based on the days from booking. Justify your response."),
          tabPanel("Task4", icon = icon("address-card"), "Using the number of days between booking and arrival date, calculate the most demanded weeks, show it in a plot and make a prediction about the next most demanded weeks. Justify your response.")
        )
      ),
      
      # DASHBOARD TAB
      tabItem(
        tabName = "dashboard",
        tabBox(
          id = "t2", width = 12,
          tabPanel(
            "Dashboard",
            icon = icon("bar-chart-o"),
            fluidRow(
              box(title = "1.Number of booking", status = "primary", solidHeader = TRUE, collapsible = TRUE, plotOutput("dash1", height = 340)),
              box(title = "2.Days of stay in the hotel", status = "primary", solidHeader = TRUE, collapsible = TRUE, plotOutput("dash2", height = 340)),
              box(title = "3.Days that elapsed between the booking date and the arrival date", status = "primary", solidHeader = TRUE, collapsible = TRUE, plotOutput("dash3", height = 340)),
              box(title = "4.The most demanded weeks", status = "primary", solidHeader = TRUE, collapsible = TRUE, plotOutput("dash4", height = 340))
            )
          )
        )
      ),
      
      # DATA TAB
      tabItem(
        tabName = "Data",
        tabBox(
          id = "t3", width = 12,
          tabPanel("Tables1", icon = icon("database"), dataTableOutput("dataT1")),
          tabPanel("Tables2", icon = icon("database"), dataTableOutput("dataT2")),
          tabPanel("Tables3", icon = icon("database"), dataTableOutput("dataT3")),
          tabPanel("Tables4", icon = icon("database"), dataTableOutput("dataT4"))
        )
      ),
      
      # ANALYSIS TAB
      tabItem(
        tabName = "Analysis",
        tabBox(
          id = "t4", width = 12,
          tabPanel(
            "Analysis",
            icon = icon("address-card"),
            fluidRow(
              box(title = "1.Number of booking", status = "primary", solidHeader = TRUE, plotOutput("anal1", height = 250)),
              box(title = "1.Analysis", status = "warning", solidHeader = TRUE, height = 250, "A seasonality can be observed in the reservations of the City and Resort hotels that have already checked out. During the months of January to March and October to December, a low season is experienced, while from April to June and July to September, a high season is experienced. Furthermore, this seasonality seems to be more pronounced in the city's hotels."),
              box(title = "2.Days of stay in the hotel", status = "primary", solidHeader = TRUE, plotOutput("anal2", height = 250)),
              box(title = "2.Analysis", status = "warning", solidHeader = TRUE, height = 250, "We calculate the number of guests staying daily. With customer arrival data and the number of nights they stay and check out. It can be seen that from Monday to Wednesday the demand is slightly lower than the other days. In order to take better advantage of the hotel's installed capacity, we could create a discount package from Monday to Wednesday and other packages that include weekends along with Mondays, Mars and Wednesday."),
              box(title = "3.Days that elapsed between the booking date and the arrival date", status = "primary", solidHeader = TRUE, plotOutput("anal3", height = 250)),
              box(title = "3.Analysis", status = "warning", solidHeader = TRUE, height = 250, "Of the canceled registrations, we analyze the frequencies according to the differences in booking days and arrivals. Weighting those with the highest frequency in the graph. And thus be able to suggest 4 periods with different penalties. 1.From 0 to 7 days, 85% penalty. 2.From 8 to 30 days, 75% penalty. 3.From 31 to 120 days, 50% penalty. 4.From 121 days or more, 25% penalty. In order to improve the indicator, a period of 30 to 60 days could be created with a higher % penalty, reaching 60% because 25% of cancellations have these characteristics."),
              box(title = "4.The most demanded weeks", status = "primary", solidHeader = TRUE, plotOutput("anal4", height = 250)),
              box(title = "4.Analysis", status = "warning", solidHeader = TRUE, height = 250, "Observing the annual seasonality of demand in most cases in the hotel reservation states we can forecast until the end of the year 2017 and in the cases that are flat we forecast the demand as an average. Thus resulting in the disaggregated demand that finally gives us It will allow you to have a forecast of demand.")
            )
          )
        )
      ),
      
      # MAP TAB
      tabItem(
        tabName = "Map",
        tabBox(
          id = "t5", width = 12,
          tabPanel("Map", icon = icon("map"), leafletOutput("hotel_map", height = 600))
        )
      )
    )
  )
)


# --- SERVIDOR (SERVER) ---
server <- function(input, output, session) {
  
  # DATA TAB OUTPUTS (Tables 1-4)
  output$dataT1 <- renderDataTable({
    req(datos1)
    datatable(datos1, options = list(pageLength = 10, scrollX = TRUE))
  })
  
  output$dataT2 <- renderDataTable({
    req(datos2)
    datatable(datos2, options = list(pageLength = 10, scrollX = TRUE))
  })
  
  output$dataT3 <- renderDataTable({
    req(datos3)
    datatable(datos3, options = list(pageLength = 10, scrollX = TRUE))
  })
  
  output$dataT4 <- renderDataTable({
    req(datos4)
    datatable(datos4, options = list(pageLength = 10, scrollX = TRUE))
  })
  
  
  # DASHBOARD TAB PLOTS
  output$dash1 <- renderPlot({
    req(datos1)
    ggplot(datos1, aes(x = Month, y = Frec, color = reservation_status.hotel, group = reservation_status.hotel)) +
      geom_line(lwd = 1.0) +
      geom_point(size = 1.3) +
      scale_color_manual(values = c("red", "gray", "blue1", "#217832", "gray", "gray")) +
      ggtitle("Number of bookings by reservation status and hotel") +
      facet_wrap(~ reservation_status.hotel) +
      scale_x_discrete(limits = c("Nov-14", "Dec-14", "Jan-15", "Feb-15", "Mar-15", "Apr-15", "May-15", "Jun-15", "Jul-15", "Aug-15", "Sep-15", "Oct-15", "Nov-15", "Dec-15", "Jan-16", "Feb-16", "Mar-16", "Apr-16", "May-16", "Jun-16", "Jul-16", "Aug-16", "Sep-16", "Oct-16", "Nov-16", "Dec-16", "Jan-17", "Feb-17", "Mar-17", "Apr-17", "May-17", "Jun-17", "Jul-17", "Aug-17", "Sep-17")) +
      theme(axis.text.x = element_text(angle = 45, hjust = 1, size = 8),
            plot.title = element_text(size = 12),
            legend.position = "bottom")
  })
  
  output$dash2 <- renderPlot({
    req(datos2)
    ggplot(datos2, aes(x = Day, y = Frec)) +
      geom_bar(stat = "identity", fill = "lightblue", colour = "black") +
      geom_text(aes(label = Frec), vjust = 1.5, colour = "black") +
      ggtitle("Days of stay in the hotel") +
      scale_x_discrete(limits = c("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday")) +
      theme(axis.text.x = element_text(angle = 45, hjust = 1, size = 9),
            plot.title = element_text(size = 12))
  })
  
  output$dash3 <- renderPlot({
    req(datos3)
    ggplot(datos3, aes(x = Days.between.booking.and.arrival, y = Frec, size = Frec, color = Days.between.booking.and.arrival, group = Days.between.booking.and.arrival)) +
      geom_point() +
      ggtitle("Frequency of Days between booking and arrival") +
      theme(plot.title = element_text(size = 12),
            legend.position = "none")
  })
  
  output$dash4 <- renderPlot({
    req(datos4)
    ggplot(datos4, aes(x = week, y = Frec, color = reservation_status.hotel, group = reservation_status.hotel)) +
      geom_line(lwd = 1.0) +
      geom_point(size = 1.3) +
      ggtitle("Booking demand per week") +
      scale_color_manual(values = c("red", "gray", "blue1", "#217832", "gray", "gray")) +
      theme(plot.title = element_text(size = 12),
            legend.position = "bottom",
            legend.text = element_text(size = 8))
  })
  
  
  # ANALYSIS TAB PLOTS
  output$anal1 <- renderPlot({
    req(datos1)
    ggplot(datos1, aes(x = Month, y = Frec, color = reservation_status.hotel, group = reservation_status.hotel)) +
      geom_line(lwd = 1.0) +
      geom_point(size = 1.3) +
      scale_color_manual(values = c("gray", "gray", "blue1", "#217832", "gray", "gray")) +
      ggtitle("Number of bookings by reservation status and hotel") +
      scale_x_discrete(limits = c("Nov-14", "Dec-14", "Jan-15", "Feb-15", "Mar-15", "Apr-15", "May-15", "Jun-15", "Jul-15", "Aug-15", "Sep-15", "Oct-15", "Nov-15", "Dec-15", "Jan-16", "Feb-16", "Mar-16", "Apr-16", "May-16", "Jun-16", "Jul-16", "Aug-16", "Sep-16", "Oct-16", "Nov-16", "Dec-16", "Jan-17", "Feb-17", "Mar-17", "Apr-17", "May-17", "Jun-17", "Jul-17", "Aug-17", "Sep-17")) +
      theme(axis.text.x = element_text(angle = 45, hjust = 1, size = 7),
            plot.title = element_text(size = 10),
            legend.position = "bottom",
            legend.text = element_text(size = 7))
  })
  
  output$anal2 <- renderPlot({
    req(datos2)
    ggplot(datos2, aes(x = Day, y = Frec)) +
      geom_bar(stat = "identity", fill = "lightblue", colour = "black") +
      ggtitle("Days of stay in the hotel") +
      scale_x_discrete(limits = c("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday")) +
      scale_y_continuous(limit = c(0, 70000)) +
      theme(axis.text.x = element_text(angle = 45, hjust = 1, size = 8),
            plot.title = element_text(size = 10))
  })
  
  output$anal3 <- renderPlot({
    req(datos3)
    ggplot(datos3, aes(x = Days.between.booking.and.arrival, y = Frec, size = Frec, color = Days.between.booking.and.arrival, group = Days.between.booking.and.arrival)) +
      geom_point() +
      ggtitle("Frequency of Days between booking and arrival") +
      theme(plot.title = element_text(size = 10),
            legend.position = "none")
  })
  
  output$anal4 <- renderPlot({
    req(datos4)
    ggplot(datos4, aes(x = week, y = Frec, color = reservation_status.hotel, group = reservation_status.hotel)) +
      geom_line(lwd = 1.0) +
      geom_point(size = 1.3) +
      ggtitle("Booking demand per week") +
      scale_color_manual(values = c("red", "gray", "blue1", "#217832", "gray", "gray")) +
      theme(plot.title = element_text(size = 10),
            legend.position = "bottom",
            legend.text = element_text(size = 7))
  })
  
  # MAP TAB OUTPUT
  output$hotel_map <- renderLeaflet({
    leaflet() %>% 
      addTiles() %>% 
      setView(lng = -3.7038, lat = 40.4168, zoom = 4) %>%
      addMarkers(lng = -9.18, lat = 38.71, popup = "Lisbon (Ejemplo de Ubicación)")
  })
}


# --- EJECUTAR APLICACIÓN ---
shinyApp(ui, server)