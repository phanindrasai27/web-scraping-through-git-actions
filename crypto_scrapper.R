# Scrape the crypto price table and append it, with a timestamp, to data/data.csv.
#
# ralger is not used here. It was the reason this job failed for a week: ralger imports the
# pipe from rvest, and rvest 1.0.4 stopped re-exporting it, so `library(ralger)` died with
# "object '%>%' is not exported by 'namespace:rvest'" and the scrape never ran. ralger is also
# archived on CRAN, so pinning an older CRAN snapshot only postpones the same breakage.
# rvest alone reads the same table, is maintained, and installs as a binary on Linux.
library(rvest)
library(dplyr)

url <- "https://goldprice.org/cryptocurrency-price"

page <- read_html(url)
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
write.table(
  data, "data/data.csv",
  sep = ",", col.names = !file.exists("data/data.csv"),
  append = TRUE, row.names = FALSE
)
message("wrote ", nrow(data), " row(s) with ", ncol(data), " column(s): ",
        paste(names(data), collapse = ", "))
