# Contributing

## What this repository is

One R script, one workflow, one data file. The script scrapes a table; the workflow runs it on a
schedule and commits the result. There is no application to install and no service to run.

## Making a change

1. Open an issue describing what is wrong or what should change. For a scraper, "the page changed
   and the columns moved" is a complete description if you include what the page returns now.
2. Branch from `main`, make the change, and run the script locally (see the README) before
   opening a pull request.
3. Open the pull request. CI runs the same scrape on `ubuntu-latest`, so a change that breaks the
   fetch, the table read or the CSV write fails there before it can land.

## What CI checks

`cryptoscrape` runs the workflow end to end: install R, install the packages, run
`crypto_scrapper.R`, and on `main` commit the new rows. It does not run a test suite, because
there is nothing to unit-test that the real scrape does not exercise; the honest statement is
that a green run means the page was fetched, a table was found, and rows were written.

The commit step is skipped on branches (`if: github.ref == 'refs/heads/main'`), so a pull
request proves the scrape without writing to `main`.

## Things that will break, and how they look

- **The page layout changes.** `html_table` returns different columns, or none. The script stops
  with a message naming what it found rather than writing a malformed CSV.
- **The site starts refusing the request.** The script stops with the HTTP status. The first
  thing to check is the `User-Agent`: the site's WAF refuses curl's string and accepts a browser
  one, or none at all. Try the request both ways before assuming a network fault.
- **The scrape produces no new rows.** The commit step exits 0 and says so, rather than failing
  on an empty `git commit`.

## Review

A change to the workflow or the script needs a second pair of eyes before it merges, because a
broken scrape fails silently on a schedule: the repository simply stops gaining rows.
