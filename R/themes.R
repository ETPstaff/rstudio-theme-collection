# ---------------------------------------------------------------------------
# Public API
# ---------------------------------------------------------------------------

#' List the themes bundled with this package
#'
#' Every `*.dcf` file in `inst/palettes/` is one theme. The theme id is the
#' file name without the extension.
#'
#' @return A character vector of theme ids.
#' @export
#' @examples
#' list_themes()
list_themes <- function() {
  files <- list.files(palette_dir(), pattern = "\\.dcf$")
  sub("\\.dcf$", "", files)
}

#' Install themes into RStudio
#'
#' Renders each palette into an `.rstheme` file and registers it with
#' RStudio. Installing again overwrites the previous version, so you can
#' re-run this after changing a palette.
#'
#' @param themes Theme ids (see [list_themes()]) or paths to your own
#'   palette `.dcf` files. Defaults to all bundled themes.
#' @param apply Optional theme id or palette path to apply after installing.
#' @return The RStudio names of the installed themes, invisibly.
#' @export
#' @examples
#' \dontrun{
#' install_themes()
#' install_themes(apply = "doom-one")
#' }
install_themes <- function(themes = list_themes(), apply = NULL) {
  check_rstudio()
  installed <- character()
  for (theme in themes) {
    pal <- read_palette(theme)
    path <- write_theme(theme)
    tryCatch(
      rstudioapi::addTheme(path, apply = FALSE, force = TRUE),
      error = function(e) {
        stop(
          "Could not install '", pal$name, "': ", conditionMessage(e), "\n",
          "If this theme is currently active, switch to another theme first, ",
          "e.g. rstudioapi::applyTheme(\"Textmate (default)\").",
          call. = FALSE
        )
      }
    )
    message("Installed: ", pal$name)
    installed <- c(installed, pal$name)
  }
  if (!is.null(apply)) {
    use_theme(apply, install = FALSE)
  }
  invisible(installed)
}

#' Apply a theme in RStudio
#'
#' @param theme A theme id (see [list_themes()]) or a path to your own
#'   palette `.dcf` file.
#' @param install Install (or re-install) the theme before applying it.
#' @return The RStudio name of the applied theme, invisibly.
#' @export
#' @examples
#' \dontrun{
#' use_theme("doom-one")
#' use_theme("modus-operandi-tinted")
#' use_theme("~/my-palette.dcf")
#' }
use_theme <- function(theme, install = TRUE) {
  check_rstudio()
  pal <- read_palette(theme)
  if (install) {
    # RStudio will not overwrite the active theme, so step off it briefly.
    if (identical(current_theme(), pal$name)) {
      rstudioapi::applyTheme(fallback_theme(pal$is_dark))
    }
    install_themes(theme)
  }
  rstudioapi::applyTheme(pal$name)
  message("Applied: ", pal$name)
  invisible(pal$name)
}

#' Remove themes from RStudio
#'
#' RStudio refuses to remove the theme that is currently active; such
#' themes are skipped with a message.
#'
#' @inheritParams install_themes
#' @return The RStudio names of the removed themes, invisibly.
#' @export
remove_themes <- function(themes = list_themes()) {
  check_rstudio()
  installed <- vapply(rstudioapi::getThemes(), function(x) x$name, "")
  active <- current_theme()
  removed <- character()
  for (theme in themes) {
    name <- read_palette(theme)$name
    if (!name %in% installed) next
    if (identical(name, active)) {
      message("Skipped (currently active): ", name)
      next
    }
    rstudioapi::removeTheme(name)
    message("Removed: ", name)
    removed <- c(removed, name)
  }
  invisible(removed)
}

#' Write a theme to an `.rstheme` file
#'
#' Useful for inspecting the generated CSS, or for installing a theme by
#' hand via *Tools > Global Options > Appearance > Add...*.
#'
#' @inheritParams use_theme
#' @param path Output file. Defaults to a file in [tempdir()].
#' @return The output path, invisibly.
#' @export
#' @examples
#' path <- write_theme("doom-one")
#' head(readLines(path))
write_theme <- function(theme, path = NULL) {
  pal <- read_palette(theme)
  if (is.null(path)) {
    path <- file.path(tempdir(), paste0(theme_id(theme), ".rstheme"))
  }
  writeLines(render_theme(pal), path, useBytes = TRUE)
  invisible(path)
}

# ---------------------------------------------------------------------------
# Internals
# ---------------------------------------------------------------------------

# RStudio UI fields and the editor field each one defaults to.
ui_defaults <- c(
  ui_background       = "gutter_bg",
  ui_border           = "gutter_bg",
  ui_tab_bg           = "gutter_bg",
  ui_tab_fg           = "gutter_fg",
  ui_tab_hover_bg     = "active_line",
  ui_tab_active_bg    = "background",
  ui_tab_active_fg    = "foreground",
  ui_toolbar_bg       = "background",
  ui_toolbar_fg       = "foreground",
  ui_search_bg        = "gutter_bg",
  ui_progress         = "cursor",
  ui_menu_bg          = "background",
  ui_menu_fg          = "foreground",
  ui_menu_selected_bg = "selection",
  ui_menu_selected_fg = "foreground",
  ui_menu_border      = "print_margin",
  ui_scrollbar_track  = "background",
  ui_scrollbar_thumb  = "selection"
)

palette_dir <- function() {
  system.file("palettes", package = "rsthemecollection", mustWork = TRUE)
}

template_path <- function() {
  system.file("templates", "template.rstheme",
              package = "rsthemecollection", mustWork = TRUE)
}

theme_id <- function(theme) {
  sub("\\.dcf$", "", basename(theme))
}

# Accepts a bundled theme id or a path to a .dcf file; returns a named list.
read_palette <- function(theme) {
  if (!is.character(theme) || length(theme) != 1) {
    stop("`theme` must be a single string.", call. = FALSE)
  }
  path <- if (file.exists(theme)) {
    theme
  } else {
    file.path(palette_dir(), paste0(theme, ".dcf"))
  }
  if (!file.exists(path)) {
    stop("Unknown theme '", theme, "'. Available: ",
         paste(list_themes(), collapse = ", "), call. = FALSE)
  }
  fields <- read.dcf(path)
  if (nrow(fields) != 1) {
    stop("Palette file must contain exactly one record: ", path, call. = FALSE)
  }
  pal <- as.list(fields[1, ])
  for (key in c("name", "is_dark")) {
    if (is.null(pal[[key]]) || is.na(pal[[key]])) {
      stop("Palette is missing the '", key, "' field: ", path, call. = FALSE)
    }
  }
  # Optional UI fields fall back to an editor colour when not given
  for (key in names(ui_defaults)) {
    if (is.null(pal[[key]]) || is.na(pal[[key]])) {
      pal[[key]] <- pal[[ui_defaults[[key]]]]
    }
  }
  pal$is_dark <- toupper(pal$is_dark)
  if (!pal$is_dark %in% c("TRUE", "FALSE")) {
    stop("'is_dark' must be TRUE or FALSE: ", path, call. = FALSE)
  }
  pal
}

# Fills every {{key}} in the template with the palette value.
render_theme <- function(palette) {
  css <- paste(readLines(template_path(), warn = FALSE), collapse = "\n")
  for (key in names(palette)) {
    css <- gsub(paste0("{{", key, "}}"), palette[[key]], css, fixed = TRUE)
  }
  missing <- regmatches(css, gregexpr("\\{\\{[A-Za-z0-9_]+\\}\\}", css))[[1]]
  if (length(missing)) {
    stop("Palette '", palette$name, "' is missing: ",
         paste(unique(missing), collapse = ", "), call. = FALSE)
  }
  css
}

current_theme <- function() {
  info <- tryCatch(rstudioapi::getThemeInfo(), error = function(e) NULL)
  if (is.null(info)) NA_character_ else info$editor
}

fallback_theme <- function(is_dark) {
  if (identical(is_dark, "TRUE")) "Tomorrow Night" else "Textmate (default)"
}

check_rstudio <- function() {
  if (!rstudioapi::isAvailable("1.2")) {
    stop("This function must be run inside RStudio 1.2 or later.",
         call. = FALSE)
  }
}
