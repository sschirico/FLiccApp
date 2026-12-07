# Loading data: uploaded length-frequency and life-history files, species choice,
# and "Start over". The app holds no built-in data: example files are copied from
# the templates folder (see fliccapp_templates()).

data_server <- function(input, output, session, rv, r) {

  lh_ids <- c("lh_linf", "lh_k", "lh_M", "lh_L50", "lh_a", "lh_b")

  # Put the data-dependent settings back to their starting values.
  # Life-history values are kept: they come from their own file or are typed in.
  reset_settings <- function() {
    updateRadioButtons(session, "mm", selected = "constant")
    updateSelectInput(session, "obs", selected = "dm")
    updateSelectInput(session, "dm_theta", selected = "saturating")
    updateSelectInput(session, "pop", selected = "gtg")
    updateNumericInput(session, "cvl", value = 0.1)
    updateNumericInput(session, "sigmaF", value = 0.3)
    updateSelectInput(session, "units", selected = "weight")
    updateNumericInput(session, "target", value = 40)
    updateTextInput(session, "run_name", value = "")
    rv$runs <- list()
    rv$cur <- 0
    rv$explored <- FALSE
    rv$ess_applied <- NULL
    rv$trim <- NULL
    rv$miss <- NULL
    rv$tests <- list()
    rv$ens <- NULL
    rv$fleet <- NULL
    rv$extra <- NULL
    rv$loaded_run <- NULL
    for (i in 1:10) updateNumericInput(session, paste0("ess_", i), value = 500)
    updateNumericInput(session, "Lmin", value = NA)
    updateNumericInput(session, "Lmax", value = NA)
  }

  # Species chosen in the selector (NULL until one is chosen)
  chosen_species <- function() {
    s <- input$species
    if (is.null(s) || !nzchar(s)) NULL else s
  }

  # Load the length-frequency file. A file with several species waits for a choice.
  load_lfd <- function(notify = TRUE) {
    path <- rv$lfd_path
    if (is.null(path)) return(invisible())
    sp <- rv$sp_lfd
    pick <- NULL
    if (length(sp) > 1) {
      pick <- chosen_species()
      if (is.null(pick) || !(pick %in% sp)) {
        rv$long <- NULL
        rv$source <- "none"
        return(invisible())
      }
    }
    res <- read_upload(path, pick)
    if (!res$ok) {
      rv$long <- NULL
      rv$source <- "none"
      showNotification(res$msg, type = "error", duration = 12)
      return(invisible())
    }
    rv$long <- res$df
    if (notify && length(res$notes))
      showNotification(paste(res$notes, collapse = "\n"), type = "message", duration = 20)
    rv$source <- "upload"
    rv$file_name <- rv$lfd_name
    reset_settings()
  }

  # Load the life-history file into the six boxes. They can be edited afterwards.
  load_lh <- function(notify = TRUE) {
    path <- rv$lh_path
    if (is.null(path)) return(invisible())
    sp <- rv$sp_lh
    pick <- NULL
    if (length(sp) > 1) {
      pick <- chosen_species()
      if (is.null(pick) || !(pick %in% sp)) return(invisible())
    }
    res <- read_lh_upload(path, pick)
    if (!res$ok) {
      showNotification(res$msg, type = "error", duration = 12)
      return(invisible())
    }
    for (i in 1:6) updateNumericInput(session, lh_ids[i], value = unname(res$values[i]))
    rv$lh_loaded <- rv$lh_name
    msg <- c(paste0("Life-history values loaded from ", rv$lh_name, ". You can still change any value."),
             res$notes)
    if (notify) showNotification(paste(msg, collapse = "\n"), type = "message", duration = 20)
  }

  observeEvent(input$file, {
    rv$lfd_path <- input$file$datapath
    rv$lfd_name <- input$file$name
    rv$sp_lfd <- file_species(rv$lfd_path)
    load_lfd()
  })

  observeEvent(input$lh_file, {
    rv$lh_path <- input$lh_file$datapath
    rv$lh_name <- input$lh_file$name
    rv$sp_lh <- file_species(rv$lh_path)
    load_lh()
  })

  # Choosing (or changing) the species loads both files again for that species
  observeEvent(input$species, {
    if (is.null(chosen_species())) return()
    load_lfd(notify = FALSE)
    load_lh(notify = FALSE)
  }, ignoreInit = TRUE)

  # The selector appears when a file holds more than one species
  output$species_ui <- renderUI({
    pool <- sort(unique(c(if (length(rv$sp_lfd) > 1) rv$sp_lfd,
                          if (length(rv$sp_lh) > 1) rv$sp_lh)))
    if (!length(pool)) return(NULL)
    sel <- isolate(input$species)
    div(class = "infobox",
        tags$strong("More than one species in the file. "),
        "Choose the species to use: only its data are loaded.",
        selectInput("species", NULL, choices = c("Choose a species" = "", pool),
                    selected = if (!is.null(sel) && sel %in% pool) sel else "", width = "300px"))
  })

  # Start over goes back to how the app opens: no data loaded
  observeEvent(input$start_over, {
    rv$long <- NULL
    rv$source <- "none"
    rv$file_name <- ""
    rv$lfd_path <- NULL
    rv$lfd_name <- NULL
    rv$sp_lfd <- NULL
    rv$lh_path <- NULL
    rv$lh_name <- NULL
    rv$sp_lh <- NULL
    rv$lh_loaded <- NULL
    for (id in lh_ids) updateNumericInput(session, id, value = NA)
    reset_settings()
  })

  # Templates and example files (also copied by fliccapp_templates())
  template_file <- function(name) {
    f <- c(file.path("templates", name), system.file("app", "templates", name, package = "FLiccApp"))
    f[nzchar(f) & file.exists(f)][1]
  }
  dl_files <- list(
    dl_template     = "FLicc_lfd_template.csv",
    dl_lh_template  = "FLicc_lhpar_template.csv",
    dl_example      = "FLOSS_example_lfd.csv",
    dl_example_m    = "FLOSS_example_lfd_multispecies.csv",
    dl_lh_example   = "FLOSS_example_lhpar.csv",
    dl_lh_example_m = "FLOSS_example_lhpars_multispecies.csv")
  for (id in names(dl_files)) local({
    i <- id; name <- dl_files[[id]]
    output[[i]] <- downloadHandler(filename = name, content = function(file) file.copy(template_file(name), file))
  })

  # Example buttons appear only when the example file is in the templates folder
  example_button <- function(id, label) {
    if (is.na(template_file(dl_files[[id]]))) NULL else downloadButton(id, label, class = "btn-sm")
  }
  output$dl_example_ui <- renderUI(tagList(
    example_button("dl_example", "Example: one species (FLOSS)"),
    example_button("dl_example_m", "Example: four species (FLOSS)")))
  output$dl_lh_example_ui <- renderUI(tagList(
    example_button("dl_lh_example", "Example: one species (FLOSS)"),
    example_button("dl_lh_example_m", "Example: four species (FLOSS)")))

  output$data_label <- renderText({
    paste("Using:", switch(rv$source, upload = rv$file_name, "no data"))
  })

  output$lh_label <- renderText({
    if (is.null(rv$lh_loaded)) "" else paste("Life-history values loaded from:", rv$lh_loaded)
  })

  output$data_preview <- renderUI({
    req(rv$long)
    div(class = "infobox", tags$strong("Preview. "), preview_text(rv$long))
  })
}
