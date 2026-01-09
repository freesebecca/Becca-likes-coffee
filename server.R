
server <- function(input, output, session) {
  
  output$map <- renderLeaflet({
    leaflet() %>%
      addProviderTiles("Esri.WorldTopoMap") %>%
      addProviderTiles("CartoDB.DarkMatter") %>%
      setView(lng = -93.30, lat = 44.96, zoom = 11) %>%
      addCircleMarkers(data = data, ~longitude, ~latitude,
                       popup = ~popup_text, color = ~pal(visited),
                       radius = 8, fillOpacity = 0.8, stroke = FALSE) %>%
      addLegend(pal = pal, 
                values = data$visited, 
                position = "bottomright",
                title = "Visited?") %>%
    htmlwidgets::onRender("
    function(el, x) {
      // Inject CSS into the head of the document
      var css = '.leaflet-popup-content-wrapper, .leaflet-popup-tip { background-color: #ffbec6 !important; }'; // Gold color example
      var style = document.createElement('style');
      style.type = 'text/css';
      style.appendChild(document.createTextNode(css));
      document.head.appendChild(style);
    }
  ")
  })
  
  output$interactive_plot <- renderPlotly({
    req(input$ratingItemPrimary, input$ratingItemSecondary)
    
    x_var <- input$ratingItemPrimary
    y_var <- input$ratingItemSecondary
    skip_good <- input$ratingItemGood
    
    if(y_var == "Nope!" & skip_good == FALSE | y_var == x_var & skip_good == FALSE){
      
      p <- ggplot(data[visited == "Yep!"], aes(x = Name, y = .data[[x_var]])) +
        geom_bar(stat = "identity", fill = "#da668a") + 
        coord_flip() + 
        theme_barbie() + 
        labs(x = "", y = "")
      
      ggplotly(p)
      
    } else if (skip_good == TRUE) {
      
      p <- ggplot(data_long, aes(x = Name, y = Score, fill = Measure)) +
        geom_bar(position = "dodge", stat = "identity") +
        labs(title = "", y = "", x = "") +
        theme_barbie() +
        theme(legend.position = "bottom") +
        coord_flip() +
        scale_fill_manual(values = c("#fb9062", "#f27776", "#b75e99", "#895b9f", "#5c6cba"))
      
      ggplotly(p) %>%
        layout(legend = list(
          orientation = 'h',
          x = 0.5,        
          y = -0.1,          
          xanchor = 'center' 
        ))
      
    } else {
      
      p <- ggplot(data[visited == "Yep!"], aes(x = .data[[x_var]], y = .data[[y_var]],
                                               label = Name)) +
        geom_point(fill = "#da668a") +
        geom_text(check_overlap = TRUE, vjust = 0, nudge_y = 0.5) + 
        theme_barbie() 
      # +
      #   scale_y_continuous(limits = c(0, 40), breaks = seq(0, 40, by = 5)) +
      #   scale_x_continuous(limits = c(0, 40), breaks = seq(0, 40, by = 5))
      
      ggplotly(p)
      
    }
    
  })
  
  output$shop_list <- DT::renderDT({
    datatable(data[, .(Name)], 
              selection = 'single', filter = "top", 
              options = list(pageLength = 12, sDom  = '<"top">lrt<"bottom">ip'),
              rownames = FALSE)
  })
  
  observeEvent(input$shop_list_rows_selected, {
    selected_row_index <- input$shop_list_rows_selected
    selected_id <- data$Name[selected_row_index]
    
    leafletProxy("map", session) %>%
      clearMarkers() %>% # Clear existing markers to remove previous highlight
      addCircleMarkers(data = data, ~longitude, ~latitude,
                       popup = ~popup_text, color = ~pal(visited),
                       radius = 8, fillOpacity = 0.8, stroke = FALSE) %>%
      addCircleMarkers(data = data[data$Name == selected_id, ], ~longitude, ~latitude,
                       layerId = ~Name, popup = ~popup_text, radius = 8,
                       color = "#a62675ff", fillOpacity = 1)
  })
  
}

