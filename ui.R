
ui <- dashboardPage(
  dashboardHeader(title = HTML("<b style='color: #f27776;'>Becca Likes Coffee!!</b>")),
  
  dashboardSidebar(
    sidebarMenu(
      menuItem("What is this?", tabName = "hi", icon = icon("face-smile")),
      menuItem("Map", tabName = "map", icon = icon("map")),
      menuItem("Ratings", tabName = "ratings", icon = icon("star")),
      menuItem("Add a Shop", tabName = "shop", icon = icon("mug-hot")),
      menuItem("Join me", tabName = "friend", icon = icon("calendar-days"))
  )),
  
  dashboardBody(
    
    shinyDashboardThemes(
      theme = "purple_gradient"
    ),
    
    tabItems(
      tabItem(tabName = "hi",
              column(width = 12,
                     box(title = "What the heck is this?",
                         width = 12,
                       status = "primary",
                       collapsible = TRUE,
                       solidHeader = TRUE,
                       p("I'm looking for my favorite coffee shop in the Twin Cities! This started as a way to find cozy places to work and spend time with myself, but has evolved into a way for me to stay connected with friends and meet new people."),
                       p("The boxes below describe what you'll find in each of the tabs at the left, and check out the Extras box for non coffee related fun!"),
                       p("Once you navigate to a different tab, go ahead and click those three horizontal bars to the right of the title to get the sidebar out of your way."))
              ),
              column(width = 12, 
                     box(title = "Map", width = 12, status = "primary",
                           collapsible = TRUE, collapsed = TRUE, solidHeader = TRUE,
                           "The map tab shows all the coffee shop recommendations I've been given, colored by whether or not I've vistied them yet. Click on a location to learn more and see a picture from my visit. The table to the right of the map shows a listed view of the coffee shops. Clicking on a row in the table highlights that coffee shop on the map in pink (cool, I know).")),
               column(width = 12,
                      box(title = "Ratings", width = 12,  status = "primary",
                           collapsible = TRUE, collapsed = TRUE, solidHeader = TRUE,
                           p("I'm rating each shop on four 1-10 scales (1 worse, 10 best): friendliness, drink taste, environment, and overall experience."),
                           p("Friendliness is how easy it would be to have a quick little conversation with a stranger."),
                           p("Drink taste is my satisfaction with my beverage choice, important to note that I will not necessarily order the same thing at each shop."),
                           p("Envorinment is the ease of getting seating and how comfortable I would be posting up here for a couple of hours."),
                             p("And experience is basically a rating of if I would go back or recommend this shop to a friend."),
                               p("Added together, the total score ranges from 0-40 and is the best indication of which shop is my front runner."))),
              column(width = 12, 
                     box(title = "Add a Shop", width = 12, status = "primary",
                           collapsible = TRUE, collapsed = TRUE, solidHeader = TRUE,
                           "If you have coffee shop recommendations, use the form here to let me know! There are no requirements for how close the shop needs to be to me, but it will take me longer to get to farther away ones (unless you plan to go with me). Thanks :)")),
              column(width = 12, box(title = "Join me", width = 12,  status = "primary",
                           collapsible = TRUE, collapsed = TRUE, solidHeader = TRUE,
                           "And if you wanna be friends and go to any of these places with me, tell me here. You'll probably get your picture on the map if you do!")),
              column(width = 12, 
                     box(width = 12, title = "Extras!",
                           status = "primary",
                           collapsible = TRUE, collapsed = TRUE, solidHeader = TRUE,
                           p("Just here for the", tags$a(href = "https://teamlocker.squadlocker.com/#/lockers/msp-starwhals", 
                                                         "Starwhal merch?"), "iykyk"),
                         p("Stop asking how I made this, find my code on",
                           tags$a(href = "https://github.com/freesebecca/Becca-likes-coffee", "GitHub"), "soon ;)")))
    ),
      tabItem(tabName = "map",
              h2("Where We're Going"),
              fluidRow(
                column(9, leafletOutput("map", width = "100%", height = 600)),
                column(3, DTOutput("shop_list", width = "100%", height = 600))
              )
      ),
      tabItem(tabName = "ratings",
              h2("Ratings and Rankings"),
              fluidRow(
                column(5,
                selectInput(
                inputId = "ratingItemPrimary",
                label = "Choose an option:",
                choices = c("Friendliness", "Drink Taste", "Environment", 
                            "Experience", "Total Score"),
                selected = "Friendliness"
              )),
              column(5,
              selectInput(
                inputId = "ratingItemSecondary",
                label = "Choose another option, if you want:",
                choices = c("Nope!", "Friendliness", "Drink Taste", "Environment", 
                            "Experience", "Total Score"),
                selected = "Nope!"
              )),
              column(2,
                     checkboxInput(
                       inputId = "ratingItemGood",
                       label = "Skip to the good part",
                       value = FALSE,
                     ))),
              fluidRow(
                column(12, plotlyOutput("interactive_plot", width = "100%", height = 500))
              )
      ),
      tabItem(tabName = "shop",
              h2("Have a coffee shop recommendation? TELL ME!!"),
              fluidRow(
                tags$iframe(src = "https://docs.google.com/forms/d/e/1FAIpQLSeBpOzMU7JrM6MSkfNrwRdx6aq_4o8tkk6bk_qcDTLYuIidSg/viewform?usp=dialog", 
                            width = "100%", height = "800px", frameborder = "0", marginheight = "0", marginwidth = "0")
              )
      ),
      tabItem(tabName = "friend",
              h2("Want to go to one of these with me? Let's gooooo!!!"),
              fluidRow(
                tags$iframe(src = "https://docs.google.com/forms/d/e/1FAIpQLSfnhukBP8roVM8XglmymGUcdcE1LfEAAqcdk4twaWsN8tyMJA/viewform?usp=dialog", 
                            width = "100%", height = "800px", frameborder = "0", marginheight = "0", marginwidth = "0")
              )
      )
    )
  )
)

