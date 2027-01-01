vellumverse_attach_message <- function(to_load) {
  if (length(to_load) == 0) {
    return(NULL)
  }

  header <- cli::rule(
    left = cli::style_bold("Attaching packages"),
    right = paste0("vellumverse ", package_version_string("vellumverse")),
    width = banner_width()
  )

  # Pad the names over the whole vector so every version starts at the same
  # offset within its cell.
  names <- format(to_load)
  versions <- vapply(
    seq_along(to_load),
    function(i) {
      paste0(
        cli::col_green(cli::symbol$tick),
        " ",
        cli::col_blue(names[[i]]),
        " ",
        cli::ansi_align(package_version_string(to_load[[i]]), width = 12)
      )
    },
    character(1)
  )

  # Lay the package/version cells out in as many columns as the console is wide.
  packages <- to_columns(versions)

  c(header, packages)
}

package_version_string <- function(pkg) {
  version <- utils::packageVersion(pkg)
  if (length(unclass(version)[[1]]) > 3) {
    cli::col_red(as.character(version))
  } else {
    cli::col_silver(as.character(version))
  }
}

# A line exactly as wide as the console wraps in some consoles (RStudio, and
# terminals that move to the next line after the last column), leaving a stray
# fragment of the rule on its own line, so the banner stays two columns short.
banner_width <- function() {
  max(20L, cli::console_width() - 2L)
}

# Pack the pre-formatted, ANSI-styled cells into a small grid that fits the
# current console width (falling back to a single column when narrow).
to_columns <- function(cells) {
  n <- length(cells)
  cell_width <- max(cli::ansi_nchar(cells)) + 2L
  width <- banner_width()
  ncol <- max(1L, min(n, width %/% cell_width))
  nrow <- ceiling(n / ncol)

  cells <- c(cells, rep("", nrow * ncol - n))
  cells <- matrix(cells, nrow = nrow, byrow = TRUE)

  apply(cells, 1, function(row) {
    paste0(cli::ansi_align(row, width = cell_width), collapse = "")
  })
}
