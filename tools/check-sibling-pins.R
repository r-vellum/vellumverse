# Report version floors on vellum packages that lag behind the latest release.
#
# CI installs each vellum package's siblings from their `main` branches, so a
# floor such as `vellum (>= 0.14.0)` is never tested: a user can pair the
# package with an old sibling it no longer works with. Run this when
# releasing, and raise any floor it lists that the code needs.
#
# Usage, from anywhere (needs git and internet access):
#
#   Rscript tools/check-sibling-pins.R
#       checks DESCRIPTION on `main` of every r-vellum package
#   Rscript tools/check-sibling-pins.R path/to/DESCRIPTION vellumplot ...
#       checks local DESCRIPTION files, and `main` of the packages named
#
# The latest release of each package is its highest `vX.Y.Z` tag on GitHub.
# Exits with status 1 when a floor is behind, so it can gate a script, and
# with status 2 when the check itself fails (no network, a missing file).

status <- tryCatch(
  local({
    packages <- c("vellum", "vellumplot", "vellumwidget", "vellumverse")
    repo <- function(pkg) sprintf("https://github.com/r-vellum/%s", pkg)

    latest_release <- function(pkg) {
      refs <- system2("git", c("ls-remote", "--tags", repo(pkg)), stdout = TRUE)
      tags <- sub(
        ".*refs/tags/v",
        "",
        grep("refs/tags/v[0-9]", refs, value = TRUE)
      )
      tags <- unique(sub("\\^\\{\\}$", "", tags))
      tags <- tags[grepl("^[0-9]+(\\.[0-9]+)*$", tags)]
      if (!length(tags)) {
        return(NA_character_)
      }
      as.character(max(package_version(tags)))
    }

    # A package name is read from `main` on GitHub, anything else as a local
    # DESCRIPTION file. Testing the name first keeps a clone of the same name in
    # the working directory from being mistaken for a file.
    read_description <- function(src) {
      if (src %in% packages) {
        return(read.dcf(url(sprintf(
          "https://raw.githubusercontent.com/r-vellum/%s/main/DESCRIPTION",
          src
        ))))
      }
      if (!file_test("-f", src)) {
        stop(sprintf("no DESCRIPTION file at '%s'.", src), call. = FALSE)
      }
      read.dcf(src)
    }

    # The `pkg (>= x)` floors on vellum packages in a DESCRIPTION, as a data
    # frame of dependency, field and floor.
    floors <- function(desc) {
      fields <- intersect(
        c("Depends", "Imports", "LinkingTo", "Suggests"),
        colnames(desc)
      )
      rows <- lapply(fields, function(field) {
        deps <- trimws(strsplit(desc[1, field], ",")[[1]])
        m <- regmatches(
          deps,
          regexec("^([A-Za-z0-9.]+)\\s*\\(\\s*>=\\s*([0-9.-]+)\\s*\\)$", deps)
        )
        m <- Filter(function(x) length(x) == 3 && x[[2]] %in% packages, m)
        if (!length(m)) {
          return(NULL)
        }
        data.frame(
          dependency = vapply(m, `[[`, "", 2),
          field = field,
          floor = vapply(m, `[[`, "", 3)
        )
      })
      do.call(rbind, rows)
    }

    args <- commandArgs(trailingOnly = TRUE)
    sources <- if (length(args)) args else packages

    releases <- vapply(packages, latest_release, "")
    message(
      "Latest releases: ",
      paste0(names(releases), " ", releases, collapse = ", ")
    )

    behind <- 0L
    for (src in sources) {
      desc <- read_description(src)
      pins <- floors(desc)
      if (is.null(pins)) {
        next
      }
      pins$release <- releases[pins$dependency]
      lag <- !is.na(pins$release) &
        package_version(pins$floor) < package_version(pins$release)
      for (i in which(lag)) {
        message(sprintf(
          "%s: %s %s (>= %s) is behind the release %s",
          desc[1, "Package"],
          pins$field[i],
          pins$dependency[i],
          pins$floor[i],
          pins$release[i]
        ))
      }
      behind <- behind + sum(lag)
    }

    if (behind == 0L) {
      message("Every floor on a vellum package is at its latest release.")
      0L
    } else {
      1L
    }
  }),
  error = function(e) {
    message("Error: ", conditionMessage(e))
    2L
  }
)
quit(status = status)
