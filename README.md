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

- The site answers a request with no `User-Agent` with HTTP 403 and a ten-byte body. The script
  sends a browser `User-Agent` and fails with the status code when the site refuses, because
  `rvest` reports a bare connection failure as `cannot open the connection`, which reads as a
  network fault when the cause is a missing header.
- The script does not use `ralger`. It did, and `ralger` imports the pipe from `rvest`, which
  stopped re-exporting it in 1.0.4; `ralger` is also archived on CRAN. Reading the table with
  `rvest` directly removed the dependency and the breakage.

## License

MIT, see [LICENSE](LICENSE).
