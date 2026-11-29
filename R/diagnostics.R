block_intervals <- function(outlet, score, predictor) {
  panel <- daily_panel(2016, score, FALSE)
  d <- panel[panel$src == outlet, ]
  d <- d[order(d$date), ]
  stopifnot(all(diff(as.integer(d$date)) == 1), !anyNA(d[[predictor]]))
  formula <- reformulate(c(predictor, "poly(other_count, 4)", if (predictor == "other_slant") "poly(day, 4)"), "count")
  fit <- glm(formula, data = d, family = poisson(), x = TRUE, y = TRUE)
  do.call(rbind, lapply(c(1L, 7L), function(block_days) {
    set.seed(20261128)
    n <- nrow(d)
    estimates <- replicate(1000, {
      starts <- sample.int(n, ceiling(n / block_days), replace = TRUE)
      index <- as.vector(outer(seq_len(block_days) - 1L, starts, "+") - 1L) %% n + 1L
      index <- head(index, n)
      draw <- suppressWarnings(glm.fit(fit$x[index, , drop = FALSE], fit$y[index], family = poisson()))
      if (draw$converged) unname(draw$coefficients[predictor]) else NA_real_
    })
    used <- sum(is.finite(estimates))
    stopifnot(used >= 800)
    bounds <- unname(quantile(estimates, c(0.025, 0.975), na.rm = TRUE))
    data.frame(outlet, score, predictor, block_days, estimate = unname(coef(fit)[predictor]),
               low = bounds[1], high = bounds[2], bootstrap_used = used)
  }))
}

story_support <- function(year) {
  d <- read_stories(year)
  out <- list()
  for (score in 1:3) {
    d$slant <- d[[paste0("Slant", score)]]
    tab <- as.data.frame(with(d, table(src, slant, top)))
    tab <- subset(tab, Freq > 0)
    out[[score]] <- data.frame(year, score, outlet = tab$src, slant = tab$slant, most_viewed = tab$top, n = tab$Freq)
  }
  do.call(rbind, out)
}
