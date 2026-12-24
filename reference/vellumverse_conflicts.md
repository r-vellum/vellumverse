# Conflicts between the vellum ecosystem and other packages

`vellumverse_conflicts()` lists every function exported by a core
vellum-ecosystem package that is masked by, or masks, a function of the
same name attached elsewhere on the search path. It is the equivalent of
`tidyverse::tidyverse_conflicts()`, and is also reported automatically
when `vellumverse` is attached.

## Usage

``` r
vellumverse_conflicts()
```

## Value

An S3 object of class `"vellumverse_conflicts"`, a named list with one
entry per conflicted function: its `name`, the `pkgs` that export it (in
search-path order), `family`, `TRUE` when every one of those packages
belongs to the vellum ecosystem, and `deprecated`, the package among
`pkgs` whose function is a deprecated vellum alias (empty when none is).
Has a print method.

## Details

Overlaps *within* the ecosystem (a vellumplot function masking a vellum
function of the same name that does something different) are by design:
they are summarised on a single line rather than listed as conflicts.
Identical re-exports are not reported at all. vellum's deprecated
aliases (`describe()`, `render()`, `spread()`, ...; see
[vellum-deprecated](https://r-vellum.github.io/vellum/reference/vellum-deprecated.html))
stay exported for one release so old code keeps working: a clash between
one and another ecosystem package is not reported, but one with a
package outside the ecosystem is, with the alias marked `(deprecated)`
(for example `vellum::spread (deprecated) masks tidyr`), since it still
decides which function a call reaches until vellum removes it.

The report printed by
[`library(vellumverse)`](https://r-vellum.github.io/vellumverse/) counts
a package that masks more than five functions of another package on one
line (for example "vellumplot masks 150 functions from ggplot2"), so the
conflicts that are easy to miss stay visible. Printing
`vellumverse_conflicts()` lists every function.

## Examples

``` r
vellumverse_conflicts()
#> ✔ No conflicts.
```
