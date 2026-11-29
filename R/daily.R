daily_panel <- function(year, score, six_outlets) {
  d <- read_source(year, sprintf("days%d.dta", year))
  d <- subset(d, !is.na(date) & src != "" & date >= as.Date(sprintf("%d-07-27", year)))
  if (six_outlets && year == 2016) d <- subset(d, !src %in% c("usat", "hpmg"))
  slant <- d[[paste0("Slant", score)]]
  counts <- aggregate(cbind(count = !is.na(slant), total = ifelse(is.na(slant), 0, slant)),
                      d[c("src", "date")], sum)
  grid <- expand.grid(src = unique(d$src), date = seq(min(d$date), max(d$date), by = "day"))
  panel <- merge(grid, counts, by = c("src", "date"), all.x = TRUE)
  panel[is.na(panel$count), c("count", "total")] <- 0
  panel$other_count <- with(panel, ave(count, date, FUN = sum) - count)
  other_total <- with(panel, ave(total, date, FUN = sum) - total)
  panel$other_slant <- ifelse(panel$other_count == 0, 0, other_total / panel$other_count)
  panel$day <- as.numeric(max(panel$date) - panel$date)
  polls <- read_polls(year)
  panel$poll <- polls$poll[match(panel$date, polls$date)]
  stopifnot(nrow(grid) == nrow(panel), sum(panel$count) == sum(!is.na(slant)))
  panel
}

daily_results <- function(year, six_outlets = FALSE, draws = 0L) {
  rows <- list()
  outlets <- if (year == 2016) c("fox", "wsj", "nyt", "wapo") else c("Fox", "WSJ", "NYT", "HuffPost")
  for (score in 1:3) {
    panel <- daily_panel(year, score, six_outlets)
    for (outlet in outlets) {
      d <- panel[panel$src == outlet, ]
      for (predictor in c("other_slant", "poll")) {
        sample <- d[!is.na(d[[predictor]]), ]
        count_terms <- "poly(other_count, 4, raw = TRUE)"
        time_terms <- "poly(day, 4, raw = TRUE)"
        model <- function(time_control) {
          terms <- c(predictor, count_terms, if (time_control) time_terms)
          glm(reformulate(terms, "count"), data = sample, family = poisson())
        }
        fit <- model(predictor == "other_slant")
        alternative <- model(predictor == "poll")
        se <- NA_real_
        used <- 0L
        if (draws > 0L) {
          # Reuse the same polynomial basis when resampling complete outlet-days.
          x <- model.matrix(fit)
          boot <- replicate(draws, {
            i <- sample.int(nrow(x), replace = TRUE)
            b <- suppressWarnings(glm.fit(x[i, , drop = FALSE], sample$count[i], family = poisson()))
            if (b$converged && all(is.finite(b$coefficients))) unname(b$coefficients[predictor]) else NA_real_
          })
          used <- sum(is.finite(boot))
          if (used < 0.8 * draws) stop("Too few converged Poisson bootstrap fits for ", outlet)
          se <- sd(boot, na.rm = TRUE)
        }
        rows[[length(rows) + 1L]] <- data.frame(
          year, score, outlet, predictor, six_outlets, n = nobs(fit), articles = sum(sample$count),
          estimate = unname(coef(fit)[predictor]), se, bootstrap_used = used, bootstrap_draws = draws,
          estimate_using_table_note = unname(coef(alternative)[predictor])
        )
      }
    }
  }
  do.call(rbind, rows)
}
