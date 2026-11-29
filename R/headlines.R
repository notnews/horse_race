headline_results <- function(year) {
  stories <- read_stories(year)
  day_indicators <- grep("^onDay", names(stories), value = TRUE)
  yahoo <- if (year == 2016) c("yahoo_gap", "yahoo_lists")
  means <- models <- list()
  for (score in 1:3) {
    stories$slant <- stories[[paste0("Slant", score)]]
    d <- subset(stories, !is.na(slant))
    groups <- split(d, list(d$outlet, d$top), drop = TRUE)
    means[[score]] <- do.call(rbind, lapply(groups, function(g) {
      data.frame(year, score, outlet = g$src[1], most_viewed = g$top[1], n = nrow(g), mean = mean(g$slant))
    }))
    for (exhibit in c("2", "4", "A3")) {
      for (competition in if (exhibit == "2") FALSE else c(FALSE, TRUE)) {
        if (exhibit == "2") {
          formula <- reformulate(c("outlet", "factor(mindate)", yahoo), "slant")
        } else {
          date_terms <- if (exhibit == "4") day_indicators else "poly(first_day, 4)"
          interactions <- if (year == 2016) paste("slant", yahoo, sep = ":")
          controls <- c("outlet", "outlet:slant", "homepage", "politics", yahoo, interactions, date_terms)
          if (competition) controls <- c(controls, "factor(numHR)")
          formula <- reformulate(controls, "top")
        }
        fit <- lm(formula, d, na.action = na.fail)
        variance <- sandwich::vcovCL(fit, cluster = d$mindate, type = "HC1")
        terms <- grep("^outlet", names(coef(fit)), value = TRUE)
        if (exhibit != "2") terms <- terms[endsWith(terms, ":slant")]
        models[[length(models) + 1L]] <- data.frame(
          exhibit, year, score, competition, outlet = sub(":slant$", "", sub("^outlet", "", terms)),
          estimate = unname(coef(fit)[terms]), se = unname(sqrt(diag(variance))[terms]),
          n = nobs(fit), days = length(unique(d$mindate)), adjusted_r2 = summary(fit)$adj.r.squared
        )
      }
    }
  }
  list(means = do.call(rbind, means), models = do.call(rbind, models))
}
