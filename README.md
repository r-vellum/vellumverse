
<!-- README.md is generated from README.Rmd. Please edit that file -->

# vellumverse <img src="man/figures/logo.png" align="right" height="138" alt="" />

<!-- badges: start -->

[![R-CMD-check](https://github.com/r-vellum/vellumverse/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/r-vellum/vellumverse/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

**vellumverse** installs and loads the *vellum* graphics ecosystem in
one step, the way [tidyverse](https://www.tidyverse.org) does for data
science. Its packages carry a shared metaphor:

| package | role | analogy |
|----|----|----|
| [**vellum**](https://github.com/r-vellum/vellum) | low-level graphics backend, a Rust scene graph, unit/layout engine, and PNG/SVG/PDF/PPTX renderer (PowerPoint as editable shapes) | `grid` |
| [**vellumplot**](https://github.com/r-vellum/vellumplot) | pipe-first grammar of graphics that compiles a plot spec into a vellum scene | `ggplot2` |
| [**vellumwidget**](https://github.com/r-vellum/vellumwidget) | client-side interactive HTML widgets for the scenes they produce | `plotly`/`htmlwidgets` |

`vellum` is the parchment, `vellumplot` is the pen, and `vellumwidget`
is the annotation revealed on the page.

The three share one seam, and it is what makes them worth using
together. `vellum` measures text and solves layout without a device, so
a compiled scene can report where every element landed: `vl_scene_model()`
gives one row per drawn element with its data key and resolved
device-pixel box. `vellumplot` compiles a plot spec into such a scene,
and `vellumwidget` hosts that same scene in a browser, reading the table
instead of re-drawing anything. So one specification yields a static
figure, a vector file, an editable PowerPoint slide, and an interactive
widget that cannot disagree about geometry, because there is a single
solved layout behind all of them.

For the longer argument, see [a critical appraisal of
grid](https://r-vellum.github.io/vellumverse/articles/grid-critique.html)
and [vellum’s design
principles](https://r-vellum.github.io/vellumverse/articles/design-principles.html).

## Installation

[r-universe](https://schochastics.r-universe.dev/vellumverse) builds the
latest version on GitHub. On Windows and macOS this installs a binary,
so no Rust toolchain is needed:

``` r
install.packages("vellumverse", repos = c("https://schochastics.r-universe.dev", getOption("repos")))
```

On Linux the same call builds from source (see below), unless you point
`repos` at r-universe’s [Ubuntu
binaries](https://docs.r-universe.dev/install/binaries.html).

### Building from source

The ecosystem compiles a Rust crate (in `vellum`), so building from
source needs a Rust toolchain (`cargo`, and `rustc` \>= 1.92) alongside
R. Then:

``` r
# install.packages("pak")
pak::pak("r-vellum/vellumverse")
```

## Usage

``` r
library(vellumverse)
```

That single call attaches all three core packages and prints a short
banner listing each one with its installed version (a development
version is shown in red). From there you can go from a data frame to an
interactive plot in one pipeline:

``` r
library(vellumverse)

df <- data.frame(wt = mtcars$wt, mpg = mtcars$mpg, model = rownames(mtcars))

vplot(df) |>                                     # vellumplot: grammar of graphics
  mark_point(x = wt, y = mpg, color = mpg,
             tooltip = model, data_id = model) |>
  scale_color_continuous() |>
  as_widget()                                    # vellumwidget: interactive widget
```

`vplot()`, `mark_point()`, and the scales come from **vellumplot**;
`as_widget()` comes from **vellumwidget**; both compile down to a
**vellum** scene.

## Helpers

``` r
vellumverse_packages()    # the packages vellumverse bundles
vellumverse_conflicts()   # functions masked across the ecosystem
```

To load the packages without the startup banner, set
`options(vellumverse.quiet = TRUE)` before attaching.
