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
[`datashade()`](https://r-vellum.github.io/vellum/reference/datashade.html)
is exactly this: it returns one `raster_grob`, and a function that
returns a grob is a first-class primitive that drops straight into
[`draw()`](https://r-vellum.github.io/vellum/reference/vl_scene.html),
inherits graphical parameters from its viewport, and renders to every
backend.

The second, for drawing that is more than one primitive, is a **scene
helper**: a function that takes a scene, draws into it, and returns the
scene. Because
[`draw()`](https://r-vellum.github.io/vellum/reference/vl_scene.html)
takes one grob at a time, this is how you compose several primitives
into a reusable unit that still chains in a pipe:

``` r

# a labelled marker: a filled circle with text centred on it
marker <- function(scene, x, y, label, fill = "#6b4f2c") {
  scene |>
    draw(circle_grob(x = x, y = y, r = 0.06, gp = vl_gpar(fill = fill, col = NA))) |>
    draw(text_grob(label, x = x, y = y,
                   gp = vl_gpar(col = "white", fontface = "bold", fontsize = 12)))
}

vl_scene(4, 2, bg = "white") |>
  marker(0.25, 0.5, "A") |>
  marker(0.5, 0.5, "B", fill = "#8a7350") |>
  marker(0.75, 0.5, "C")
```

![](extending-the-ecosystem_files/figure-html/composite-1.png)

Scene-in, scene-out means your helper composes with
[`draw()`](https://r-vellum.github.io/vellum/reference/vl_scene.html),
[`push()`](https://r-vellum.github.io/vellum/reference/vl_scene.html),
and [`pop()`](https://r-vellum.github.io/vellum/reference/vl_scene.html)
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

![](data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHdpZHRoPSIxMDAlIiBoZWlnaHQ9IjEwMCUiIHN0eWxlPSJ3aWR0aDoxMDAlIiB2aWV3Ym94PSIwIDAgNTc2IDM4NCIgcm9sZT0iaW1nIiBhcmlhLWxhYmVsbGVkYnk9InZsN2U5NzliYTItZCI+PGRlc2MgaWQ9InZsN2U5NzliYTItZCI+QSBzY2F0dGVyIHBsb3QuIEl0IHBsb3RzIG1wZyAodmVydGljYWwgYXhpcykgYWdhaW5zdCB3dCAoaG9yaXpvbnRhbCBheGlzKSwgd2hlcmUgY29sb3VyIHNob3dzIGZhY3RvcihjeWwpLiBCYXNlZCBvbiAzMiBvYnNlcnZhdGlvbnMuPC9kZXNjPjxkZWZzPjxjbGlwcGF0aCBpZD0idmw3ZTk3OWJhMi1jMCIgY2xpcHBhdGh1bml0cz0idXNlclNwYWNlT25Vc2UiPjxwYXRoIGQ9Ik02OS4zNTE4Njc2NzU3ODEyNSAyMC43ODc0MDExOTkzNDA4MiBMNTU1LjIxMjU5NjAyMjIzNzkgMjAuNzg3NDAxMTk5MzQwODIgTDU1NS4yMTI1OTYwMjIyMzc5IDI2MC4zMzUxMzc0MTk4MTMzIEw2OS4zNTE4Njc2NzU3ODEyNSAyNjAuMzM1MTM3NDE5ODEzMyBaIiAvPjwvY2xpcHBhdGg+PC9kZWZzPjxyZWN0IHdpZHRoPSI1NzYiIGhlaWdodD0iMzg0IiBmaWxsPSIjZmZmZmZmIiBmaWxsLW9wYWNpdHk9IjEiIC8+PGcgZGF0YS12ZWxsdW0tcGFuZWw9InBsb3QiPjxnIGRhdGEtdmVsbHVtLXBhbmVsPSJwbG90LWJhY2tncm91bmQiPjxnIHJvbGU9InByZXNlbnRhdGlvbiI+PHBhdGggZD0iTTAgMCBMNTc2IDAgTDU3NiAzODQgTDAgMzg0IFoiIGZpbGw9IiNmZmZmZmYiIC8+PC9nPjwvZz48ZyBkYXRhLXZlbGx1bS1wYW5lbD0icGFuZWwtYXJlYSI+PGcgZGF0YS12ZWxsdW0tcGFuZWw9InBhbmVsLTEtMSIgY2xpcC1wYXRoPSJ1cmwoI3ZsN2U5NzliYTItYzApIj48ZyBkYXRhLXZlbGx1bS1wYW49InBhbmVsLTEtMSI+PHBhdGggZD0iTTY5LjM1IDIwLjc5IEw1NTUuMjEgMjAuNzkgTDU1NS4yMSAyNjAuMzQgTDY5LjM1IDI2MC4zNCBaIiBmaWxsPSIjZmFmNWVhIiAvPjxnIHJvbGU9ImdyaWQiPjxwYXRoIGQ9Ik04OS45NyAyNjAuMzQgTDg5Ljk3IDIwLjc5IE0yMDIuOSAyNjAuMzQgTDIwMi45IDIwLjc5IE0zMTUuODQgMjYwLjM0IEwzMTUuODQgMjAuNzkgTTQyOC43OCAyNjAuMzQgTDQyOC43OCAyMC43OSBNNTQxLjcxIDI2MC4zNCBMNTQxLjcxIDIwLjc5IiBmaWxsPSJub25lIiBzdHJva2U9IiNlNmRjYzQiIHN0cm9rZS13aWR0aD0iMC41IiBzdHJva2UtbGluZWNhcD0icm91bmQiIHN0cm9rZS1saW5lam9pbj0icm91bmQiIC8+PC9nPjxnIHJvbGU9ImdyaWQiPjxwYXRoIGQ9Ik02OS4zNSAyNzYuMzIgTDU1NS4yMSAyNzYuMzIgTTY5LjM1IDIyOS45OSBMNTU1LjIxIDIyOS45OSBNNjkuMzUgMTgzLjY1IEw1NTUuMjEgMTgzLjY1IE02OS4zNSAxMzcuMzIgTDU1NS4yMSAxMzcuMzIgTTY5LjM1IDkwLjk4IEw1NTUuMjEgOTAuOTggTTY5LjM1IDQ0LjY1IEw1NTUuMjEgNDQuNjUgTTY5LjM1IC0xLjY4IEw1NTUuMjEgLTEuNjgiIGZpbGw9Im5vbmUiIHN0cm9rZT0iI2U2ZGNjNCIgc3Ryb2tlLXdpZHRoPSIwLjUiIHN0cm9rZS1saW5lY2FwPSJyb3VuZCIgc3Ryb2tlLWxpbmVqb2luPSJyb3VuZCIgLz48L2c+PGcgcm9sZT0iZ3JpZCI+PHBhdGggZD0iTTE0Ni40NCAyNjAuMzQgTDE0Ni40NCAyMC43OSBNMjU5LjM3IDI2MC4zNCBMMjU5LjM3IDIwLjc5IE0zNzIuMzEgMjYwLjM0IEwzNzIuMzEgMjAuNzkgTTQ4NS4yNCAyNjAuMzQgTDQ4NS4yNCAyMC43OSIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZTZkY2M0IiBzdHJva2Utd2lkdGg9IjEiIHN0cm9rZS1saW5lY2FwPSJyb3VuZCIgc3Ryb2tlLWxpbmVqb2luPSJyb3VuZCIgLz48L2c+PGcgcm9sZT0iZ3JpZCI+PHBhdGggZD0iTTY5LjM1IDI1My4xNSBMNTU1LjIxIDI1My4xNSBNNjkuMzUgMjA2LjgyIEw1NTUuMjEgMjA2LjgyIE02OS4zNSAxNjAuNDggTDU1NS4yMSAxNjAuNDggTTY5LjM1IDExNC4xNSBMNTU1LjIxIDExNC4xNSBNNjkuMzUgNjcuODIgTDU1NS4yMSA2Ny44MiBNNjkuMzUgMjEuNDggTDU1NS4yMSAyMS40OCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZTZkY2M0IiBzdHJva2Utd2lkdGg9IjEiIHN0cm9rZS1saW5lY2FwPSJyb3VuZCIgc3Ryb2tlLWxpbmVqb2luPSJyb3VuZCIgLz48L2c+PGcgZGF0YS12ZWxsdW0taWQ9ImxheWVyLTEtcG9pbnQtZzEiIHJvbGU9InByZXNlbnRhdGlvbiI+PGNpcmNsZSBjeD0iMjE2LjQ2IiBjeT0iMTUxLjIyIiByPSIzLjc4IiBmaWxsPSIjMDA3MmIyIiBzdHJva2U9IiMwMDcyYjIiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PGNpcmNsZSBjeD0iMjQ1LjI1IiBjeT0iMTUxLjIyIiByPSIzLjc4IiBmaWxsPSIjMDA3MmIyIiBzdHJva2U9IiMwMDcyYjIiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PGNpcmNsZSBjeD0iMTgyLjU4IiBjeT0iMTM0LjU0IiByPSIzLjc4IiBmaWxsPSIjMmY0ODU4IiBzdHJva2U9IiMyZjQ4NTgiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PGNpcmNsZSBjeD0iMjgzLjY1IiBjeT0iMTQ3LjUxIiByPSIzLjc4IiBmaWxsPSIjMDA3MmIyIiBzdHJva2U9IiMwMDcyYjIiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PGNpcmNsZSBjeD0iMzA5LjA2IiBjeT0iMTcyLjUzIiByPSIzLjc4IiBmaWxsPSIjMDA5ZTczIiBzdHJva2U9IiMwMDllNzMiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PGNpcmNsZSBjeD0iMzExLjMyIiBjeT0iMTc4LjA5IiByPSIzLjc4IiBmaWxsPSIjMDA3MmIyIiBzdHJva2U9IiMwMDcyYjIiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PGNpcmNsZSBjeD0iMzIzLjc1IiBjeT0iMjEzLjMxIiByPSIzLjc4IiBmaWxsPSIjMDA5ZTczIiBzdHJva2U9IiMwMDllNzMiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PGNpcmNsZSBjeD0iMjgwLjgzIiBjeT0iMTE5LjcxIiByPSIzLjc4IiBmaWxsPSIjMmY0ODU4IiBzdHJva2U9IiMyZjQ4NTgiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PGNpcmNsZSBjeD0iMjc2LjMxIiBjeT0iMTM0LjU0IiByPSIzLjc4IiBmaWxsPSIjMmY0ODU4IiBzdHJva2U9IiMyZjQ4NTgiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PGNpcmNsZSBjeD0iMzA5LjA2IiBjeT0iMTY3LjkiIHI9IjMuNzgiIGZpbGw9IiMwMDcyYjIiIHN0cm9rZT0iIzAwNzJiMiIgc3Ryb2tlLXdpZHRoPSIxIj48L2NpcmNsZT48Y2lyY2xlIGN4PSIzMDkuMDYiIGN5PSIxODAuODciIHI9IjMuNzgiIGZpbGw9IiMwMDcyYjIiIHN0cm9rZT0iIzAwNzJiMiIgc3Ryb2tlLXdpZHRoPSIxIj48L2NpcmNsZT48Y2lyY2xlIGN4PSIzODAuMjEiIGN5PSIxOTMuODUiIHI9IjMuNzgiIGZpbGw9IiMwMDllNzMiIHN0cm9rZT0iIzAwOWU3MyIgc3Ryb2tlLXdpZHRoPSIxIj48L2NpcmNsZT48Y2lyY2xlIGN4PSIzNDEuODEiIGN5PSIxODUuNTEiIHI9IjMuNzgiIGZpbGw9IiMwMDllNzMiIHN0cm9rZT0iIzAwOWU3MyIgc3Ryb2tlLXdpZHRoPSIxIj48L2NpcmNsZT48Y2lyY2xlIGN4PSIzNDcuNDYiIGN5PSIyMDQuOTciIHI9IjMuNzgiIGZpbGw9IiMwMDllNzMiIHN0cm9rZT0iIzAwOWU3MyIgc3Ryb2tlLXdpZHRoPSIxIj48L2NpcmNsZT48Y2lyY2xlIGN4PSI1MTMuNDgiIGN5PSIyNDkuNDUiIHI9IjMuNzgiIGZpbGw9IiMwMDllNzMiIHN0cm9rZT0iIzAwOWU3MyIgc3Ryb2tlLXdpZHRoPSIxIj48L2NpcmNsZT48Y2lyY2xlIGN4PSI1MzMuMTMiIGN5PSIyNDkuNDUiIHI9IjMuNzgiIGZpbGw9IiMwMDllNzMiIHN0cm9rZT0iIzAwOWU3MyIgc3Ryb2tlLXdpZHRoPSIxIj48L2NpcmNsZT48Y2lyY2xlIGN4PSI1MjQuMjEiIGN5PSIyMDkuNiIgcj0iMy43OCIgZmlsbD0iIzAwOWU3MyIgc3Ryb2tlPSIjMDA5ZTczIiBzdHJva2Utd2lkdGg9IjEiPjwvY2lyY2xlPjxjaXJjbGUgY3g9IjE2OS4wMiIgY3k9IjQ1LjU4IiByPSIzLjc4IiBmaWxsPSIjMmY0ODU4IiBzdHJva2U9IiMyZjQ4NTgiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PGNpcmNsZSBjeD0iMTAyLjk2IiBjeT0iNjQuMTEiIHI9IjMuNzgiIGZpbGw9IiMyZjQ4NTgiIHN0cm9rZT0iIzJmNDg1OCIgc3Ryb2tlLXdpZHRoPSIxIj48L2NpcmNsZT48Y2lyY2xlIGN4PSIxMjcuOCIgY3k9IjMxLjY4IiByPSIzLjc4IiBmaWxsPSIjMmY0ODU4IiBzdHJva2U9IiMyZjQ4NTgiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PGNpcmNsZSBjeD0iMTk4Ljk1IiBjeT0iMTQ2LjU4IiByPSIzLjc4IiBmaWxsPSIjMmY0ODU4IiBzdHJva2U9IiMyZjQ4NTgiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PGNpcmNsZSBjeD0iMzE4LjEiIGN5PSIyMDIuMTkiIHI9IjMuNzgiIGZpbGw9IiMwMDllNzMiIHN0cm9rZT0iIzAwOWU3MyIgc3Ryb2tlLXdpZHRoPSIxIj48L2NpcmNsZT48Y2lyY2xlIGN4PSIzMDguNSIgY3k9IjIwNC45NyIgcj0iMy43OCIgZmlsbD0iIzAwOWU3MyIgc3Ryb2tlPSIjMDA5ZTczIiBzdHJva2Utd2lkdGg9IjEiPjwvY2lyY2xlPjxjaXJjbGUgY3g9IjM1NC4yNCIgY3k9IjIyMi41NyIgcj0iMy43OCIgZmlsbD0iIzAwOWU3MyIgc3Ryb2tlPSIjMDA5ZTczIiBzdHJva2Utd2lkdGg9IjEiPjwvY2lyY2xlPjxjaXJjbGUgY3g9IjM1NC44IiBjeT0iMTY3LjkiIHI9IjMuNzgiIGZpbGw9IiMwMDllNzMiIHN0cm9rZT0iIzAwOWU3MyIgc3Ryb2tlLXdpZHRoPSIxIj48L2NpcmNsZT48Y2lyY2xlIGN4PSIxMzkuMSIgY3k9IjkyLjg0IiByPSIzLjc4IiBmaWxsPSIjMmY0ODU4IiBzdHJva2U9IiMyZjQ4NTgiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PGNpcmNsZSBjeD0iMTYyLjI1IiBjeT0iMTA0Ljg4IiByPSIzLjc4IiBmaWxsPSIjMmY0ODU4IiBzdHJva2U9IiMyZjQ4NTgiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PGNpcmNsZSBjeD0iOTEuNDQiIGN5PSI2NC4xMSIgcj0iMy43OCIgZmlsbD0iIzJmNDg1OCIgc3Ryb2tlPSIjMmY0ODU4IiBzdHJva2Utd2lkdGg9IjEiPjwvY2lyY2xlPjxjaXJjbGUgY3g9IjI3OC41NyIgY3k9IjE5OS40MSIgcj0iMy43OCIgZmlsbD0iIzAwOWU3MyIgc3Ryb2tlPSIjMDA5ZTczIiBzdHJva2Utd2lkdGg9IjEiPjwvY2lyY2xlPjxjaXJjbGUgY3g9IjIzMy40IiBjeT0iMTYzLjI3IiByPSIzLjc4IiBmaWxsPSIjMDA3MmIyIiBzdHJva2U9IiMwMDcyYjIiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PGNpcmNsZSBjeD0iMzIzLjc1IiBjeT0iMjA2LjgyIiByPSIzLjc4IiBmaWxsPSIjMDA5ZTczIiBzdHJva2U9IiMwMDllNzMiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PGNpcmNsZSBjeD0iMjM0LjUzIiBjeT0iMTQ3LjUxIiByPSIzLjc4IiBmaWxsPSIjMmY0ODU4IiBzdHJva2U9IiMyZjQ4NTgiIHN0cm9rZS13aWR0aD0iMSI+PC9jaXJjbGU+PC9nPjwvZz48L2c+PGcgZGF0YS12ZWxsdW0tcGFuZWw9ImF4aXMteS0xIj48ZyByb2xlPSJwcmVzZW50YXRpb24iPjxwYXRoIGQ9Ik02OS4zNSAyNTMuMTUgTDYzLjY4IDI1My4xNSBNNjkuMzUgMjA2LjgyIEw2My42OCAyMDYuODIgTTY5LjM1IDE2MC40OCBMNjMuNjggMTYwLjQ4IE02OS4zNSAxMTQuMTUgTDYzLjY4IDExNC4xNSBNNjkuMzUgNjcuODIgTDYzLjY4IDY3LjgyIE02OS4zNSAyMS40OCBMNjMuNjggMjEuNDgiIGZpbGw9Im5vbmUiIHN0cm9rZT0iIzMzMzMzMyIgc3Ryb2tlLXdpZHRoPSIxIiBzdHJva2UtbGluZWNhcD0iYnV0dCIgc3Ryb2tlLWxpbmVqb2luPSJyb3VuZCIgLz48L2c+PHRleHQgeD0iMTcuODk1NjY5MjkxMzM4NTc4IiB5PSIyMzIuMzY1OTM3NTUyMzUzODQiIHRyYW5zZm9ybT0ibWF0cml4KDEgMCAwIDEgNDMuMTQxMjQgMjAuNzg3NDAxKSIgZmlsbD0iIzRhMzcxZiIgZmlsbC1vcGFjaXR5PSIxIiBmb250LWZhbWlseT0iJiMzOTtEZWphVnUgU2FucyYjMzk7LCBzYW5zLXNlcmlmIiBmb250LXNpemU9IjEyIiB0ZXh0LWFuY2hvcj0iZW5kIiBkb21pbmFudC1iYXNlbGluZT0iY2VudHJhbCI+MTA8L3RleHQ+PHRleHQgeD0iMTcuODk1NjY5MjkxMzM4NTc4IiB5PSIxODYuMDMxNzUyNTk2NzQ5ODciIHRyYW5zZm9ybT0ibWF0cml4KDEgMCAwIDEgNDMuMTQxMjQgMjAuNzg3NDAxKSIgZmlsbD0iIzRhMzcxZiIgZmlsbC1vcGFjaXR5PSIxIiBmb250LWZhbWlseT0iJiMzOTtEZWphVnUgU2FucyYjMzk7LCBzYW5zLXNlcmlmIiBmb250LXNpemU9IjEyIiB0ZXh0LWFuY2hvcj0iZW5kIiBkb21pbmFudC1iYXNlbGluZT0iY2VudHJhbCI+MTU8L3RleHQ+PHRleHQgeD0iMTcuODk1NjY5MjkxMzM4NTc4IiB5PSIxMzkuNjk3NTY3NjQxMTQ1OTIiIHRyYW5zZm9ybT0ibWF0cml4KDEgMCAwIDEgNDMuMTQxMjQgMjAuNzg3NDAxKSIgZmlsbD0iIzRhMzcxZiIgZmlsbC1vcGFjaXR5PSIxIiBmb250LWZhbWlseT0iJiMzOTtEZWphVnUgU2FucyYjMzk7LCBzYW5zLXNlcmlmIiBmb250LXNpemU9IjEyIiB0ZXh0LWFuY2hvcj0iZW5kIiBkb21pbmFudC1iYXNlbGluZT0iY2VudHJhbCI+MjA8L3RleHQ+PHRleHQgeD0iMTcuODk1NjY5MjkxMzM4NTc4IiB5PSI5My4zNjMzODI2ODU1NDE5NSIgdHJhbnNmb3JtPSJtYXRyaXgoMSAwIDAgMSA0My4xNDEyNCAyMC43ODc0MDEpIiBmaWxsPSIjNGEzNzFmIiBmaWxsLW9wYWNpdHk9IjEiIGZvbnQtZmFtaWx5PSImIzM5O0RlamFWdSBTYW5zJiMzOTssIHNhbnMtc2VyaWYiIGZvbnQtc2l6ZT0iMTIiIHRleHQtYW5jaG9yPSJlbmQiIGRvbWluYW50LWJhc2VsaW5lPSJjZW50cmFsIj4yNTwvdGV4dD48dGV4dCB4PSIxNy44OTU2NjkyOTEzMzg1NzgiIHk9IjQ3LjAyOTE5NzcyOTkzODAwNSIgdHJhbnNmb3JtPSJtYXRyaXgoMSAwIDAgMSA0My4xNDEyNCAyMC43ODc0MDEpIiBmaWxsPSIjNGEzNzFmIiBmaWxsLW9wYWNpdHk9IjEiIGZvbnQtZmFtaWx5PSImIzM5O0RlamFWdSBTYW5zJiMzOTssIHNhbnMtc2VyaWYiIGZvbnQtc2l6ZT0iMTIiIHRleHQtYW5jaG9yPSJlbmQiIGRvbWluYW50LWJhc2VsaW5lPSJjZW50cmFsIj4zMDwvdGV4dD48dGV4dCB4PSIxNy44OTU2NjkyOTEzMzg1NzgiIHk9IjAuNjk1MDEyNzc0MzM0MDAzMyIgdHJhbnNmb3JtPSJtYXRyaXgoMSAwIDAgMSA0My4xNDEyNCAyMC43ODc0MDEpIiBmaWxsPSIjNGEzNzFmIiBmaWxsLW9wYWNpdHk9IjEiIGZvbnQtZmFtaWx5PSImIzM5O0RlamFWdSBTYW5zJiMzOTssIHNhbnMtc2VyaWYiIGZvbnQtc2l6ZT0iMTIiIHRleHQtYW5jaG9yPSJlbmQiIGRvbWluYW50LWJhc2VsaW5lPSJjZW50cmFsIj4zNTwvdGV4dD48L2c+PGcgZGF0YS12ZWxsdW0tcGFuZWw9ImF4aXMteC0zIj48ZyByb2xlPSJwcmVzZW50YXRpb24iPjxwYXRoIGQ9Ik0xNDYuNDQgMjYwLjM0IEwxNDYuNDQgMjY2IE0yNTkuMzcgMjYwLjM0IEwyNTkuMzcgMjY2IE0zNzIuMzEgMjYwLjM0IEwzNzIuMzEgMjY2IE00ODUuMjQgMjYwLjM0IEw0ODUuMjQgMjY2IiBmaWxsPSJub25lIiBzdHJva2U9IiMzMzMzMzMiIHN0cm9rZS13aWR0aD0iMSIgc3Ryb2tlLWxpbmVjYXA9ImJ1dHQiIHN0cm9rZS1saW5lam9pbj0icm91bmQiIC8+PC9nPjx0ZXh0IHg9Ijc3LjA4NDI3MDUwMzQ0NTc4IiB5PSI4LjMxNDk2MDYyOTkyMTI2IiB0cmFuc2Zvcm09Im1hdHJpeCgxIDAgMCAxIDY5LjM1MTg3IDI2MC4zMzUxNCkiIGZpbGw9IiM0YTM3MWYiIGZpbGwtb3BhY2l0eT0iMSIgZm9udC1mYW1pbHk9IiYjMzk7RGVqYVZ1IFNhbnMmIzM5Oywgc2Fucy1zZXJpZiIgZm9udC1zaXplPSIxMiIgdGV4dC1hbmNob3I9Im1pZGRsZSIgZG9taW5hbnQtYmFzZWxpbmU9InRleHQtYmVmb3JlLWVkZ2UiPjI8L3RleHQ+PHRleHQgeD0iMTkwLjAxOTk4MjkxMDUxNTk4IiB5PSI4LjMxNDk2MDYyOTkyMTI2IiB0cmFuc2Zvcm09Im1hdHJpeCgxIDAgMCAxIDY5LjM1MTg3IDI2MC4zMzUxNCkiIGZpbGw9IiM0YTM3MWYiIGZpbGwtb3BhY2l0eT0iMSIgZm9udC1mYW1pbHk9IiYjMzk7RGVqYVZ1IFNhbnMmIzM5Oywgc2Fucy1zZXJpZiIgZm9udC1zaXplPSIxMiIgdGV4dC1hbmNob3I9Im1pZGRsZSIgZG9taW5hbnQtYmFzZWxpbmU9InRleHQtYmVmb3JlLWVkZ2UiPjM8L3RleHQ+PHRleHQgeD0iMzAyLjk1NTY5NTMxNzU4NjE2IiB5PSI4LjMxNDk2MDYyOTkyMTI2IiB0cmFuc2Zvcm09Im1hdHJpeCgxIDAgMCAxIDY5LjM1MTg3IDI2MC4zMzUxNCkiIGZpbGw9IiM0YTM3MWYiIGZpbGwtb3BhY2l0eT0iMSIgZm9udC1mYW1pbHk9IiYjMzk7RGVqYVZ1IFNhbnMmIzM5Oywgc2Fucy1zZXJpZiIgZm9udC1zaXplPSIxMiIgdGV4dC1hbmNob3I9Im1pZGRsZSIgZG9taW5hbnQtYmFzZWxpbmU9InRleHQtYmVmb3JlLWVkZ2UiPjQ8L3RleHQ+PHRleHQgeD0iNDE1Ljg5MTQwNzcyNDY1NjM1IiB5PSI4LjMxNDk2MDYyOTkyMTI2IiB0cmFuc2Zvcm09Im1hdHJpeCgxIDAgMCAxIDY5LjM1MTg3IDI2MC4zMzUxNCkiIGZpbGw9IiM0YTM3MWYiIGZpbGwtb3BhY2l0eT0iMSIgZm9udC1mYW1pbHk9IiYjMzk7RGVqYVZ1IFNhbnMmIzM5Oywgc2Fucy1zZXJpZiIgZm9udC1zaXplPSIxMiIgdGV4dC1hbmNob3I9Im1pZGRsZSIgZG9taW5hbnQtYmFzZWxpbmU9InRleHQtYmVmb3JlLWVkZ2UiPjU8L3RleHQ+PC9nPjxnIGRhdGEtdmVsbHVtLXBhbmVsPSJheGlzLXRpdGxlLXkiPjx0ZXh0IHg9IjExLjE3NjkxOTI5MTMzODU4NSIgeT0iMTE5Ljc3Mzg2ODExMDIzNjI0IiB0cmFuc2Zvcm09Im1hdHJpeCgxIDAgMCAxIDIwLjc4NzQwMSAyMC43ODc0MDEpIHJvdGF0ZSgtOTAgMTEuMTc2OTE5MjkxMzM4NTg1IDExOS43NzM4NjgxMTAyMzYyNCkiIGZpbGw9IiMwMDAwMDAiIGZpbGwtb3BhY2l0eT0iMSIgZm9udC1mYW1pbHk9IiYjMzk7RGVqYVZ1IFNhbnMmIzM5Oywgc2Fucy1zZXJpZiIgZm9udC1zaXplPSIxNC42NjY2NjY2NjY2NjY2NjYiIHRleHQtYW5jaG9yPSJtaWRkbGUiIGRvbWluYW50LWJhc2VsaW5lPSJjZW50cmFsIj5tcGc8L3RleHQ+PC9nPjxnIGRhdGEtdmVsbHVtLXBhbmVsPSJheGlzLXRpdGxlLXgiPjx0ZXh0IHg9IjI0Mi45MzAzNjQxNzMyMjgzNiIgeT0iMTEuMTc2OTE5MjkxMzM4NTc4IiB0cmFuc2Zvcm09Im1hdHJpeCgxIDAgMCAxIDY5LjM1MTg3IDI4NS4yNzQ5MykiIGZpbGw9IiMwMDAwMDAiIGZpbGwtb3BhY2l0eT0iMSIgZm9udC1mYW1pbHk9IiYjMzk7RGVqYVZ1IFNhbnMmIzM5Oywgc2Fucy1zZXJpZiIgZm9udC1zaXplPSIxNC42NjY2NjY2NjY2NjY2NjYiIHRleHQtYW5jaG9yPSJtaWRkbGUiIGRvbWluYW50LWJhc2VsaW5lPSJjZW50cmFsIj53dDwvdGV4dD48L2c+PGcgZGF0YS12ZWxsdW0tcGFuZWw9ImxlZ2VuZCI+PHRleHQgeD0iMCIgeT0iMTIuMDMzNzU5ODQyNTE5Njg0IiB0cmFuc2Zvcm09Im1hdHJpeCgxIDAgMCAxIDI0OS4yNTQxOCAzMTUuMTg3ODQpIiBmaWxsPSIjMDAwMDAwIiBmaWxsLW9wYWNpdHk9IjEiIGZvbnQtZmFtaWx5PSImIzM5O0RlamFWdSBTYW5zJiMzOTssIHNhbnMtc2VyaWYiIGZvbnQtc2l6ZT0iMTMuMzMzMzMzMzMzMzMzMzM0IiB0ZXh0LWFuY2hvcj0ic3RhcnQiIGRvbWluYW50LWJhc2VsaW5lPSJjZW50cmFsIj5mYWN0b3IoY3lsKTwvdGV4dD48Y2lyY2xlIGN4PSIyNTYuODEiIGN5PSIzNDUuNDUiIHI9IjcuNTYiIGZpbGw9IiMyZjQ4NTgiPjwvY2lyY2xlPjx0ZXh0IHg9IjIxLjE2NTM1NDMzMDcwODY2IiB5PSIxMC4yMDQ3MjQ0MDk0NDg4MzEiIHRyYW5zZm9ybT0ibWF0cml4KDEgMCAwIDEgMjQ5LjI1NDE4IDMzNS4yNDQxKSIgZmlsbD0iIzRhMzcxZiIgZmlsbC1vcGFjaXR5PSIxIiBmb250LWZhbWlseT0iJiMzOTtEZWphVnUgU2FucyYjMzk7LCBzYW5zLXNlcmlmIiBmb250LXNpemU9IjEyIiB0ZXh0LWFuY2hvcj0ic3RhcnQiIGRvbWluYW50LWJhc2VsaW5lPSJjZW50cmFsIj40PC90ZXh0PjxjaXJjbGUgY3g9IjI5OC44MyIgY3k9IjM0NS40NSIgcj0iNy41NiIgZmlsbD0iIzAwNzJiMiI+PC9jaXJjbGU+PHRleHQgeD0iMjEuMTY1MzU0MzMwNzA4NjYiIHk9IjEwLjIwNDcyNDQwOTQ0ODgzMSIgdHJhbnNmb3JtPSJtYXRyaXgoMSAwIDAgMSAyOTEuMjcyOSAzMzUuMjQ0MSkiIGZpbGw9IiM0YTM3MWYiIGZpbGwtb3BhY2l0eT0iMSIgZm9udC1mYW1pbHk9IiYjMzk7RGVqYVZ1IFNhbnMmIzM5Oywgc2Fucy1zZXJpZiIgZm9udC1zaXplPSIxMiIgdGV4dC1hbmNob3I9InN0YXJ0IiBkb21pbmFudC1iYXNlbGluZT0iY2VudHJhbCI+NjwvdGV4dD48Y2lyY2xlIGN4PSIzNDAuODUiIGN5PSIzNDUuNDUiIHI9IjcuNTYiIGZpbGw9IiMwMDllNzMiPjwvY2lyY2xlPjx0ZXh0IHg9IjIxLjE2NTM1NDMzMDcwODY2IiB5PSIxMC4yMDQ3MjQ0MDk0NDg4MzEiIHRyYW5zZm9ybT0ibWF0cml4KDEgMCAwIDEgMzMzLjI5MTU2IDMzNS4yNDQxKSIgZmlsbD0iIzRhMzcxZiIgZmlsbC1vcGFjaXR5PSIxIiBmb250LWZhbWlseT0iJiMzOTtEZWphVnUgU2FucyYjMzk7LCBzYW5zLXNlcmlmIiBmb250LXNpemU9IjEyIiB0ZXh0LWFuY2hvcj0ic3RhcnQiIGRvbWluYW50LWJhc2VsaW5lPSJjZW50cmFsIj44PC90ZXh0PjwvZz48L2c+PC9nPjwvc3ZnPg==)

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
  [`scene_model()`](https://r-vellum.github.io/vellum/reference/scene_model.html))
  and wires up the widget.

The practical consequence: **you can make a bespoke `vellum` scene
interactive without touching `vellumwidget` at all**, just by attaching
`key` and `meta` to your grobs. Every primitive grob accepts them.

``` r

# a hand-built scene whose points are hoverable and selectable
s <- vl_scene(4, 3, bg = "white") |>
  push(vl_viewport(xscale = c(0, 10), yscale = c(0, 10))) |>
  draw(points_grob(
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
[`render()`](https://r-vellum.github.io/vellum/reference/vl_scene.html)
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
    push(vl_viewport(xscale = range(x$data$x), yscale = range(x$data$y))) |>
    draw(points_grob(vl_unit(x$data$x, "native"), vl_unit(x$data$y, "native"),
                     gp = vl_gpar(fill = "#6b4f2c")))
}

p <- my_plot(data.frame(x = 1:10, y = (1:10)^2))

render(p, "custom.png")   # works: render() compiles via as_vellum_scene()
as_widget(p)              # works: vellumwidget compiles via the same seam
```

Registering that one method is what makes
[`render()`](https://r-vellum.github.io/vellum/reference/vl_scene.html),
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
