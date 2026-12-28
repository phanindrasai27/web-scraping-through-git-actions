# Changelog

## Unreleased

### Fixed

- The workflow runs on `ubuntu-latest` instead of `macos-latest`. Nothing in the script needed a
  Mac; the macOS runner was the template default and it was hiding a filename case mismatch
  (`Rscript crypto_scrapper.R` against a file named `crypto_scrapper.r`) that fails on Linux.
- The scrape reads the table with `rvest` instead of `ralger`. `ralger` imports the pipe from
  `rvest`, which stopped re-exporting it in 1.0.4, and `ralger` is archived on CRAN; `library(ralger)`
  failed with `object '%>%' is not exported by 'namespace:rvest'` on every run from 22 December.
- The request sends a browser `User-Agent`. Without one the site answers 403 with a ten-byte
  body, which surfaced as `cannot open the connection`.
- The empty chart column is dropped because it is empty, not because it is the eighth column.
- The commit step exits 0 when a scrape produces nothing new, instead of failing on an empty
  `git commit`.
- The job no longer re-triggers itself: it pushes with `GITHUB_TOKEN`, which does not start
  another run, and the refresh is a six-hourly schedule plus a manual dispatch.

## 2026-12-22

- Initial workflow.
