# vellumverse: agent notes

## Commit messages and PR titles (NEWS.md via fledge)

NEWS.md is built by fledge from the squash-merged PR titles, so every PR
title becomes one NEWS bullet. Write it for the user who reads NEWS.md
later.

- **Format:** `type: description`, one sentence in the present tense, no
  trailing period (fledge adds the `(#123).` itself). Example:
  `fix: mark_rule() warns when it drops an NA intercept`.
- **Types** map to NEWS sections: `feat` (Features), `fix` (Bug fixes),
  `docs` (Documentation), `perf` (Performance), `refactor`, `test`,
  `ci`, `build`, `chore`, `style`. Pick the type honestly:
  non-user-facing work (`test`, `ci`, `chore`, `refactor`) is easy to
  prune from NEWS before a release.
- **Breaking changes:** add `!` before the colon (`feat!: ...`,
  `fix!: ...`); fledge prefixes the bullet with “Breaking change:”. Say
  what users must change.
- **No scopes** (`fix(scales): ...`): fledge turns a scope into a `###`
  heading, which our NEWS style does not use. Name the function in the
  description instead.
- **Say what changed for the user,** with functions and arguments in
  backticks and `()` after function names. No tracker ids (VP-, VW-,
  VL-, VR-, X-, D-, F-), sprint or review references, file names or
  implementation narrative in the title; those go in the PR body.
- **One change per PR.** A PR that bundles unrelated fixes makes a bad
  bullet; split it, or title it by its main user-visible change.
- **Linked issues:** put `Closes #123` in the PR body; fledge adds the
  issue to the bullet.
- **NEWS.md is written by fledge.** Do not edit it in a PR; the PR title
  is the entry.
- **Direct commits to main** (releases and version bumps) start with
  `fledge:`. fledge skips those, but reads any other conventional
  message on main as a NEWS entry.

### Releases

Run on an up-to-date `main` with `GITHUB_PAT` set (fledge reads PR
titles from the GitHub API).

1.  `fledge::bump_version("minor")` (or `"patch"`, `"major"`) collects
    the PR titles since the last tag into a new NEWS section, sets the
    version and commits `fledge: Bump version to X.Y.Z`.
2.  Edit that NEWS section for users: drop `test`, `ci`, `chore` and
    `refactor` bullets nobody needs, merge related bullets. Then
    `fledge::finalize_version(push = TRUE)` amends the commit, tags
    `vX.Y.Z` and pushes both.
3.  Once CI passes,
    `gh release create vX.Y.Z --title "vellumverse X.Y.Z"` with the NEWS
    section as notes.
4.  Set `Version: X.Y.Z.9000`, add `# vellumverse (development version)`
    below the NEWS preamble and commit as
    `fledge: Bump to development version X.Y.Z.9000`.
5.  Before merging a PR in any vellum package that raises its floor on
    another one to a new version (this release, or a development
    version), wait until r-universe has built that version:
    `curl -s https://schochastics.r-universe.dev/api/packages/<pkg> | jq -r .Version`
    must print it (or a later one). r-universe rebuilds `main` an hour
    or two after a push, and until then a universe install of the
    downstream package cannot satisfy the raised floor.
6.  After a release of any vellum package, run
    `Rscript tools/check-sibling-pins.R` here. It compares every floor
    one vellum package sets on another (`vellum (>= 0.23.0)` and so on,
    on `main` of all four repos) with the latest `vX.Y.Z` tag of that
    package, and lists the floors that are behind. Raise a listed floor
    in a PR when the dependent package needs the newer release; step 5
    applies.
