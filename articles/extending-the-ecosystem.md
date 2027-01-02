# Extending the ecosystem

The ecosystem is layered so that each layer exposes a seam the next one
builds on. The same seams are open to you. This article walks the four
most useful extension points, from the most local (a reusable piece of
drawing) to the most structural (making the whole ecosystem understand a
new kind of object).

## 1. Reusable drawing: grob factories and scene helpers

There are two ways to package a piece of drawing for reuse, and both are
ordinary R functions: nothing to register, nothing to teach the
renderer.

The first is a **grob factory**: a function that returns a single grob.
[`vl_datashade()`](https://r-vellum.github.io/vellum/reference/vl_datashade.html)
is exactly this: it returns one `raster_grob`, and a function that
returns a grob is a first-class primitive that drops straight into
[`vl_draw()`](https://r-vellum.github.io/vellum/reference/vl_scene.html),
inherits graphical parameters from its viewport, and renders to every
backend.

The second, for drawing that is more than one primitive, is a **scene
helper**: a function that takes a scene, draws into it, and returns the
scene. Because
[`vl_draw()`](https://r-vellum.github.io/vellum/reference/vl_scene.html)
takes one grob at a time, this is how you compose several primitives
into a reusable unit that still chains in a pipe:

``` r

# a labelled marker: a filled circle with text centred on it
marker <- function(scene, x, y, label, fill = "#6b4f2c") {
  scene |>
    vl_draw(vl_circle_grob(x = x, y = y, r = 0.06, gp = vl_gpar(fill = fill, col = NA))) |>
    vl_draw(vl_text_grob(label, x = x, y = y,
                   gp = vl_gpar(col = "white", fontface = "bold", fontsize = 12)))
}

vl_scene(4, 2, bg = "white") |>
  marker(0.25, 0.5, "A") |>
  marker(0.5, 0.5, "B", fill = "#8a7350") |>
  marker(0.75, 0.5, "C")
```

![](extending-the-ecosystem_files/figure-html/composite-1.png)

Scene-in, scene-out means your helper composes with
[`vl_draw()`](https://r-vellum.github.io/vellum/reference/vl_scene.html),
[`vl_push()`](https://r-vellum.github.io/vellum/reference/vl_scene.html),
and
[`vl_pop()`](https://r-vellum.github.io/vellum/reference/vl_scene.html)
like any built-in verb.

## 2. Custom themes: restyle without new machinery

At the grammar layer, a theme is a function that sets styling on a plot
spec. `vellumplot` gives you `theme()` for individual elements and
`set_theme()` for the common surfaces, built from `element_text()`,
`element_line()`, and `element_rect()`. A reusable theme is a function
that applies them:

``` r

theme_parchment <- function(plot) {
  plot |>
    set_theme(
      panel_bg  = "#faf5ea",
      grid_col  = "#e6dcc4",
      label_col = "#4a371f"
    ) |>
    theme(
      plot.title     = element_text(family = "serif", size = 16),
      legend.position = "bottom"
    )
}

vplot(mtcars) |>
  mark_point(x = wt, y = mpg, color = factor(cyl)) |>
  theme_parchment()
```

![](data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHdpZHRoPSIxMDAlIiBoZWlnaHQ9IjEwMCUiIHN0eWxlPSJ3aWR0aDoxMDAlIiB2aWV3Ym94PSIwIDAgNTc2IDM4NCIgcm9sZT0iaW1nIiBhcmlhLWxhYmVsbGVkYnk9InZwLXRoZW1lLTEtZCI+PGRlc2MgaWQ9InZwLXRoZW1lLTEtZCI+QSBzY2F0dGVyIHBsb3QuIEl0IHBsb3RzIG1wZyAodmVydGljYWwgYXhpcykgYWdhaW5zdCB3dCAoaG9yaXpvbnRhbCBheGlzKSwgd2hlcmUgY29sb3VyIHNob3dzIGZhY3RvcihjeWwpLiBCYXNlZCBvbiAzMiBvYnNlcnZhdGlvbnMuPC9kZXNjPjxkZWZzPjxjbGlwcGF0aCBpZD0idnAtdGhlbWUtMS1jMCIgY2xpcHBhdGh1bml0cz0idXNlclNwYWNlT25Vc2UiPjxwYXRoIGQ9Ik01NS44NzA0MDMyODk3OTQ5MiA3LjMwNTkzNTg1OTY4MDE3NiBMNTY4LjY5NDA2MjYzOTczOTMgNy4zMDU5MzU4NTk2ODAxNzYgTDU2OC42OTQwNjI2Mzk3MzkzIDI3My44MTY2MDMwODM2NDAyIEw1NS44NzA0MDMyODk3OTQ5MiAyNzMuODE2NjAzMDgzNjQwMiBaIiAvPjwvY2xpcHBhdGg+PC9kZWZzPjxyZWN0IHdpZHRoPSI1NzYiIGhlaWdodD0iMzg0IiBmaWxsPSIjZmZmZmZmIiBmaWxsLW9wYWNpdHk9IjEiIC8+PGcgZGF0YS12ZWxsdW0tcGFuZWw9InBsb3QiPjxnIGRhdGEtdmVsbHVtLXBhbmVsPSJwbG90LWJhY2tncm91bmQiPjxnIHJvbGU9InByZXNlbnRhdGlvbiI+PHBhdGggZD0iTTAgMCBMNTc2IDAgTDU3NiAzODQgTDAgMzg0IFoiIGZpbGw9IiNmZmZmZmYiIC8+PC9nPjwvZz48ZyBkYXRhLXZlbGx1bS1wYW5lbD0icGFuZWwtYXJlYSI+PGcgZGF0YS12ZWxsdW0tcGFuZWw9InBhbmVsLTEtMSIgY2xpcC1wYXRoPSJ1cmwoI3ZwLXRoZW1lLTEtYzApIj48ZyBkYXRhLXZlbGx1bS1wYW49InBhbmVsLTEtMSI+PHBhdGggZD0iTTU1Ljg3IDcuMzEgTDU2OC42OSA3LjMxIEw1NjguNjkgMjczLjgyIEw1NS44NyAyNzMuODIgWiIgZmlsbD0iI2ZhZjVlYSIgLz48ZyByb2xlPSJncmlkIj48cGF0aCBkPSJNNzcuNjMgMjczLjgyIEw3Ny42MyA3LjMxIE0xOTYuODMgMjczLjgyIEwxOTYuODMgNy4zMSBNMzE2LjA0IDI3My44MiBMMzE2LjA0IDcuMzEgTTQzNS4yNCAyNzMuODIgTDQzNS4yNCA3LjMxIE01NTQuNDQgMjczLjgyIEw1NTQuNDQgNy4zMSIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZTZkY2M0IiBzdHJva2Utd2lkdGg9IjAuNSIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIiAvPjwvZz48ZyByb2xlPSJncmlkIj48cGF0aCBkPSJNNTUuODcgMjQwLjA1IEw1NjguNjkgMjQwLjA1IE01NS44NyAxODguNSBMNTY4LjY5IDE4OC41IE01NS44NyAxMzYuOTUgTDU2OC42OSAxMzYuOTUgTTU1Ljg3IDg1LjQgTDU2OC42OSA4NS40IE01NS44NyAzMy44NSBMNTY4LjY5IDMzLjg1IiBmaWxsPSJub25lIiBzdHJva2U9IiNlNmRjYzQiIHN0cm9rZS13aWR0aD0iMC41IiBzdHJva2UtbGluZWNhcD0icm91bmQiIHN0cm9rZS1saW5lam9pbj0icm91bmQiIC8+PC9nPjxnIHJvbGU9ImdyaWQiPjxwYXRoIGQ9Ik0xMzcuMjMgMjczLjgyIEwxMzcuMjMgNy4zMSBNMjU2LjQ0IDI3My44MiBMMjU2LjQ0IDcuMzEgTTM3NS42NCAyNzMuODIgTDM3NS42NCA3LjMxIE00OTQuODQgMjczLjgyIEw0OTQuODQgNy4zMSIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZTZkY2M0IiBzdHJva2Utd2lkdGg9IjEiIHN0cm9rZS1saW5lY2FwPSJyb3VuZCIgc3Ryb2tlLWxpbmVqb2luPSJyb3VuZCIgLz48L2c+PGcgcm9sZT0iZ3JpZCI+PHBhdGggZD0iTTU1Ljg3IDI2NS44MyBMNTY4LjY5IDI2NS44MyBNNTUuODcgMjE0LjI4IEw1NjguNjkgMjE0LjI4IE01NS44NyAxNjIuNzMgTDU2OC42OSAxNjIuNzMgTTU1Ljg3IDExMS4xOCBMNTY4LjY5IDExMS4xOCBNNTUuODcgNTkuNjMgTDU2OC42OSA1OS42MyBNNTUuODcgOC4wOCBMNTY4LjY5IDguMDgiIGZpbGw9Im5vbmUiIHN0cm9rZT0iI2U2ZGNjNCIgc3Ryb2tlLXdpZHRoPSIxIiBzdHJva2UtbGluZWNhcD0icm91bmQiIHN0cm9rZS1saW5lam9pbj0icm91bmQiIC8+PC9nPjxnIGRhdGEtdmVsbHVtLWlkPSJsYXllci0xLXBvaW50LWcxIiByb2xlPSJwcmVzZW50YXRpb24iPjxjaXJjbGUgY3g9IjIxMS4xNCIgY3k9IjE1Mi40MiIgcj0iMy43OCIgZmlsbD0iIzAwNzJiMiIgc3Ryb2tlPSIjMDA3MmIyIiBzdHJva2Utd2lkdGg9IjEiPjwvY2lyY2xlPjxjaXJjbGUgY3g9IjI0MS41NCIgY3k9IjE1Mi40MiIgcj0iMy43OCIgZmlsbD0iIzAwNzJiMiIgc3Ryb2tlPSIjMDA3MmIyIiBzdHJva2Utd2lkdGg9IjEiPjwvY2lyY2xlPjxjaXJjbGUgY3g9IjE3NS4zOCIgY3k9IjEzMy44NiIgcj0iMy43OCIgZmlsbD0iIzJmNDg1OCIgc3Ryb2tlPSIjMmY0ODU4IiBzdHJva2Utd2lkdGg9IjEiPjwvY2lyY2xlPjxjaXJjbGUgY3g9IjI4Mi4wNiIgY3k9IjE0OC4yOSIgcj0iMy43OCIgZmlsbD0iIzAwNzJiMiIgc3Ryb2tlPSIjMDA3MmIyIiBzdHJva2Utd2lkdGg9IjEiPjwvY2lyY2xlPjxjaXJjbGUgY3g9IjMwOC44OCIgY3k9IjE3Ni4xMyIgcj0iMy43OCIgZmlsbD0iIzAwOWU3MyIgc3Ryb2tlPSIjMDA5ZTczIiBzdHJva2Utd2lkdGg9IjEiPjwvY2lyY2xlPjxjaXJjbGUgY3g9IjMxMS4yNyIgY3k9IjE4Mi4zMiIgcj0iMy43OCIgZmlsbD0iIzAwNzJiMiIgc3Ryb2tlPSIjMDA3MmIyIiBzdHJva2Utd2lkdGg9IjEiPjwvY2lyY2xlPjxjaXJjbGUgY3g9IjMyNC4zOCIgY3k9IjIyMS40OSIgcj0iMy43OCIgZmlsbD0iIzAwOWU3MyIgc3Ryb2tlPSIjMDA5ZTczIiBzdHJva2Utd2lkdGg9IjEiPjwvY2lyY2xlPjxjaXJjbGUgY3g9IjI3OS4wOCIgY3k9IjExNy4zNiIgcj0iMy43OCIgZmlsbD0iIzJmNDg1OCIgc3Ryb2tlPSIjMmY0ODU4IiBzdHJva2Utd2lkdGg9IjEiPjwvY2lyY2xlPjxjaXJjbGUgY3g9IjI3NC4zMiIgY3k9IjEzMy44NiIgcj0iMy43OCIgZmlsbD0iIzJmNDg1OCIgc3Ryb2tlPSIjMmY0ODU4IiBzdHJva2Utd2lkdGg9IjEiPjwvY2lyY2xlPjxjaXJjbGUgY3g9IjMwOC44OCIgY3k9IjE3MC45OCIgcj0iMy43OCIgZmlsbD0iIzAwNzJiMiIgc3Ryb2tlPSIjMDA3MmIyIiBzdHJva2Utd2lkdGg9IjEiPjwvY2lyY2xlPjxjaXJjbGUgY3g9IjMwOC44OCIgY3k9IjE4NS40MSIgcj0iMy43OCIgZmlsbD0iIzAwNzJiMiIgc3Ryb2tlPSIjMDA3MmIyIiBzdHJva2Utd2lkdGg9IjEiPjwvY2lyY2xlPjxjaXJjbGUgY3g9IjM4My45OCIgY3k9IjE5OS44NCIgcj0iMy43OCIgZmlsbD0iIzAwOWU3MyIgc3Ryb2tlPSIjMDA5ZTczIiBzdHJva2Utd2lkdGg9IjEiPjwvY2lyY2xlPjxjaXJjbGUgY3g9IjM0My40NSIgY3k9IjE5MC41NiIgcj0iMy43OCIgZmlsbD0iIzAwOWU3MyIgc3Ryb2tlPSIjMDA5ZTczIiBzdHJva2Utd2lkdGg9IjEiPjwvY2lyY2xlPjxjaXJjbGUgY3g9IjM0OS40MSIgY3k9IjIxMi4yMiIgcj0iMy43OCIgZmlsbD0iIzAwOWU3MyIgc3Ryb2tlPSIjMDA5ZTczIiBzdHJva2Utd2lkdGg9IjEiPjwvY2lyY2xlPjxjaXJjbGUgY3g9IjUyNC42NCIgY3k9IjI2MS43IiByPSIzLjc4IiBmaWxsPSIjMDA5ZTczIiBzdHJva2U9IiMwMDllNzMiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PGNpcmNsZSBjeD0iNTQ1LjM4IiBjeT0iMjYxLjciIHI9IjMuNzgiIGZpbGw9IiMwMDllNzMiIHN0cm9rZT0iIzAwOWU3MyIgc3Ryb2tlLXdpZHRoPSIxIj48L2NpcmNsZT48Y2lyY2xlIGN4PSI1MzUuOTciIGN5PSIyMTcuMzciIHI9IjMuNzgiIGZpbGw9IiMwMDllNzMiIHN0cm9rZT0iIzAwOWU3MyIgc3Ryb2tlLXdpZHRoPSIxIj48L2NpcmNsZT48Y2lyY2xlIGN4PSIxNjEuMDciIGN5PSIzNC44OCIgcj0iMy43OCIgZmlsbD0iIzJmNDg1OCIgc3Ryb2tlPSIjMmY0ODU4IiBzdHJva2Utd2lkdGg9IjEiPjwvY2lyY2xlPjxjaXJjbGUgY3g9IjkxLjM0IiBjeT0iNTUuNSIgcj0iMy43OCIgZmlsbD0iIzJmNDg1OCIgc3Ryb2tlPSIjMmY0ODU4IiBzdHJva2Utd2lkdGg9IjEiPjwvY2lyY2xlPjxjaXJjbGUgY3g9IjExNy41NiIgY3k9IjE5LjQyIiByPSIzLjc4IiBmaWxsPSIjMmY0ODU4IiBzdHJva2U9IiMyZjQ4NTgiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PGNpcmNsZSBjeD0iMTkyLjY2IiBjeT0iMTQ3LjI2IiByPSIzLjc4IiBmaWxsPSIjMmY0ODU4IiBzdHJva2U9IiMyZjQ4NTgiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PGNpcmNsZSBjeD0iMzE4LjQyIiBjeT0iMjA5LjEyIiByPSIzLjc4IiBmaWxsPSIjMDA5ZTczIiBzdHJva2U9IiMwMDllNzMiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PGNpcmNsZSBjeD0iMzA4LjI5IiBjeT0iMjEyLjIyIiByPSIzLjc4IiBmaWxsPSIjMDA5ZTczIiBzdHJva2U9IiMwMDllNzMiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PGNpcmNsZSBjeD0iMzU2LjU3IiBjeT0iMjMxLjgiIHI9IjMuNzgiIGZpbGw9IiMwMDllNzMiIHN0cm9rZT0iIzAwOWU3MyIgc3Ryb2tlLXdpZHRoPSIxIj48L2NpcmNsZT48Y2lyY2xlIGN4PSIzNTcuMTYiIGN5PSIxNzAuOTgiIHI9IjMuNzgiIGZpbGw9IiMwMDllNzMiIHN0cm9rZT0iIzAwOWU3MyIgc3Ryb2tlLXdpZHRoPSIxIj48L2NpcmNsZT48Y2lyY2xlIGN4PSIxMjkuNDgiIGN5PSI4Ny40NyIgcj0iMy43OCIgZmlsbD0iIzJmNDg1OCIgc3Ryb2tlPSIjMmY0ODU4IiBzdHJva2Utd2lkdGg9IjEiPjwvY2lyY2xlPjxjaXJjbGUgY3g9IjE1My45MiIgY3k9IjEwMC44NyIgcj0iMy43OCIgZmlsbD0iIzJmNDg1OCIgc3Ryb2tlPSIjMmY0ODU4IiBzdHJva2Utd2lkdGg9IjEiPjwvY2lyY2xlPjxjaXJjbGUgY3g9Ijc5LjE4IiBjeT0iNTUuNSIgcj0iMy43OCIgZmlsbD0iIzJmNDg1OCIgc3Ryb2tlPSIjMmY0ODU4IiBzdHJva2Utd2lkdGg9IjEiPjwvY2lyY2xlPjxjaXJjbGUgY3g9IjI3Ni43IiBjeT0iMjA2LjAzIiByPSIzLjc4IiBmaWxsPSIjMDA5ZTczIiBzdHJva2U9IiMwMDllNzMiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PGNpcmNsZSBjeD0iMjI5LjAyIiBjeT0iMTY1LjgyIiByPSIzLjc4IiBmaWxsPSIjMDA3MmIyIiBzdHJva2U9IiMwMDcyYjIiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PGNpcmNsZSBjeD0iMzI0LjM4IiBjeT0iMjE0LjI4IiByPSIzLjc4IiBmaWxsPSIjMDA5ZTczIiBzdHJva2U9IiMwMDllNzMiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PGNpcmNsZSBjeD0iMjMwLjIxIiBjeT0iMTQ4LjI5IiByPSIzLjc4IiBmaWxsPSIjMmY0ODU4IiBzdHJva2U9IiMyZjQ4NTgiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PC9nPjwvZz48L2c+PGcgZGF0YS12ZWxsdW0tcGFuZWw9ImF4aXMteS0xIj48ZyByb2xlPSJwcmVzZW50YXRpb24iPjxwYXRoIGQ9Ik01NS44NyAyNjUuODMgTDUwLjIgMjY1LjgzIE01NS44NyAyMTQuMjggTDUwLjIgMjE0LjI4IE01NS44NyAxNjIuNzMgTDUwLjIgMTYyLjczIE01NS44NyAxMTEuMTggTDUwLjIgMTExLjE4IE01NS44NyA1OS42MyBMNTAuMiA1OS42MyBNNTUuODcgOC4wOCBMNTAuMiA4LjA4IiBmaWxsPSJub25lIiBzdHJva2U9IiMzMzMzMzMiIHN0cm9rZS13aWR0aD0iMSIgc3Ryb2tlLWxpbmVjYXA9ImJ1dHQiIHN0cm9rZS1saW5lam9pbj0icm91bmQiIC8+PC9nPjx0ZXh0IHg9IjE3Ljg5NTY2OTI5MTMzODU3OCIgeT0iMjU4LjUyMDUwMjE1MjQ0ODYiIHRyYW5zZm9ybT0ibWF0cml4KDEgMCAwIDEgMjkuNjU5Nzc1IDcuMzA1OTM2KSIgZmlsbD0iIzRhMzcxZiIgZmlsbC1vcGFjaXR5PSIxIiBmb250LWZhbWlseT0iJiMzOTtEZWphVnUgU2FucyYjMzk7LCBzYW5zLXNlcmlmIiBmb250LXNpemU9IjEyIiB0ZXh0LWFuY2hvcj0iZW5kIiBkb21pbmFudC1iYXNlbGluZT0iY2VudHJhbCI+MTA8L3RleHQ+PHRleHQgeD0iMTcuODk1NjY5MjkxMzM4NTc4IiB5PSIyMDYuOTcxMDUwMDc4MTgxNyIgdHJhbnNmb3JtPSJtYXRyaXgoMSAwIDAgMSAyOS42NTk3NzUgNy4zMDU5MzYpIiBmaWxsPSIjNGEzNzFmIiBmaWxsLW9wYWNpdHk9IjEiIGZvbnQtZmFtaWx5PSImIzM5O0RlamFWdSBTYW5zJiMzOTssIHNhbnMtc2VyaWYiIGZvbnQtc2l6ZT0iMTIiIHRleHQtYW5jaG9yPSJlbmQiIGRvbWluYW50LWJhc2VsaW5lPSJjZW50cmFsIj4xNTwvdGV4dD48dGV4dCB4PSIxNy44OTU2NjkyOTEzMzg1NzgiIHk9IjE1NS40MjE1OTgwMDM5MTQ3NyIgdHJhbnNmb3JtPSJtYXRyaXgoMSAwIDAgMSAyOS42NTk3NzUgNy4zMDU5MzYpIiBmaWxsPSIjNGEzNzFmIiBmaWxsLW9wYWNpdHk9IjEiIGZvbnQtZmFtaWx5PSImIzM5O0RlamFWdSBTYW5zJiMzOTssIHNhbnMtc2VyaWYiIGZvbnQtc2l6ZT0iMTIiIHRleHQtYW5jaG9yPSJlbmQiIGRvbWluYW50LWJhc2VsaW5lPSJjZW50cmFsIj4yMDwvdGV4dD48dGV4dCB4PSIxNy44OTU2NjkyOTEzMzg1NzgiIHk9IjEwMy44NzIxNDU5Mjk2NDc4MSIgdHJhbnNmb3JtPSJtYXRyaXgoMSAwIDAgMSAyOS42NTk3NzUgNy4zMDU5MzYpIiBmaWxsPSIjNGEzNzFmIiBmaWxsLW9wYWNpdHk9IjEiIGZvbnQtZmFtaWx5PSImIzM5O0RlamFWdSBTYW5zJiMzOTssIHNhbnMtc2VyaWYiIGZvbnQtc2l6ZT0iMTIiIHRleHQtYW5jaG9yPSJlbmQiIGRvbWluYW50LWJhc2VsaW5lPSJjZW50cmFsIj4yNTwvdGV4dD48dGV4dCB4PSIxNy44OTU2NjkyOTEzMzg1NzgiIHk9IjUyLjMyMjY5Mzg1NTM4MDg5IiB0cmFuc2Zvcm09Im1hdHJpeCgxIDAgMCAxIDI5LjY1OTc3NSA3LjMwNTkzNikiIGZpbGw9IiM0YTM3MWYiIGZpbGwtb3BhY2l0eT0iMSIgZm9udC1mYW1pbHk9IiYjMzk7RGVqYVZ1IFNhbnMmIzM5Oywgc2Fucy1zZXJpZiIgZm9udC1zaXplPSIxMiIgdGV4dC1hbmNob3I9ImVuZCIgZG9taW5hbnQtYmFzZWxpbmU9ImNlbnRyYWwiPjMwPC90ZXh0Pjx0ZXh0IHg9IjE3Ljg5NTY2OTI5MTMzODU3OCIgeT0iMC43NzMyNDE3ODExMTM5Mzg1IiB0cmFuc2Zvcm09Im1hdHJpeCgxIDAgMCAxIDI5LjY1OTc3NSA3LjMwNTkzNikiIGZpbGw9IiM0YTM3MWYiIGZpbGwtb3BhY2l0eT0iMSIgZm9udC1mYW1pbHk9IiYjMzk7RGVqYVZ1IFNhbnMmIzM5Oywgc2Fucy1zZXJpZiIgZm9udC1zaXplPSIxMiIgdGV4dC1hbmNob3I9ImVuZCIgZG9taW5hbnQtYmFzZWxpbmU9ImNlbnRyYWwiPjM1PC90ZXh0PjwvZz48ZyBkYXRhLXZlbGx1bS1wYW5lbD0iYXhpcy14LTMiPjxnIHJvbGU9InByZXNlbnRhdGlvbiI+PHBhdGggZD0iTTEzNy4yMyAyNzMuODIgTDEzNy4yMyAyNzkuNDkgTTI1Ni40NCAyNzMuODIgTDI1Ni40NCAyNzkuNDkgTTM3NS42NCAyNzMuODIgTDM3NS42NCAyNzkuNDkgTTQ5NC44NCAyNzMuODIgTDQ5NC44NCAyNzkuNDkiIGZpbGw9Im5vbmUiIHN0cm9rZT0iIzMzMzMzMyIgc3Ryb2tlLXdpZHRoPSIxIiBzdHJva2UtbGluZWNhcD0iYnV0dCIgc3Ryb2tlLWxpbmVqb2luPSJyb3VuZCIgLz48L2c+PHRleHQgeD0iODEuMzYyMDc2MzU1NTcxNiIgeT0iOC4zMTQ5NjA2Mjk5MjEyNiIgdHJhbnNmb3JtPSJtYXRyaXgoMSAwIDAgMSA1NS44NzA0MDMgMjczLjgxNjYyKSIgZmlsbD0iIzRhMzcxZiIgZmlsbC1vcGFjaXR5PSIxIiBmb250LWZhbWlseT0iJiMzOTtEZWphVnUgU2FucyYjMzk7LCBzYW5zLXNlcmlmIiBmb250LXNpemU9IjEyIiB0ZXh0LWFuY2hvcj0ibWlkZGxlIiBkb21pbmFudC1iYXNlbGluZT0idGV4dC1iZWZvcmUtZWRnZSI+MjwvdGV4dD48dGV4dCB4PSIyMDAuNTY1MTc3MDE1NzAxNCIgeT0iOC4zMTQ5NjA2Mjk5MjEyNiIgdHJhbnNmb3JtPSJtYXRyaXgoMSAwIDAgMSA1NS44NzA0MDMgMjczLjgxNjYyKSIgZmlsbD0iIzRhMzcxZiIgZmlsbC1vcGFjaXR5PSIxIiBmb250LWZhbWlseT0iJiMzOTtEZWphVnUgU2FucyYjMzk7LCBzYW5zLXNlcmlmIiBmb250LXNpemU9IjEyIiB0ZXh0LWFuY2hvcj0ibWlkZGxlIiBkb21pbmFudC1iYXNlbGluZT0idGV4dC1iZWZvcmUtZWRnZSI+MzwvdGV4dD48dGV4dCB4PSIzMTkuNzY4Mjc3Njc1ODMxMiIgeT0iOC4zMTQ5NjA2Mjk5MjEyNiIgdHJhbnNmb3JtPSJtYXRyaXgoMSAwIDAgMSA1NS44NzA0MDMgMjczLjgxNjYyKSIgZmlsbD0iIzRhMzcxZiIgZmlsbC1vcGFjaXR5PSIxIiBmb250LWZhbWlseT0iJiMzOTtEZWphVnUgU2FucyYjMzk7LCBzYW5zLXNlcmlmIiBmb250LXNpemU9IjEyIiB0ZXh0LWFuY2hvcj0ibWlkZGxlIiBkb21pbmFudC1iYXNlbGluZT0idGV4dC1iZWZvcmUtZWRnZSI+NDwvdGV4dD48dGV4dCB4PSI0MzguOTcxMzc4MzM1OTYwOTQiIHk9IjguMzE0OTYwNjI5OTIxMjYiIHRyYW5zZm9ybT0ibWF0cml4KDEgMCAwIDEgNTUuODcwNDAzIDI3My44MTY2MikiIGZpbGw9IiM0YTM3MWYiIGZpbGwtb3BhY2l0eT0iMSIgZm9udC1mYW1pbHk9IiYjMzk7RGVqYVZ1IFNhbnMmIzM5Oywgc2Fucy1zZXJpZiIgZm9udC1zaXplPSIxMiIgdGV4dC1hbmNob3I9Im1pZGRsZSIgZG9taW5hbnQtYmFzZWxpbmU9InRleHQtYmVmb3JlLWVkZ2UiPjU8L3RleHQ+PC9nPjxnIGRhdGEtdmVsbHVtLXBhbmVsPSJheGlzLXRpdGxlLXkiPjx0ZXh0IHg9IjExLjE3NjkxOTI5MTMzODU4NSIgeT0iMTMzLjI1NTMzMzYxMTk4IiB0cmFuc2Zvcm09Im1hdHJpeCgxIDAgMCAxIDcuMzA1OTM2IDcuMzA1OTM2KSByb3RhdGUoLTkwIDExLjE3NjkxOTI5MTMzODU4NSAxMzMuMjU1MzMzNjExOTgpIiBmaWxsPSIjMDAwMDAwIiBmaWxsLW9wYWNpdHk9IjEiIGZvbnQtZmFtaWx5PSImIzM5O0RlamFWdSBTYW5zJiMzOTssIHNhbnMtc2VyaWYiIGZvbnQtc2l6ZT0iMTQuNjY2NjY2NjY2NjY2NjY2IiB0ZXh0LWFuY2hvcj0ibWlkZGxlIiBkb21pbmFudC1iYXNlbGluZT0iY2VudHJhbCI+bXBnPC90ZXh0PjwvZz48ZyBkYXRhLXZlbGx1bS1wYW5lbD0iYXhpcy10aXRsZS14Ij48dGV4dCB4PSIyNTYuNDExODI5Njc0OTcyMiIgeT0iMTEuMTc2OTE5MjkxMzM4NTc4IiB0cmFuc2Zvcm09Im1hdHJpeCgxIDAgMCAxIDU1Ljg3MDQwMyAyOTguNzU2NCkiIGZpbGw9IiMwMDAwMDAiIGZpbGwtb3BhY2l0eT0iMSIgZm9udC1mYW1pbHk9IiYjMzk7RGVqYVZ1IFNhbnMmIzM5Oywgc2Fucy1zZXJpZiIgZm9udC1zaXplPSIxNC42NjY2NjY2NjY2NjY2NjYiIHRleHQtYW5jaG9yPSJtaWRkbGUiIGRvbWluYW50LWJhc2VsaW5lPSJjZW50cmFsIj53dDwvdGV4dD48L2c+PGcgZGF0YS12ZWxsdW0tcGFuZWw9ImxlZ2VuZCI+PHRleHQgeD0iMCIgeT0iMTIuMDMzNzU5ODQyNTE5Njg0IiB0cmFuc2Zvcm09Im1hdHJpeCgxIDAgMCAxIDI0OS4yNTQxOCAzMjguNjY5MjgpIiBmaWxsPSIjMDAwMDAwIiBmaWxsLW9wYWNpdHk9IjEiIGZvbnQtZmFtaWx5PSImIzM5O0RlamFWdSBTYW5zJiMzOTssIHNhbnMtc2VyaWYiIGZvbnQtc2l6ZT0iMTMuMzMzMzMzMzMzMzMzMzM0IiB0ZXh0LWFuY2hvcj0ic3RhcnQiIGRvbWluYW50LWJhc2VsaW5lPSJjZW50cmFsIj5mYWN0b3IoY3lsKTwvdGV4dD48cGF0aCBkPSJNMjQ5LjI1IDM1MS4zNyBMMjY0LjM3IDM1MS4zNyBMMjY0LjM3IDM2Ni40OSBMMjQ5LjI1IDM2Ni40OSBaIiBmaWxsPSIjZmFmNWVhIiAvPjxjaXJjbGUgY3g9IjI1Ni44MSIgY3k9IjM1OC45MyIgcj0iNy41NiIgZmlsbD0iIzJmNDg1OCI+PC9jaXJjbGU+PHRleHQgeD0iMjEuMTY1MzU0MzMwNzA4NjYiIHk9IjEwLjIwNDcyNDQwOTQ0ODgzMSIgdHJhbnNmb3JtPSJtYXRyaXgoMSAwIDAgMSAyNDkuMjU0MTggMzQ4LjcyNTU2KSIgZmlsbD0iIzRhMzcxZiIgZmlsbC1vcGFjaXR5PSIxIiBmb250LWZhbWlseT0iJiMzOTtEZWphVnUgU2FucyYjMzk7LCBzYW5zLXNlcmlmIiBmb250LXNpemU9IjEyIiB0ZXh0LWFuY2hvcj0ic3RhcnQiIGRvbWluYW50LWJhc2VsaW5lPSJjZW50cmFsIj40PC90ZXh0PjxwYXRoIGQ9Ik0yOTEuMjcgMzUxLjM3IEwzMDYuMzkgMzUxLjM3IEwzMDYuMzkgMzY2LjQ5IEwyOTEuMjcgMzY2LjQ5IFoiIGZpbGw9IiNmYWY1ZWEiIC8+PGNpcmNsZSBjeD0iMjk4LjgzIiBjeT0iMzU4LjkzIiByPSI3LjU2IiBmaWxsPSIjMDA3MmIyIj48L2NpcmNsZT48dGV4dCB4PSIyMS4xNjUzNTQzMzA3MDg2NiIgeT0iMTAuMjA0NzI0NDA5NDQ4ODMxIiB0cmFuc2Zvcm09Im1hdHJpeCgxIDAgMCAxIDI5MS4yNzI5IDM0OC43MjU1NikiIGZpbGw9IiM0YTM3MWYiIGZpbGwtb3BhY2l0eT0iMSIgZm9udC1mYW1pbHk9IiYjMzk7RGVqYVZ1IFNhbnMmIzM5Oywgc2Fucy1zZXJpZiIgZm9udC1zaXplPSIxMiIgdGV4dC1hbmNob3I9InN0YXJ0IiBkb21pbmFudC1iYXNlbGluZT0iY2VudHJhbCI+NjwvdGV4dD48cGF0aCBkPSJNMzMzLjI5IDM1MS4zNyBMMzQ4LjQxIDM1MS4zNyBMMzQ4LjQxIDM2Ni40OSBMMzMzLjI5IDM2Ni40OSBaIiBmaWxsPSIjZmFmNWVhIiAvPjxjaXJjbGUgY3g9IjM0MC44NSIgY3k9IjM1OC45MyIgcj0iNy41NiIgZmlsbD0iIzAwOWU3MyI+PC9jaXJjbGU+PHRleHQgeD0iMjEuMTY1MzU0MzMwNzA4NjYiIHk9IjEwLjIwNDcyNDQwOTQ0ODgzMSIgdHJhbnNmb3JtPSJtYXRyaXgoMSAwIDAgMSAzMzMuMjkxNTYgMzQ4LjcyNTU2KSIgZmlsbD0iIzRhMzcxZiIgZmlsbC1vcGFjaXR5PSIxIiBmb250LWZhbWlseT0iJiMzOTtEZWphVnUgU2FucyYjMzk7LCBzYW5zLXNlcmlmIiBmb250LXNpemU9IjEyIiB0ZXh0LWFuY2hvcj0ic3RhcnQiIGRvbWluYW50LWJhc2VsaW5lPSJjZW50cmFsIj44PC90ZXh0PjwvZz48L2c+PC9nPjwvc3ZnPg==)

Since a theme is an ordinary verb in the pipe, it composes with
everything else and can be shared as a one-function package.

## 3. The interactivity contract

This is the seam that ties all three layers together, and the most
useful one to understand if you build tools on top. Interactivity is not
a feature of `vellumwidget` alone; it is a *contract* carried through
the scene:

- A `vellumplot` mark declares the reserved channels `tooltip`,
  `data_id`, `hover_group`, `hover_color`, and `selected_color`.
- Those are compiled onto the `vellum` grobs as their `key` (identity)
  and `meta` (the rest).
- `vellumwidget` reads them back out of the compiled scene (via
  [`vl_scene_model()`](https://r-vellum.github.io/vellum/reference/vl_scene_model.html))
  and wires up the widget.

The practical consequence: **you can make a bespoke `vellum` scene
interactive without touching `vellumwidget` at all**, just by attaching
`key` and `meta` to your grobs. Every primitive grob accepts them.

``` r

# a hand-built scene whose points are hoverable and selectable
s <- vl_scene(4, 3, bg = "white") |>
  vl_push(vl_viewport(xscale = c(0, 10), yscale = c(0, 10))) |>
  vl_draw(vl_points_grob(
    x = vl_unit(c(2, 5, 8), "native"),
    y = vl_unit(c(3, 7, 4), "native"),
    gp = vl_gpar(fill = "#6b4f2c"),
    key = c("a", "b", "c"),                     # identity for selection
    meta = list(tooltip = c("Alpha", "Beta", "Gamma"))
  ))

as_widget(s)   # tooltips and selection work, no vellumplot involved
```

Because the contract lives in the scene, a mark you invent in
`vellumplot` that sets `tooltip`/`data_id` becomes interactive in
`vellumwidget` automatically, and a grob you build in `vellum` that sets
`key`/`meta` does too. Neither end has to know about the other.

## 4. Teach the ecosystem about your object

The deepest seam is
[`as_vellum_scene()`](https://r-vellum.github.io/vellum/reference/as_vellum_scene.html),
the S7 generic that every consumer calls to turn *something* into a
renderable scene. `vellumplot` registers a method for its plot spec;
that is how
[`vl_render()`](https://r-vellum.github.io/vellum/reference/vl_scene.html)
and `as_widget()` accept a `vellumplot` plot at all. If you have your
own object (a model, a spatial structure, a domain-specific plot type),
you can register a method that compiles it into a `vellum` scene, and
from that moment it renders and becomes interactive through the same
machinery as everything else.

``` r

library(S7)

# a tiny custom object
my_plot <- function(data) structure(list(data = data), class = "my_plot")

# teach the ecosystem how to compile it into a vellum scene
method(as_vellum_scene, new_S3_class("my_plot")) <- function(x, ...) {
  vl_scene(4, 3, bg = "white") |>
    vl_push(vl_viewport(xscale = range(x$data$x), yscale = range(x$data$y))) |>
    vl_draw(vl_points_grob(vl_unit(x$data$x, "native"), vl_unit(x$data$y, "native"),
                     gp = vl_gpar(fill = "#6b4f2c")))
}

p <- my_plot(data.frame(x = 1:10, y = (1:10)^2))

vl_render(p, "custom.png")   # works: vl_render() compiles via as_vellum_scene()
as_widget(p)              # works: vellumwidget compiles via the same seam
```

Registering that one method is what makes
[`vl_render()`](https://r-vellum.github.io/vellum/reference/vl_scene.html),
`render_plot()`, and `as_widget()` all accept your object; they never
see `my_plot`, only the scene it compiles to.

## The picture

The four seams line up with the four layers of reuse:

| you want to reuse | the seam | where it lives |
|----|----|----|
| a piece of drawing | a function returning grobs | `vellum` |
| a look | a function applying `theme()`/`set_theme()` | `vellumplot` |
| interactivity | `key`/`meta` on grobs; `tooltip`/`data_id` on marks | the scene contract |
| a whole new plot type | an [`as_vellum_scene()`](https://r-vellum.github.io/vellum/reference/as_vellum_scene.html) method | the compiler seam |

Each is independent: a composite grob needs no theme, a theme needs no
custom object, and a custom object gets rendering and interactivity for
free the moment it can produce a scene. That independence is the point
of splitting the ecosystem into layers. See [the vellum
ecosystem](https://r-vellum.github.io/vellumverse/articles/ecosystem.md)
and [vellum’s design
principles](https://r-vellum.github.io/vellumverse/articles/design-principles.md)
for the reasoning behind the split.
