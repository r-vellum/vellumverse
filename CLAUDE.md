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
- **Direct commits to main** (release and version bumps) are ignored by
  fledge unless a line of the message starts with `-`; keep them that
  way. Commits starting with `fledge:` are always skipped.
