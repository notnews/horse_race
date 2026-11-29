read_source <- function(collection, name) {
  as.data.frame(haven::read_dta(file.path("data", "raw", collection, name)))
}

study_outlets <- function(year) {
  if (year == 2012) {
    c("Fox", "WSJ", "USAToday", "Yahoo", "NYT", "HuffPost")
  } else {
    c("Fox", "WSJ", "Google", "Yahoo", "NYT", "WashPost")
  }
}

read_stories <- function(year) {
  d <- read_source(year, sprintf("regs_%d.dta", year))
  reference <- if (year == 2012) "Yahoo" else "Google"
  stopifnot(setequal(unique(d$src), study_outlets(year)))
  d$outlet <- relevel(factor(d$src), reference)
  d$top <- d[[sprintf("on%dtop10", year)]]
  d$homepage <- d[[sprintf("on%dhomepage", year)]]
  d$politics <- d[[sprintf("on%dpolitics", year)]]
  d$first_day <- d$mindate - min(d$mindate)
  if (year == 2016) {
    d$yahoo_gap <- with(d, Yahoo * ((month == 10 & day >= 21) | month > 10 | (month == 9 & day == 28)))
    d$yahoo_lists <- with(d, Yahoo * ((month == 9 & day >= 26) | month >= 10))
  }
  d
}

read_polls <- function(year) {
  p <- read_source(year, "polls.dta")
  p$date <- as.Date(sprintf("%d-%02d-%02d", year, p$month, p$d))
  stopifnot(!anyDuplicated(p$date))
  p
}

save_table <- function(rows, name) {
  write.csv(rows, file.path("tabs", paste0(name, ".csv")), row.names = FALSE, na = "")
}
