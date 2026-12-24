#' Conflicts between the vellum ecosystem and other packages
#'
#' `vellumverse_conflicts()` lists every function exported by a core
#' vellum-ecosystem package that is masked by, or masks, a function of the
#' same name attached elsewhere on the search path. It is the equivalent of
#' `tidyverse::tidyverse_conflicts()`, and is also reported automatically
#' when `vellumverse` is attached.
#'
#' Overlaps *within* the ecosystem (a vellumplot function masking a vellum
#' function of the same name that does something different) are by design:
#' they are summarised on a single line rather than listed as conflicts.
#' Identical re-exports are not reported at all. vellum's deprecated aliases
#' (`describe()`, `render()`, `spread()`, ...; see
#' [vellum-deprecated][vellum::vellum-deprecated]) stay exported for one
#' release so old code keeps working: a clash between one and another
#' ecosystem package is not reported, but one with a package outside the
#' ecosystem is, with the alias marked `(deprecated)` (for example
#' `vellum::spread (deprecated) masks tidyr`), since it still decides which
#' function a call reaches until vellum removes it.
#'
#' The report printed by `library(vellumverse)` counts a package that masks
#' more than five functions of another package on one line (for example
#' "vellumplot masks 150 functions from ggplot2"), so the conflicts that are
#' easy to miss stay visible. Printing `vellumverse_conflicts()` lists every
#' function.
#'
#' @return An S3 object of class `"vellumverse_conflicts"`, a named list with
#'   one entry per conflicted function: its `name`, the `pkgs` that export it
#'   (in search-path order), `family`, `TRUE` when every one of those
#'   packages belongs to the vellum ecosystem, and `deprecated`, the package
#'   among `pkgs` whose function is a deprecated vellum alias (empty when
#'   none is). Has a print method.
#' @export
#' @examples
#' vellumverse_conflicts()
vellumverse_conflicts <- function() {
  envs <- grep("^package:", search(), value = TRUE)
  envs <- purrr_set_names(envs)
  objs <- invert(lapply(envs, ls_env))

  conflicts <- purrr_keep(objs, function(x) length(x) > 1)

  pkgs <- paste0("package:", vellumverse_packages())
  conflict_funs <- purrr_keep(conflicts, function(pkgs_with) {
    any(pkgs_with %in% pkgs)
  })

  deprecated <- vellum_deprecated_aliases()
  conflict_funs <- lapply(
    names(conflict_funs),
    confirm_conflict,
    conflict_funs,
    deprecated = deprecated
  )
  conflict_funs <- purrr_compact(conflict_funs)

  structure(
    stats::setNames(
      conflict_funs,
      vapply(conflict_funs, function(x) x$name, character(1))
    ),
    class = "vellumverse_conflicts"
  )
}

vellumverse_conflict_message <- function(x, collapse = FALSE) {
  if (length(x) == 0) {
    return(NULL)
  }

  family <- vapply(x, function(conflict) isTRUE(conflict$family), logical(1))
  external <- x[!family]

  lines <- NULL
  if (length(external)) {
    header <- cli::rule(
      left = cli::style_bold("Conflicts"),
      right = "vellumverse_conflicts()",
      width = banner_width()
    )

    summary <- NULL
    if (collapse) {
      collapsed <- collapse_conflicts(external)
      external <- collapsed$rest
      summary <- collapsed$summary
    }

    lines <- c(header, summary, conflict_lines(external))
  }

  c(lines, family_conflict_line(x[family]))
}

# A package masked wholesale (vellumplot masking ggplot2's scales, guides and
# coords) would bury the one clash that matters under a line per function, so
# the startup banner counts such pairs instead. A pair is collapsed when the
# winning package masks more than this many functions of the same package.
collapse_threshold <- 5L

collapse_conflicts <- function(x) {
  pairs <- do.call(
    rbind,
    lapply(x, function(conflict) {
      data.frame(
        winner = conflict$pkgs[[1]],
        masked = conflict$pkgs[-1],
        stringsAsFactors = FALSE
      )
    })
  )
  counts <- table(paste(pairs$winner, pairs$masked, sep = " "))
  big <- names(counts)[counts > collapse_threshold]
  if (length(big) == 0) {
    return(list(summary = NULL, rest = x))
  }

  big_pairs <- strsplit(big, " ", fixed = TRUE)
  summary <- vapply(
    seq_along(big),
    function(i) {
      paste0(
        cli::col_red(cli::symbol$cross),
        " ",
        cli::col_blue(big_pairs[[i]][[1]]),
        " masks ",
        counts[[big[[i]]]],
        " functions from ",
        cli::col_blue(big_pairs[[i]][[2]]),
        "; see vellumverse_conflicts()"
      )
    },
    character(1)
  )

  # Drop the collapsed packages from each remaining conflict, and the conflict
  # itself once nothing is left that it masks.
  rest <- lapply(x, function(conflict) {
    winner <- conflict$pkgs[[1]]
    masked <- conflict$pkgs[-1]
    keep <- !paste(winner, masked, sep = " ") %in% big
    if (!any(keep)) {
      return(NULL)
    }
    conflict$pkgs <- c(winner, masked[keep])
    conflict
  })

  list(summary = summary, rest = purrr_compact(rest))
}

conflict_lines <- function(x) {
  if (length(x) == 0) {
    return(NULL)
  }
  pkgs <- lapply(x, function(conflict) conflict$pkgs)
  others <- lapply(pkgs, function(p) p[-1])
  winner <- vapply(pkgs, function(p) p[[1]], character(1))
  # A deprecated vellum alias says so, wherever it stands in the clash.
  dep <- lapply(x, function(conflict) as.character(conflict$deprecated))
  tag <- " (deprecated)"
  funs <- vapply(x, function(conflict) conflict$name, character(1))
  funs <- format(paste0(
    funs,
    ifelse(mapply(`%in%`, winner, dep), tag, "")
  ))
  pkg_names <- vapply(
    seq_along(others),
    function(i) {
      p <- others[[i]]
      paste0(
        cli::col_blue(p),
        ifelse(p %in% dep[[i]], tag, ""),
        collapse = ", "
      )
    },
    character(1)
  )

  paste0(
    cli::col_red(cli::symbol$cross),
    " ",
    cli::col_blue(winner),
    "::",
    funs,
    " masks ",
    pkg_names
  )
}

# A note summarising the overlaps inside the ecosystem (a vellumplot function
# masking a different vellum function of the same name), which are by design
# and not worth a line each.
family_conflict_line <- function(x) {
  if (length(x) == 0) {
    return(NULL)
  }
  winners <- vapply(x, function(conflict) conflict$pkgs[[1]], character(1))
  masked <- unique(unlist(lapply(x, function(conflict) conflict$pkgs[-1])))
  funs <- paste0(
    cli::col_blue(winners),
    "::",
    vapply(x, function(conflict) conflict$name, character(1)),
    "()"
  )
  line <- paste0(
    cli::col_cyan(cli::symbol$info),
    " ",
    "Within the family, ",
    paste(funs, collapse = ", "),
    " mask",
    if (length(x) == 1) "s" else "",
    " ",
    paste(cli::col_blue(masked), collapse = ", "),
    "'s version",
    if (length(x) == 1) "" else "s",
    " (by design)."
  )
  # Wrapped, indented under the text after the symbol, to fit the banner.
  cli::ansi_strwrap(line, width = banner_width(), exdent = 2)
}

confirm_conflict <- function(name, conflicts, deprecated = character()) {
  pkgs <- conflicts[[name]]

  # Only interested in functions
  objs <- lapply(pkgs, function(pkg) get(name, pos = pkg))
  keep <- vapply(objs, is.function, logical(1))
  pkgs <- gsub("^package:", "", pkgs[keep])
  objs <- objs[keep]
  if (length(objs) <= 1) {
    return(NULL)
  }

  # And only when they are actually different functions
  if (length(unique(objs)) == 1) {
    return(NULL)
  }

  # A deprecated vellum alias, attached from vellum or re-exported by a
  # sibling, clashes with nothing inside the ecosystem that matters: it goes
  # in the next release. It still decides which function a call reaches when
  # it meets another package's function of the same name, so that clash is
  # reported, with the alias marked as deprecated.
  is_alias <- logical(length(objs))
  if (name %in% deprecated) {
    alias <- getExportedValue("vellum", name)
    is_alias <- vapply(objs, identical, logical(1), alias)
  }
  if (any(is_alias)) {
    if (all(pkgs[!is_alias] %in% vellumverse_packages())) {
      return(NULL)
    }
    # Copies of the alias are one function: keep the first a call reaches.
    first <- which(is_alias)[[1]]
    drop <- is_alias & seq_along(pkgs) != first
    pkgs <- pkgs[!drop]
    deprecated_pkg <- pkgs[[match(first, which(!drop))]]
  } else {
    deprecated_pkg <- character()
  }

  list(
    name = name,
    pkgs = pkgs,
    family = all(pkgs %in% vellumverse_packages()),
    deprecated = deprecated_pkg
  )
}

#' @export
print.vellumverse_conflicts <- function(x, ...) {
  msg <- vellumverse_conflict_message(x)
  if (is.null(msg)) {
    cli::cli_inform("{cli::col_green(cli::symbol$tick)} No conflicts.")
  } else {
    cli::cat_line(msg)
  }
  invisible(x)
}

# The names of vellum's deprecated aliases: the aliases of its
# `vellum-deprecated` help topic, read from the installed help index. Reading
# them from vellum keeps the list in step with each vellum release, and the
# help index is there whether or not vellum still has aliases (none once they
# are removed).
vellum_deprecated_aliases <- function() {
  path <- system.file("help", "aliases.rds", package = "vellum")
  if (!nzchar(path)) {
    return(character())
  }
  aliases <- tryCatch(readRDS(path), error = function(e) character())
  topics <- names(aliases)[aliases == "vellum-deprecated"]
  intersect(topics, getNamespaceExports("vellum"))
}

ls_env <- function(env) {
  ls(pos = env)
}
