read_tab <- function(name) read.csv(file.path("tabs", paste0(name, ".csv")))
reference <- function(name) read.csv(file.path("tests/reference", paste0(name, ".csv")), na.strings = "")
near <- function(actual, printed, digits) {
  isTRUE(all.equal(is.na(actual), is.na(printed))) &&
    all(abs(actual - printed) <= 0.5 * 10^-digits + 1e-8, na.rm = TRUE)
}

printed <- reference("headlines")
means <- read_tab("table_1")
models <- do.call(rbind, lapply(c("table_2", "table_4", "table_a3"), read_tab))
stopifnot(nrow(printed) == 726, nrow(means) == 72, nrow(models) == 174)
for (i in seq_len(nrow(printed))) {
  row <- printed[i, ]
  if (row$table == "1") {
    z <- subset(means, year == row$year & score == row$measure & outlet == row$outlet &
                  most_viewed == row$most_viewed)
    value <- z[[row$statistic]]
  } else {
    z <- subset(models, exhibit == row$table & year == row$year & score == row$measure)
    if (!is.na(row$competition_controls)) z <- z[z$competition == row$competition_controls, ]
    if (!is.na(row$outlet)) z <- z[z$outlet == row$outlet, ]
    value <- switch(row$statistic, estimate = z$estimate, std_error = z$se, n = unique(z$n),
                    adj_r_squared = unique(z$adjusted_r2),
                    stars = sum(2 * pt(-abs(z$estimate / z$se), z$days - 1) < c(0.1, 0.05, 0.01)))
  }
  digits <- if (row$statistic == "mean") 2 else 3
  if (length(value) != 1 || !near(value, row$printed, digits)) stop("Headline reference row ", i)
}
cat("Tables 1, 2, 4, A3: 726 printed cells agree.\n")

daily <- read_tab("table_3")
printed <- reference("daily")
printed$predictor[printed$predictor == "peer_sl"] <- "other_slant"
key <- c("year", "score", "outlet", "predictor")
names(printed)[names(printed) == "slant"] <- "score"
daily$outlet <- tolower(daily$outlet)
printed$outlet <- tolower(printed$outlet)
z <- merge(daily, printed, by = key, suffixes = c("", "_printed"))
stopifnot(!anyDuplicated(z[key]), nrow(z) == 48, nrow(daily) == 48, all(z$n == z$n_printed),
          near(z$estimate, z$estimate_printed, 3), all(is.finite(z$se)), all(z$bootstrap_used >= 400))
six <- read_tab("table_3_six_outlets")
fox_poll <- subset(daily, year == 2012 & score == 3 & outlet == "fox" & predictor == "poll")
stopifnot(nrow(six) == 24, all(is.finite(six$se)), all(six$bootstrap_used >= 400),
          near(subset(six, score == 1 & outlet == "wapo" & predictor == "other_slant")$estimate, 0.074, 3),
          near(fox_poll$estimate_using_table_note, -0.192, 3))
cat("Table 3: 48 coefficients and sample sizes agree. Six-outlet and time-control checks passed.\n")

survey <- read_tab("table_a4")
printed <- reference("published_a4")
printed$variable <- unname(c(Democrat = "D2", Republican = "R2", Clinton = "HC", Trump = "DT")[printed$group])
names(printed)[names(printed) == "debate"] <- "wave"
z <- merge(subset(survey, sample == "published"), printed, by = c("variable", "wave", "outcome"),
           suffixes = c("", "_printed"))
stopifnot(nrow(z) == 24, all(z$n == z$n_printed), near(z$estimate, z$estimate_printed, 3),
          near(z$se, z$se_printed, 3), near(z$adjusted_r2, z$adj_r2, 3))
a5 <- merge(read_tab("table_a5"), reference("published_a5"), by.x = c("field", "value"),
            by.y = c("variable", "value"), suffixes = c("", "_printed"))
mismatch <- subset(a5, abs(share - mean) > 0.000501)
stopifnot(nrow(a5) == 21, all(a5$n == a5$n_printed), nrow(mismatch) == 3, all(mismatch$field == "partyid"))
party_counts <- setNames(mismatch$count, mismatch$published_label)
stopifnot(party_counts["Lean Dem."] == 101, party_counts["Independent (no lean)"] == 115,
          party_counts["Lean Rep."] == 79)
examples <- read_tab("table_a2")
printed <- reference("published_a2")
headline_key <- function(h) gsub("['\u2019]", "", gsub("[[:space:]]+", " ", h))
published_outlet <- ifelse(printed$outlet == "WashPost", "wapo", tolower(printed$outlet))
i <- match(paste(published_outlet, headline_key(printed$headline)),
           paste(examples$src, headline_key(examples$headline)))
stopifnot(nrow(examples) == 22, length(i) == 18, !anyNA(i), !anyDuplicated(i),
          all(examples$on2016top10[i] == printed$mv))
for (s in 1:3) stopifnot(near(examples[[paste0("Slant", s)]][i], printed[[paste0("slant", s)]], 2))
cat("A2: 18 printed examples plus four eligible stories. A4: 24 estimates and SEs agree. A5: three relabeled shares.\n")

coverage <- read_tab("figure_1_coverage")
stopifnot(identical(coverage$n[coverage$variable == "slant1"], c(2566L, 2104L)),
          identical(coverage$n[coverage$variable == "poll"], c(2939L, 105L)))
cat("Figure 1: outlet composition and polling-day weights agree with the independent recount.\n")

inputs <- reference("inputs")
stopifnot(nrow(inputs) == 12, identical(unname(tools::md5sum(inputs$path)), inputs$md5))
cat("All 12 input files match the original deposit byte for byte.\n")

support <- subset(read_tab("headline_score_counts"), year == 2016 & score == 3 & outlet == "WSJ")
stopifnot(sum(support$n) == 15L, sum(support$n[support$slant == -1]) == 14L,
          sum(support$n[support$most_viewed == 1 & support$slant > -1]) == 1L)
source("R/sources.R")
for (year in c(2012, 2016)) {
  d <- read_stories(year)
  on_days <- as.matrix(d[startsWith(names(d), "onDay")])
  days_before <- as.integer(sub("^onDay", "", colnames(on_days)))
  observed_first <- apply(on_days, 1, function(row) max(days_before[row == 1]))
  election <- as.Date(if (year == 2012) "2012-11-06" else "2016-11-08")
  first_from_flags <- as.integer(election - as.Date("1960-01-01")) - observed_first
  stopifnot(all(first_from_flags == d$mindate), all(rowSums(on_days) == d$daysExposed))
}
cat("First dates and exposure-day totals agree for all 1,289 stories.\n")
