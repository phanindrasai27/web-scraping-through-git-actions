# web-scraping-through-git-actions

A scheduled scraper that keeps a CSV of cryptocurrency prices in the repository, updated by
GitHub Actions rather than by a machine someone has to leave running.

It reads the price table on [goldprice.org/cryptocurrency-price](https://goldprice.org/cryptocurrency-price)
and appends one row per coin per run to `data/data.csv`, with the time of the scrape in a
`DateTime` column.

## What it produces

`data/data.csv`, appended to on every run:

| Rank | CryptoCurrency | Market Cap. | Price | Circulating Supply | Volume (24h) | Change (24h) | DateTime |
| --- | --- | --- | --- | --- | --- | --- | --- |

The page's eighth column, a price-chart column with no text in it, is dropped: the script drops
the columns that are empty rather than a column by position, so a page that adds a column does
not silently shift the data.

## How it runs

`.github/workflows/main.yml` runs on a six-hourly schedule, on a manual dispatch, and on a push
to `main`. It runs on `ubuntu-latest` with R from `r-lib/actions/setup-r`, and the commit step
pushes the new rows back with the workflow's own `GITHUB_TOKEN`, so a scrape does not trigger
another scrape.

The schedule can be run by hand from the Actions tab: *cryptoscrape* → *Run workflow*.

## Running it locally

You need R (4.x) and three packages:

```sh
R -e 'install.packages(c("rvest", "dplyr", "httr"))'
Rscript crypto_scrapper.R
```

That writes `data/data.csv` in the working copy. Nothing else is required: no database, no
credentials, no API key.

Two things worth knowing if you change the script:

- The site's WAF refuses a request whose `User-Agent` says curl or libcurl. Measured on 28
  December: `curl/8` gets 403 with a ten-byte body; no `User-Agent` header at all gets 200; a
  browser `User-Agent` gets 200; `curl/8` with `Accept: text/html` still gets 403. `httr` sends
  libcurl's string by default, so the script sends a browser one and reports the status when the
  site refuses, because `rvest` turns a refused request into `cannot open the connection`, which
  reads as a network fault when the cause is the header. The same request from another network
  has returned 200, so this is one observation of a filter rather than a rule about the site.
- The script does not use `ralger`. It did, and `ralger` imports the pipe from `rvest`, which
  stopped re-exporting it in 1.0.4; `ralger` is also archived on CRAN. Reading the table with
  `rvest` directly removed the dependency and the breakage.

## License

MIT, see [LICENSE](LICENSE).
