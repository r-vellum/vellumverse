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

## One file: PNG, TIFF, JPEG, SVG, PDF

`render_plot()` is vellumplot’s `ggsave()`: it picks the format from the
file extension, and every file in this article except the multi-page
ones can be written with it. The plot’s own `width` and `height` (in
inches, set in `vplot()`) are the size of the figure in every format.

``` r

render_plot(p, file.path(out, "penguins.png"))             # raster
render_plot(p, file.path(out, "penguins.png"), dpi = 300)  # denser raster, same size
render_plot(p, file.path(out, "penguins.tiff"), dpi = 300) # raster, for a journal
render_plot(p, file.path(out, "penguins.svg"))             # vector, for the web
render_plot(p, file.path(out, "penguins.pdf"))             # vector, for print
```

`width`, `height` and `units` (`"in"`, `"cm"`, `"mm"` or `"px"`) set the
size for one file instead, as in `ggsave()`. The plot is laid out at
that size, so text keeps its point size and takes a bigger share of a
smaller figure:

``` r

render_plot(p, file.path(out, "penguins-small.png"), width = 8, height = 6, units = "cm", dpi = 300)
```

`scale` is not `ggsave()`’s: it multiplies the pixels and leaves the
size and layout alone, so `scale = 2` is a retina-sharp PNG of the same
figure.

- **PNG** is the one to paste anywhere. `dpi` sets the pixel density:
  the same 6 by 4 inch figure is 576 by 384 pixels at the default 96 dpi
  (set it in `vplot(dpi = )`) and 1800 by 1200 at 300.
- **SVG** stays sharp at any zoom and keeps its text selectable. It
  carries the plot’s alt text (see `plot_alt()`) for screen readers.
- **TIFF** is the raster journals ask for when they do not take PDF: the
  same pixels as the PNG, lossless; RGB, or RGBA when the background is
  not opaque; with its resolution recorded so it lands at its physical
  size.
- **JPEG** is for the upload forms and journals that insist on it:
  `render_plot(p, "x.jpg", dpi = 300)`. It is lossy, and a plot’s sharp
  edges and flat colours are what JPEG compresses worst, so prefer PNG
  or TIFF where you can. `quality` (default 90, from 1 to 100) trades
  file size for picture; a transparent background is flattened on white.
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
[`vellum::vl_pptx_pages()`](https://r-vellum.github.io/vellum/reference/vl_pptx_pages.html)
writes one slide per plot:

``` r

p2 <- vplot(peng, width = 6, height = 4) |>
  mark_bar(x = island, fill = species) |>
  labs(title = "Where each species was sampled")

vellum::vl_pptx_pages(list(p, p2), file.path(out, "penguins-deck.pptx"))
```

To place a plot on a slide of an existing deck, or one built from your
house template, wrap it in
[`vellum::vl_as_dml()`](https://r-vellum.github.io/vellum/reference/vl_as_dml.html)
and hand it to `officer::ph_with()`; see [One scene, many
outputs](https://r-vellum.github.io/vellumverse/articles/one-scene-many-outputs.html#output-4-editable-slides).

## A multi-page PDF

[`vl_pdf_pages()`](https://r-vellum.github.io/vellum/reference/vl_pdf_pages.html)
writes a list of plots into one PDF, one plot per page. Each page keeps
its own plot’s size.

``` r

vl_pdf_pages(list(p, p2), file.path(out, "report.pdf"))
```

Given a single *faceted* plot instead, it writes one page per facet,
each with its own scales:

``` r

by_island <- vplot(peng, width = 6, height = 4) |>
  mark_point(x = flipper_len, y = body_mass, color = species) |>
  facet_wrap(~island)

vl_pdf_pages(by_island, file.path(out, "by-island.pdf"))
```

## Many files at once

[`vl_render_all()`](https://r-vellum.github.io/vellum/reference/vl_render_all.html)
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

vl_render_all(plots, paths)
basename(paths)
#> [1] "adelie.png"    "chinstrap.png" "gentoo.png"
```

With a **named** list, `paths` can instead be a single existing
directory, and each plot is written there as `<name>.png`:

``` r

names(plots) <- tolower(levels(peng$species))
by_name <- file.path(out, "by-name")
dir.create(by_name, showWarnings = FALSE)

vl_render_all(plots, by_name)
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

`render_plot(yearly, "years.gif")` writes the same file. Given a plot
that has a transition but was not animated, a `.gif` or `.apng` path
animates it with `animate()`’s defaults first; a `.png` or `.svg` path
draws it still, every state at once.

Video and animated WebP are not written; convert the GIF or animated PNG
with `ffmpeg` or `magick` if you need them.

## An interactive widget as an HTML file

`as_widget()` turns the plot into an htmlwidget, with tooltips,
selection and pan/zoom, that runs in the browser with no R behind it. An
`.html` path to `render_plot()` writes that widget to an HTML file you
can email or put on any web server. The JavaScript is inlined, so the
result is a single file; that needs pandoc, which RStudio and Quarto
ship.

``` r

explore <- vplot(peng, width = 6, height = 4) |>
  mark_point(x = flipper_len, y = body_mass, color = species,
             tooltip = species, data_id = seq_len(nrow(peng)))

render_plot(explore, file.path(out, "penguins.html"))
```

Without pandoc, the JavaScript goes into a `_files` folder next to the
HTML file, and the two must travel together. To set the widget’s
options, build it yourself and write it with
[`htmlwidgets::saveWidget()`](https://rdrr.io/pkg/htmlwidgets/man/saveWidget.html):

``` r

htmlwidgets::saveWidget(as_widget(explore, navigator = TRUE), "penguins.html")
```

In an HTML Quarto or R Markdown document, a plot like `explore` that
declares interactivity knits as this widget by itself;
`options(vellumplot.knit_widget = FALSE)` keeps it an inline SVG.

## Which format when

| You want to | Write |
|----|----|
| Paste a figure into a document, chat or slide as a picture | PNG, `render_plot(p, "x.png", dpi = 300)` |
| A figure for a web page | SVG, `render_plot(p, "x.svg")`, or print it in Quarto |
| A figure for a journal | PDF, `render_plot(p, "x.pdf")`, or TIFF, `render_plot(p, "x.tiff", dpi = 300)` |
| A figure at a set size | `render_plot(p, "x.png", width = 8, height = 6, units = "cm")` |
| A slide someone else will edit | `render_plot(p, "x.pptx")`, [`vellum::vl_pptx_pages()`](https://r-vellum.github.io/vellum/reference/vl_pptx_pages.html) or [`vellum::vl_as_dml()`](https://r-vellum.github.io/vellum/reference/vl_as_dml.html) |
| A report of many plots | [`vl_pdf_pages()`](https://r-vellum.github.io/vellum/reference/vl_pdf_pages.html) |
| One file per plot, fast | [`vl_render_all()`](https://r-vellum.github.io/vellum/reference/vl_render_all.html) |
| Movement | `anim_save()` or `render_plot()` to `.gif`, `.png` or `.svg` |
| Something readers can explore | `render_plot(p, "x.html")`, or `as_widget()` and [`htmlwidgets::saveWidget()`](https://rdrr.io/pkg/htmlwidgets/man/saveWidget.html) |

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
#> 6  penguins-small.png  72.3
#> 7       penguins.html 359.3
#> 8        penguins.pdf  20.2
#> 9        penguins.png 175.1
#> 10      penguins.pptx  11.8
#> 11       penguins.svg  37.0
#> 12      penguins.tiff 136.6
#> 13         report.pdf  23.5
#> 14    years-still.png  14.4
#> 15          years.gif 361.3
#> 16          years.svg 192.9
```
