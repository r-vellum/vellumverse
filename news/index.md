# Changelog

## vellumverse (development version)

## vellumverse 0.7.0

### Dependencies

- vellumverse requires vellum 0.23.0 and vellumplot 0.31.0
  ([\#20](https://github.com/r-vellum/vellumverse/issues/20)), which
  compile plots faster and bring vellumplot’s guide and scale changes
  (see its NEWS).

### Documentation

- The “Saving and sharing” article says that
  [`render_all()`](https://r-vellum.github.io/vellum/reference/vellum-deprecated.html)
  renders plots in turn on Windows
  ([\#18](https://github.com/r-vellum/vellumverse/issues/18)).

## vellumverse 0.6.0

- vellumverse requires vellum 0.22.0, vellumplot 0.30.0 and vellumwidget
  0.22.1 ([\#17](https://github.com/r-vellum/vellumverse/issues/17)).

### Documentation

- A “Saving and sharing” article shows how to write a plot to files,
  slides, reports, animations and a stand-alone widget
  ([\#15](https://github.com/r-vellum/vellumverse/issues/15),
  [\#16](https://github.com/r-vellum/vellumverse/issues/16)).

## vellumverse 0.5.0

- vellumverse requires vellum 0.21.0, vellumplot 0.29.0 and vellumwidget
  0.22.0, the releases of this round. See their NEWS for the changes,
  including vellumplot’s breaking changes towards ggplot2’s defaults
  ([\#14](https://github.com/r-vellum/vellumverse/issues/14)).

## vellumverse 0.4.0

### Minor improvements and fixes

- vellumverse requires vellum 0.19.0, vellumplot 0.26.0 and vellumwidget
  0.21.0. vellumplot 0.26.0 has breaking changes; see its NEWS.

### Documentation

- “One scene, three outputs” becomes “One scene, many outputs” and gains
  an editable-slides section (`render_plot(p, "x.pptx")`,
  [`vellum::pptx_pages()`](https://r-vellum.github.io/vellum/reference/vellum-deprecated.html),
  [`vellum::as_dml()`](https://r-vellum.github.io/vellum/reference/vellum-deprecated.html)
  with `officer::ph_with()`); the old address redirects.
- “Get started” states the current mapping rule: a column or an
  expression is mapped, a single value is a setting,
  [`I()`](https://rdrr.io/r/base/AsIs.html) forces a setting and
  `.env$x` a mapping.
- “Coming from ggplot2” gains a “Combining plots” section and a
  gganimate and patchwork table, including
  `plot_layout(heights =, widths =)` as `vconcat(heights =)` and
  `hconcat(widths =)`.
- “Coming from ggplot2” gains rows for labellers, `guide_axis()`,
  plotmath and [`expression()`](https://rdrr.io/r/base/expression.html)
  labels, `element_text(weight =)`, `theme(strip.clip =)`,
  `geom_hline()`/`geom_vline()`, `geom_path()` and PowerPoint output.
- “Coming from ggplot2” explains how lines, paths, steps, areas and
  ribbons handle missing values, and its tables no longer show a stray
  backslash before `|>`.
- The README no longer shows a version-stamped attach banner, and the
  README and “The vellum ecosystem” list PPTX among vellum’s outputs.
- “Performance” gains an “Interactive at scale” section and notes on SVG
  size and parallel GIF encoding; “Design principles” and “The vellum
  ecosystem” mention the PowerPoint backend.

## vellumverse 0.3.27

- Requires vellum 0.18.0, which adds editable PowerPoint output
  ([`as_dml()`](https://r-vellum.github.io/vellum/reference/vellum-deprecated.html),
  [`pptx_pages()`](https://r-vellum.github.io/vellum/reference/vellum-deprecated.html),
  `render(x, "deck.pptx")`) and fixes a PDF crash on a missing point
  size.
- Requires vellumplot 0.25.1, which drops rows with a missing `size`
  with a warning, as ggplot2 does.

## vellumverse 0.3.26

- Requires vellumplot 0.25.0: text layout uses the theme’s font, face
  and weight everywhere, facet strip text is clipped to its strip
  (`theme(strip.clip =)`), and `theme()` on an unthemed plot follows
  `options(vellumplot.brand)` at draw time.

## vellumverse 0.3.25

- Requires vellum 0.17.0 (numeric font weights) and vellumplot 0.24.0
  (`theme_brand()` builds themes from a brand.yml file).

## vellumverse 0.3.24

- Requires vellum 0.16.0 (math labels with
  [`tex()`](https://r-vellum.github.io/vellum/reference/vellum-deprecated.html),
  inline `$...$` in
  [`md()`](https://r-vellum.github.io/vellum/reference/vellum-deprecated.html)
  and
  [`plotmath()`](https://r-vellum.github.io/vellum/reference/vellum-deprecated.html)),
  vellumplot 0.23.0 and vellumwidget 0.20.1.

## vellumverse 0.3.23

- Requires vellumwidget 0.20.0, which draws zoomed-in raster widgets
  with WebGL2, and vellumplot 0.22.1.

## vellumverse 0.3.22

- Requires vellum 0.15.0, vellumplot 0.22.0 and vellumwidget 0.19.1.
- vellumplot 0.22.0 has breaking changes: a length-1 variable passed to
  a mark argument is a constant, `inset()` honours `align_to` (default
  `"panel"`), and `theme_void()` has no plot margin.

## vellumverse 0.3.21

- Requires vellumplot 0.21.1, whose point legend keys keep a readable
  minimum size (`theme(legend.key.point.min =)`).

## vellumverse 0.3.20

- Requires vellumplot 0.21.0: all 26 numeric point shapes draw as in
  ggplot2, legend keys take the layer’s point and line styling, and
  `mark_crossbar(width =)` is in data units.

## vellumverse 0.3.19

- Requires vellumplot 0.20.0 (`mark_bar(width =)` and
  `mark_errorbar(width =)` in data units, ggplot2 point shapes, better
  date breaks) and vellumwidget 0.19.0 (smaller legend payloads, hollow
  fallback dots).

## vellumverse 0.3.18

- Requires vellum 0.14.0, vellumplot 0.19.0 and vellumwidget 0.18.0,
  which together bring keyed tweens with enter and exit fades,
  `anim_frame()`, `.apng` output, and play, pause and scrubbing in the
  widget. vellumplot drops unused factor levels from legends.

## vellumverse 0.3.17

- Requires vellumplot 0.18.1 and vellumwidget 0.17.0: selected marks
  draw on top, per-row `if_false` colours reach the widget, and brush
  and lasso hit marks where they are drawn.

## vellumverse 0.3.16

- Requires vellum 0.13.0, vellumplot 0.18.0 and vellumwidget 0.16.0:
  legend keys take the layer alpha, widget payloads are smaller, and
  zoom is capped by `render_options(max_zoom =)`.

## vellumverse 0.3.15

- Requires vellum 0.12.0, vellumplot 0.17.1 and vellumwidget 0.15.0,
  which build interactive plots faster with smaller payloads and render
  large clouds of filled circles faster in PNG.

## vellumverse 0.3.14

- Requires vellum 0.11.1, which fixes
  [`scene_svg()`](https://r-vellum.github.io/vellum/reference/vellum-deprecated.html)
  dropping blend modes, masks and layer effects inside panels, and
  vellumwidget 0.14.1.

## vellumverse 0.3.13

- Requires vellum 0.11.0, vellumplot 0.17.0 and vellumwidget 0.14.0: the
  widget draws gradients, clips and more marks exactly when zoomed, and
  vellumplot follows more ggplot2 defaults (see its NEWS).

## vellumverse 0.3.12

- Requires vellum 0.10.1, vellumplot 0.16.0 and vellumwidget 0.13.1.
  vellumplot adds `element_geom()` so themes set the default colours of
  unmapped marks.
- vellumplot 0.16.0 changes defaults: dodging splits each x between the
  groups present there, discrete alpha, size and linewidth group a
  layer, and default element keys name the panel, layer and row.

## vellumverse 0.3.11

- Requires vellum 0.10.0, vellumplot 0.15.1 and vellumwidget 0.13.0:
  large raster plots are fully interactive, with axis zoom, linked zoom
  and exact marks when zoomed in.

## vellumverse 0.3.10

- Requires vellum 0.9.0
  ([`vl_brush()`](https://r-vellum.github.io/vellum/reference/vl_brush.html)
  and
  [`vl_lasso()`](https://r-vellum.github.io/vellum/reference/vl_brush.html)),
  vellumplot 0.15.0 (separate `color` and `fill` scales, linked zoom,
  `guide_bins()`) and vellumwidget 0.12.0.

## vellumverse 0.3.9

- Requires vellumplot 0.14.0, which adds ggplot2’s remaining common
  scale constructors, new marks, `guide_axis()` and per-panel legends
  via `resolve_scale()` (see its NEWS for behaviour changes).

## vellumverse 0.3.8

- [`library(vellumverse)`](https://r-vellum.github.io/vellumverse/) no
  longer reports conflicts between family packages that re-export the
  same function, and summarises the genuine ones on one line.
  [`vellumverse_conflicts()`](https://r-vellum.github.io/vellumverse/reference/vellumverse_conflicts.md)
  entries gain a `family` flag.
- Requires vellum 0.8.1, vellumplot 0.13.0 and vellumwidget 0.11.0.

## vellumverse 0.3.7

- Requires vellum 0.8.0, vellumplot 0.12.0 and vellumwidget 0.10.0. In
  vellum 0.8.0 a bare number means `"npc"` in every constructor; pass
  `default_units = "native"` for the old behaviour.

## vellumverse 0.3.6

- Requires vellum 0.7.2, vellumplot 0.11.1 and vellumwidget 0.9.1:
  geometry queries and the widget pick what is actually drawn, and PNG,
  SVG and PDF agree on dashes and pattern strokes.

## vellumverse 0.3.5

- Requires vellumplot 0.11.0, which brings the `group` aesthetic, dodge
  and stack for every mark, and ggplot2 `color`/`fill` semantics on box
  plots, violins and ridgelines.

## vellumverse 0.3.4

- `options(vellumverse.quiet = TRUE)` only silences the startup banner
  and conflict report; vellum, vellumplot and vellumwidget are attached
  either way.
- Requires vellum 0.7.1, vellumplot 0.10.0 and vellumwidget 0.9.0.

## vellumverse 0.3.3

- Requires vellum 0.6.6, vellumplot 0.9.0 and vellumwidget 0.8.0.

## vellumverse 0.3.2

- Requires vellumplot 0.8.0 and vellumwidget 0.7.0.

## vellumverse 0.3.1

- Requires vellum 0.5.0, vellumplot 0.6.0 and vellumwidget 0.6.0.

## vellumverse 0.3.0

- Requires vellum 0.4.0, vellumplot 0.5.0 and vellumwidget 0.5.0.

## vellumverse 0.2.1

- The `stats` dependency is declared, the unused `rlang` dependency is
  dropped, and the
  [`vellumverse_conflicts()`](https://r-vellum.github.io/vellumverse/reference/vellumverse_conflicts.md)
  print method loses its dead `startup` argument.

## vellumverse 0.2.0

- Adopts vellum’s renamed `vl_*` graphics primitives.

## vellumverse 0.1.0

- [`library(vellumverse)`](https://r-vellum.github.io/vellumverse/)
  attaches vellum, vellumplot and vellumwidget in one step and reports
  which versions were loaded.
- [`vellumverse_packages()`](https://r-vellum.github.io/vellumverse/reference/vellumverse_packages.md)
  lists the bundled packages and
  [`vellumverse_conflicts()`](https://r-vellum.github.io/vellumverse/reference/vellumverse_conflicts.md)
  surfaces functions masked across the ecosystem.
- `options(vellumverse.quiet = TRUE)` attaches without the startup
  banner.
