test_that("vellumverse_packages() lists the core and (optionally) itself", {
  expect_setequal(
    vellumverse_packages(include_self = FALSE),
    c("vellum", "vellumplot", "vellumwidget")
  )
  expect_true("vellumverse" %in% vellumverse_packages())
  expect_false("vellumverse" %in% vellumverse_packages(include_self = FALSE))
})

test_that("the attach message names the packages being loaded", {
  msg <- cli::ansi_strip(vellumverse_attach_message(c("vellum", "vellumplot")))
  expect_match(msg[[1]], "Attaching packages")
  expect_true(any(grepl("vellum", msg)))
  expect_true(any(grepl("vellumplot", msg)))
})

test_that("the attach message starts every version at the same offset", {
  local_reproducible_output(width = 200)
  pkgs <- c("vellum", "vellumplot", "vellumwidget")
  msg <- cli::ansi_strip(vellumverse_attach_message(pkgs))
  cells <- unlist(strsplit(msg[-1], cli::symbol$tick, fixed = TRUE))
  cells <- cells[nzchar(trimws(cells))]
  expect_length(cells, 3L)
  offsets <- vapply(
    cells,
    function(cell) regexpr("[0-9]", cell)[[1]],
    integer(1)
  )
  expect_length(unique(offsets), 1L)
})

test_that("nothing to attach yields no message", {
  expect_null(vellumverse_attach_message(character()))
})

test_that("vellumverse_conflicts() returns a printable conflicts object", {
  x <- vellumverse_conflicts()
  expect_s3_class(x, "vellumverse_conflicts")
  # a conflict list on the console, or "No conflicts." as a message
  msgs <- character()
  out <- capture.output(msgs <- testthat::capture_messages(print(x)))
  expect_gt(length(c(out, msgs)), 0L)
})

test_that("vellumverse.quiet silences the banner but still attaches the core", {
  attached <- character()
  local_mocked_bindings(
    core_unloaded = function() setdiff(c("vellum", "vellumplot"), attached),
    same_library = function(pkg) attached <<- c(attached, pkg)
  )
  withr::local_options(vellumverse.quiet = TRUE)

  expect_silent(.onAttach(NULL, "vellumverse"))
  expect_setequal(attached, c("vellum", "vellumplot"))
})

test_that("without vellumverse.quiet the banner names the packages", {
  attached <- character()
  local_mocked_bindings(
    core_unloaded = function() setdiff("vellum", attached),
    same_library = function(pkg) attached <<- c(attached, pkg),
    vellumverse_conflicts = function() {
      structure(list(), class = "vellumverse_conflicts")
    },
    vellumverse_conflict_message = function(x, ...) NULL,
    # expect_message() widens cli's console to integer.max, which a rule
    # cannot render; the banner's own layout is tested above.
    vellumverse_attach_message = function(to_load) "Attaching packages"
  )
  withr::local_options(vellumverse.quiet = NULL)

  expect_message(.onAttach(NULL, "vellumverse"), "Attaching packages")
  expect_equal(attached, "vellum")
})

.fake_conflicts <- function(...) {
  x <- list(...)
  structure(
    stats::setNames(x, vapply(x, function(c) c$name, character(1))),
    class = "vellumverse_conflicts"
  )
}

test_that("conflicts inside the family are summarised on one line", {
  local_reproducible_output(width = 200)
  x <- .fake_conflicts(
    list(name = "pdf_pages", pkgs = c("vellumplot", "vellum"), family = TRUE),
    list(name = "render_all", pkgs = c("vellumplot", "vellum"), family = TRUE)
  )
  msg <- cli::ansi_strip(vellumverse_conflict_message(x))
  expect_length(msg, 1L)
  expect_match(msg, "Within the family")
  expect_match(
    msg,
    "vellumplot::pdf_pages(), vellumplot::render_all()",
    fixed = TRUE
  )
  expect_match(msg, "mask vellum's versions (by design)", fixed = TRUE)
  expect_false(any(grepl("Conflicts", msg)))
})

test_that("a single family overlap reads in the singular", {
  local_reproducible_output(width = 200)
  x <- .fake_conflicts(
    list(name = "pdf_pages", pkgs = c("vellumplot", "vellum"), family = TRUE)
  )
  msg <- cli::ansi_strip(vellumverse_conflict_message(x))
  expect_match(msg, "masks vellum's version (by design)", fixed = TRUE)
})

test_that("conflicts with other packages are still listed one per line", {
  local_reproducible_output(width = 200)
  x <- .fake_conflicts(
    list(name = "filter", pkgs = c("vellumplot", "stats"), family = FALSE),
    list(name = "pdf_pages", pkgs = c("vellumplot", "vellum"), family = TRUE)
  )
  msg <- cli::ansi_strip(vellumverse_conflict_message(x))
  expect_match(msg[[1]], "Conflicts")
  expect_true(any(grepl("vellumplot::filter masks stats", msg, fixed = TRUE)))
  expect_false(any(grepl("pdf_pages masks", msg, fixed = TRUE)))
  expect_match(msg[[length(msg)]], "Within the family")
})

test_that("vellumverse_conflicts() flags family-only conflicts", {
  x <- vellumverse_conflicts()
  for (conflict in x) {
    expect_identical(
      conflict$family,
      all(conflict$pkgs %in% vellumverse_packages())
    )
  }
})

.many_masks <- function(n) {
  lapply(seq_len(n), function(i) {
    list(
      name = sprintf("scale_thing_%02d", i),
      pkgs = c("vellumplot", "ggplot2"),
      family = FALSE
    )
  })
}

test_that("the startup report counts a package masked wholesale on one line", {
  local_reproducible_output(width = 80)
  x <- do.call(
    .fake_conflicts,
    c(
      .many_masks(7),
      list(
        list(name = "spread", pkgs = c("vellumplot", "tidyr"), family = FALSE),
        list(
          name = "pdf_pages",
          pkgs = c("vellumplot", "vellum"),
          family = TRUE
        )
      )
    )
  )
  msg <- vellumverse_conflict_message(x, collapse = TRUE)
  expect_snapshot(cli::cat_line(msg))
  expect_length(grep("masks", cli::ansi_strip(msg), value = TRUE), 3L)
})

test_that("a package masking five functions or fewer keeps a line each", {
  x <- do.call(.fake_conflicts, .many_masks(5))
  msg <- cli::ansi_strip(vellumverse_conflict_message(x, collapse = TRUE))
  expect_length(msg, 6L)
  expect_false(any(grepl("masks 5 functions", msg, fixed = TRUE)))
})

test_that("a conflict keeps the packages that were not collapsed", {
  x <- do.call(
    .fake_conflicts,
    c(
      .many_masks(6),
      list(list(
        name = "filter",
        pkgs = c("vellumplot", "ggplot2", "stats"),
        family = FALSE
      ))
    )
  )
  msg <- cli::ansi_strip(vellumverse_conflict_message(x, collapse = TRUE))
  expect_match(
    msg[[2]],
    "vellumplot masks 7 functions from ggplot2",
    fixed = TRUE
  )
  expect_true(any(grepl("vellumplot::filter masks stats$", msg)))
})

test_that("printing vellumverse_conflicts() lists every masked function", {
  local_reproducible_output(width = 80)
  x <- do.call(.fake_conflicts, .many_masks(7))
  out <- cli::ansi_strip(capture.output(print(x)))
  expect_length(out, 8L)
  expect_false(any(grepl("functions from", out, fixed = TRUE)))
})

test_that("the banner rules stay two columns short of an 80-column console", {
  local_reproducible_output(width = 80)
  header <- vellumverse_attach_message("vellum")[[1]]
  expect_equal(cli::ansi_nchar(header), 78L)
  x <- .fake_conflicts(
    list(name = "spread", pkgs = c("vellumplot", "tidyr"), family = FALSE)
  )
  expect_equal(cli::ansi_nchar(vellumverse_conflict_message(x)[[1]]), 78L)
})

test_that("the family note wraps to fit an 80-column console", {
  local_reproducible_output(width = 80)
  x <- .fake_conflicts(
    list(name = "pdf_pages", pkgs = c("vellumplot", "vellum"), family = TRUE),
    list(name = "render_all", pkgs = c("vellumplot", "vellum"), family = TRUE)
  )
  msg <- vellumverse_conflict_message(x)
  expect_gt(length(msg), 1L)
  expect_true(all(cli::ansi_nchar(msg) <= 78L))
  expect_match(cli::ansi_strip(msg[[2]]), "^  ")
})

# Attaches a fake package exporting `funs` for the rest of the calling test.
local_fake_package <- function(name, funs, env = parent.frame()) {
  attach(funs, name = paste0("package:", name), warn.conflicts = FALSE)
  withr::defer(detach(paste0("package:", name), character.only = TRUE), env)
}

test_that("a deprecated vellum alias masking another package is reported, marked", {
  deprecated <- vellum_deprecated_aliases()
  skip_if(length(deprecated) == 0L, "this vellum has no deprecated aliases")
  old <- deprecated[[1]]
  withr::local_package("vellum")
  local_fake_package(
    "vellumversefake",
    stats::setNames(list(function() NULL), old)
  )

  x <- vellumverse_conflicts()
  expect_true(old %in% names(x))
  expect_identical(x[[old]]$deprecated, "vellum")
  expect_false(x[[old]]$family)

  local_reproducible_output(width = 80)
  line <- cli::ansi_strip(conflict_lines(x[old]))
  expect_match(
    line,
    sprintf("vellumversefake::%s masks vellum (deprecated)", old),
    fixed = TRUE
  )
  expect_lte(nchar(line), 80L)
})

test_that("a deprecated alias that masks another package is marked as the winner", {
  local_reproducible_output(width = 80)
  x <- .fake_conflicts(list(
    name = "spread",
    pkgs = c("vellum", "tidyr"),
    family = FALSE,
    deprecated = "vellum"
  ))
  msg <- cli::ansi_strip(vellumverse_conflict_message(x))
  expect_true(any(grepl(
    "vellum::spread (deprecated) masks tidyr",
    msg,
    fixed = TRUE
  )))
  expect_true(all(nchar(msg) <= 80L))
})

test_that("a deprecated vellum alias clashing only inside the ecosystem is not reported", {
  deprecated <- vellum_deprecated_aliases()
  skip_if(length(deprecated) == 0L, "this vellum has no deprecated aliases")
  old <- deprecated[[1]]
  withr::local_package("vellum")
  # an ecosystem package with its own function of the same name, and one with
  # a copy of the alias itself
  local_mocked_bindings(
    vellumverse_packages = function(include_self = TRUE) {
      c("vellum", "vellumplot", "vellumwidget", "vellumversefake")
    }
  )
  local_fake_package(
    "vellumversefake",
    stats::setNames(list(function() NULL), old)
  )
  x <- vellumverse_conflicts()
  expect_false(old %in% names(x))

  # copies of the alias count once against a package outside the ecosystem
  local_fake_package(
    "vellumversecopy",
    stats::setNames(list(getExportedValue("vellum", old)), old)
  )
  local_fake_package(
    "vellumverseother",
    stats::setNames(list(function() 1), old)
  )
  x <- vellumverse_conflicts()
  expect_true(old %in% names(x))
  expect_identical(sum(x[[old]]$pkgs %in% c("vellum", "vellumversecopy")), 1L)
})

test_that("the deprecated aliases are vellum's exported, documented old names", {
  deprecated <- vellum_deprecated_aliases()
  skip_if(length(deprecated) == 0L, "this vellum has no deprecated aliases")
  expect_true(all(deprecated %in% getNamespaceExports("vellum")))
  expect_false(any(startsWith(deprecated, "vl_")))
})
