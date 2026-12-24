# Saving and sharing

A plot is a spec until you ask for a file. This article is the list of
files you can ask for, and which function writes each. The examples
write into a temporary directory; in your own code, use the paths you
want.

``` r

out <- file.path(tempdir(), "saving")
dir.create(out, showWarnings = FALSE)

peng <- na.omit(datasets::penguins)
p <- vplot(peng, width = 6, height = 4) |>
  mark_point(x = flipper_len, y = body_mass, color = species) |>
  labs(title = "Palmer penguins", x = "flipper length (mm)", y = "body mass (g)")
```

## One file: PNG, SVG, PDF

`render_plot()` picks the format from the file extension. The plot’s own
`width` and `height` (in inches, set in `vplot()`) are the size of the
figure in every format.

``` r

render_plot(p, file.path(out, "penguins.png"))             # raster
render_plot(p, file.path(out, "penguins.png"), dpi = 300)  # denser raster, same size
render_plot(p, file.path(out, "penguins.svg"))             # vector, for the web
render_plot(p, file.path(out, "penguins.pdf"))             # vector, for print
```

- **PNG** is the one to paste anywhere. `dpi` sets the pixel density:
  the same 6 by 4 inch figure is 576 by 384 pixels at the default 96 dpi
  (set it in `vplot(dpi = )`) and 1800 by 1200 at 300.
- **SVG** stays sharp at any zoom and keeps its text selectable. It
  carries the plot’s alt text (see `plot_alt()`) for screen readers.
- **PDF** is what most journals ask for. It is tagged, with the alt text
  on the figure.

`text = "outline"` writes SVG text as glyph outlines instead, so the
file looks the same on a machine without the font, at the cost of
selectable text.

To put a plot inside an HTML page or a table cell rather than in a file,
`plot_svg()` returns the SVG as a string. In a Quarto or R Markdown
document you need neither: printing a plot in an HTML document embeds it
as an inline SVG.

``` r

svg <- plot_svg(p, inline = TRUE)
substr(svg, 1, 60)
#> [1] "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"576\" height=\""
```

## PowerPoint

A `.pptx` path writes a one-slide presentation of **editable shapes**:
every point and bar is a shape, and every label a text box you can
retype in PowerPoint, Keynote or LibreOffice.

``` r

render_plot(p, file.path(out, "penguins.pptx"))
```

For a deck,
[`vellum::pptx_pages()`](https://r-vellum.github.io/vellum/reference/vellum-deprecated.html)
writes one slide per plot:

``` r

p2 <- vplot(peng, width = 6, height = 4) |>
  mark_bar(x = island, fill = species) |>
  labs(title = "Where each species was sampled")

vellum::pptx_pages(list(p, p2), file.path(out, "penguins-deck.pptx"))
#> Warning: `pptx_pages()` was deprecated in vellum 0.24.0.
#> ℹ Please use `vl_pptx_pages()` instead.
```

To place a plot on a slide of an existing deck, or one built from your
house template, wrap it in
[`vellum::as_dml()`](https://r-vellum.github.io/vellum/reference/vellum-deprecated.html)
and hand it to `officer::ph_with()`; see [One scene, many
outputs](https://r-vellum.github.io/vellumverse/articles/one-scene-many-outputs.html#output-4-editable-slides).

## A multi-page PDF

[`pdf_pages()`](https://r-vellum.github.io/vellum/reference/vellum-deprecated.html)
writes a list of plots into one PDF, one plot per page. Each page keeps
its own plot’s size.

``` r

pdf_pages(list(p, p2), file.path(out, "report.pdf"))
```

Given a single *faceted* plot instead, it writes one page per facet,
each with its own scales:

``` r

by_island <- vplot(peng, width = 6, height = 4) |>
  mark_point(x = flipper_len, y = body_mass, color = species) |>
  facet_wrap(~island)

pdf_pages(by_island, file.path(out, "by-island.pdf"))
```

## Many files at once

[`render_all()`](https://r-vellum.github.io/vellum/reference/vellum-deprecated.html)
renders a list of plots to a list of paths. On Linux it spreads them
across CPU cores; on macOS it renders them in turn unless you give
`workers`, since forked workers can crash in the system font library
there; on Windows it renders them one after another. Each path’s
extension picks its format, so one call can write PNGs and PDFs
together. The files are the same, byte for byte, as rendering the plots
one at a time.

``` r

plots <- lapply(levels(peng$species), function(s) {
  vplot(peng[peng$species == s, ], width = 6, height = 4) |>
    mark_point(x = flipper_len, y = body_mass) |>
    labs(title = s)
})
paths <- file.path(out, paste0(tolower(levels(peng$species)), ".png"))

render_all(plots, paths)
basename(paths)
#> [1] "adelie.png"    "chinstrap.png" "gentoo.png"
```

With a **named** list, `paths` can instead be a single existing
directory, and each plot is written there as `<name>.png`:

``` r

names(plots) <- tolower(levels(peng$species))
by_name <- file.path(out, "by-name")
dir.create(by_name, showWarnings = FALSE)

render_all(plots, by_name)
list.files(by_name)
#> [1] "adelie.png"    "chinstrap.png" "gentoo.png"
```

## An animation

`animate()` turns a plot with a transition into an animation, and
`anim_save()` writes it. The extension picks the format: `.gif`, `.png`
(an animated PNG, full-colour and lossless) or `.svg` (an animated SVG,
vector at any size, best for a few moving marks). `anim_frame()` saves
one frame as a still, for a poster or a thumbnail.

``` r

mass <- aggregate(body_mass ~ species + year, data = peng, FUN = mean)

yearly <- vplot(mass, width = 6, height = 4) |>
  mark_bar(x = species, y = body_mass, fill = species, data_id = species) |>
  labs(title = "Mean body mass, {closest_state}", y = "body mass (g)") |>
  transition_states(year) |>
  animate(nframes = 30, fps = 10)

anim_save(file.path(out, "years.gif"), yearly)
anim_save(file.path(out, "years.svg"), yearly)
anim_frame(file.path(out, "years-still.png"), yearly)
```

Video and animated WebP are not written; convert the GIF or animated PNG
with `ffmpeg` or `magick` if you need them.

## An interactive widget as an HTML file

`as_widget()` turns the plot into an htmlwidget, with tooltips,
selection and pan/zoom, that runs in the browser with no R behind it.
[`htmlwidgets::saveWidget()`](https://rdrr.io/pkg/htmlwidgets/man/saveWidget.html)
writes it to an HTML file you can email or put on any web server.
`selfcontained = TRUE` (the default) inlines the JavaScript, so the
result is a single file; it needs pandoc, which RStudio and Quarto ship.

``` r

w <- vplot(peng, width = 6, height = 4) |>
  mark_point(x = flipper_len, y = body_mass, color = species,
             tooltip = species, data_id = seq_len(nrow(peng))) |>
  as_widget()

htmlwidgets::saveWidget(w, file.path(out, "penguins.html"))
```

With `selfcontained = FALSE`, the JavaScript goes into a `_files` folder
next to the HTML file, and the two must travel together.

## Which format when

| You want to | Write |
|----|----|
| Paste a figure into a document, chat or slide as a picture | PNG, `render_plot(p, "x.png", dpi = 300)` |
| A figure for a web page | SVG, `render_plot(p, "x.svg")`, or print it in Quarto |
| A figure for a journal | PDF, `render_plot(p, "x.pdf")` |
| A slide someone else will edit | `render_plot(p, "x.pptx")`, [`vellum::pptx_pages()`](https://r-vellum.github.io/vellum/reference/vellum-deprecated.html) or [`vellum::as_dml()`](https://r-vellum.github.io/vellum/reference/vellum-deprecated.html) |
| A report of many plots | [`pdf_pages()`](https://r-vellum.github.io/vellum/reference/vellum-deprecated.html) |
| One file per plot, fast | [`render_all()`](https://r-vellum.github.io/vellum/reference/vellum-deprecated.html) |
| Movement | `anim_save()` to `.gif`, `.png` or `.svg` |
| Something readers can explore | `as_widget()` and [`htmlwidgets::saveWidget()`](https://rdrr.io/pkg/htmlwidgets/man/saveWidget.html) |

Here is what this article wrote:

``` r

files <- list.files(out)
files <- files[!dir.exists(file.path(out, files))]
data.frame(file = files, kB = round(file.size(file.path(out, files)) / 1024, 1))
#>                  file    kB
#> 1          adelie.png  27.8
#> 2       by-island.pdf  24.3
#> 3       chinstrap.png  19.7
#> 4          gentoo.png  25.4
#> 5  penguins-deck.pptx  14.4
#> 6       penguins.html 353.5
#> 7        penguins.pdf  20.2
#> 8        penguins.png 175.1
#> 9       penguins.pptx  11.8
#> 10       penguins.svg  37.0
#> 11         report.pdf  23.5
#> 12    years-still.png  14.4
#> 13          years.gif 361.3
#> 14          years.svg 192.9
```
