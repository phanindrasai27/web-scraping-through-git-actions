# Scrape the crypto price table and append it, with a timestamp, to data/data.csv.
#
# ralger is not used here. It was the reason this job failed for a week: ralger imports the
# pipe from rvest, and rvest 1.0.4 stopped re-exporting it, so `library(ralger)` died with
# "object '%>%' is not exported by 'namespace:rvest'" and the scrape never ran. ralger is also
# archived on CRAN, so pinning an older CRAN snapshot only postpones the same breakage.
# rvest alone reads the same table, is maintained, and installs as a binary on Linux.
library(rvest)
library(dplyr)
library(httr)

url <- "https://goldprice.org/cryptocurrency-price"

# The site sits behind a WAF that refuses a request whose User-Agent says curl or libcurl:
# with the default curl User-Agent it answers 403 with a ten-byte body, and rvest reports that
# as "cannot open the connection", which names a network fault when the cause is the header.
# Measured from this box on 28 December: curl/8 -> 403 (10 bytes); no User-Agent header at all
# -> 200 (582,554 bytes); browser User-Agent -> 200 (582,555 bytes); curl/8 with Accept:
# text/html -> 403. So it is the curl string that is refused, not the absence of one. httr
# sends libcurl's by default, so a browser User-Agent is sent here, and a refusal is reported
# with its status.
response <- GET(url, user_agent(
  "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Safari/537.36"
))
if (http_error(response)) {
  stop("the site refused the request: HTTP ", status_code(response), " from ", url)
}

page <- read_html(content(response, as = "text", encoding = "UTF-8"))
tables <- html_table(page, fill = TRUE)
if (length(tables) == 0) {
  stop("no table found at ", url, ": the page layout changed or the request was refused")
}

data <- tables[[1]]
if (ncol(data) < 2) {
  stop("the first table has ", ncol(data), " column(s); that is not the price table")
}

# The last column of the scraped table is a link column with no values in it; the script this
# replaces dropped the eighth column by position, which broke the moment the page added one.
# Drop only a column that is entirely empty, and say so when there is one.
empty <- vapply(data, function(col) all(is.na(col) | trimws(as.character(col)) == ""), logical(1))
if (any(empty)) {
  message("dropping empty column(s): ", paste(names(data)[empty], collapse = ", "))
  data <- data[, !empty, drop = FALSE]
}

data$DateTime <- Sys.time()

dir.create("data", showWarnings = FALSE)
path <- "data/data.csv"

# Appending a differently shaped row is how a scrape corrupts its own dataset: the file keeps
# one header and gains rows with more or fewer fields, and nothing fails. The old script dropped
# the eighth column by position and would have done exactly that the day the page added a
# column, so the shape is checked before the append rather than assumed.
if (file.exists(path)) {
  existing <- names(read.csv(path, nrows = 1, check.names = FALSE))
  if (!identical(existing, names(data))) {
    stop(
      "the scrape no longer matches ", path, " and will not be appended.\n",
      "  file has:   ", paste(existing, collapse = ", "), "\n",
      "  scrape has: ", paste(names(data), collapse = ", ")
    )
  }
}

write.table(
  data, path,
  sep = ",", col.names = !file.exists(path),
  append = TRUE, row.names = FALSE
)
message("wrote ", nrow(data), " row(s) with ", ncol(data), " column(s): ",
        paste(names(data), collapse = ", "))
