appearance_data <- function(year) {
  d <- read_source(year, sprintf("agg_%d_slant.dta", year))
  election <- as.Date(if (year == 2012) "2012-11-06" else "2016-11-08")
  d$day <- as.integer(d$date - election)
  h <- tolower(d$headline)
  keywords <- grepl("tied|poll|momentum|bounce|bump| win |gallup|winning", h) |
    (grepl("lead", h) & !grepl("leader", h))
  if (year == 2012) {
    opinion <- paste0("opinion|schoen|goodwin|rove|strassel|power play|juan williams|",
                      "bias alert|gainor|reich|douthat|dan rather")
    keywords <- keywords & !grepl(opinion, h)
    d$src[d$src == "fox_politics"] <- "fox"
  }
  d <- d[keywords & !is.na(d$day) & d$day >= -104, ]
  # Missing repeat IDs use the headline match across all appearances that day.
  top <- d$data_cat == paste0(year, "top10")
  by_id <- ave(top, paste(d$src, d$date, d$repeatid), FUN = any)
  by_text <- ave(top, paste(d$src, d$date, d$headline), FUN = any)
  d$most_viewed <- as.integer(ifelse(is.na(d$repeatid), by_text, by_id))
  d
}

draw_panels <- function(file, panels, columns, width, height) {
  pdf(file.path("figs", paste0(file, ".pdf")), width = width, height = height, useDingbats = FALSE)
  on.exit(dev.off())
  par(mfrow = c(ceiling(length(panels) / columns), columns), mar = c(3.6, 3.9, 2.1, 0.8),
      mgp = c(2.3, 0.7, 0), las = 1)
  for (p in panels) draw_series(p)
}

series <- function(day, value, title, unit, limits) {
  keep <- is.finite(value) & is.finite(day)
  list(x = day[keep], y = value[keep], title = title, unit = unit, limits = limits)
}

draw_series <- function(p) {
  plot(NA, xlim = c(-104, 0), ylim = p$limits, main = p$title, xlab = "Days from election",
       ylab = p$unit, bty = "l", cex.main = 0.95)
  if (!length(p$x)) return(invisible(NULL))
  day_means <- aggregate(p$y, list(day = p$x), mean)
  points(day_means, pch = 16, cex = 0.5, col = "#747D86")
  # A fixed bandwidth makes the time scale readable, including in sparse outlet panels.
  grid <- seq(min(p$x), max(p$x))
  smoothed <- ksmooth(p$x, p$y, kernel = "normal", bandwidth = 14, x.points = grid)
  lines(smoothed, col = "#1B5776", lwd = 2)
}

campaign_figures <- function(year) {
  d <- appearance_data(year)
  labels <- c(fox = "Fox", wsj = "WSJ", yahoo = "Yahoo", nyt = "NYT",
              usat = "USA Today", google = "Google", hpmg = "HuffPost", wapo = "Washington Post")
  codes <- if (year == 2012) c("fox", "wsj", "yahoo", "usat", "nyt", "hpmg") else
    c("fox", "wsj", "google", "yahoo", "nyt", "wapo")
  panels <- list()
  for (code in codes) {
    for (top in 0:1) {
      s <- d[d$src == code & d$most_viewed == top, ]
      label <- paste(labels[code], if (top == 1) "most viewed" else "other")
      panels[[length(panels) + 1L]] <- series(s$day, s$davgslant2, label, "Slant 1", c(-1, 1))
    }
  }
  draw_panels(if (year == 2012) "figure_a1" else "figure_a2", panels, 4, 14, 9)
  if (year == 2012) return(invisible(NULL))
  polls <- read_polls(year)
  polls$day <- as.integer(polls$date - as.Date("2016-11-08"))
  polls <- subset(polls, day >= -104 & day <= 0)
  d$poll <- polls$poll[match(d$date, polls$date)]
  measures <- c("davgslant2", "davgslant1b", "davgslant3")
  coverage <- list()
  for (scope in c("archived", "six_outlets")) {
    s <- if (scope == "archived") d else d[d$src %in% codes, ]
    p <- if (scope == "archived") s else polls
    curves <- list()
    for (i in seq_along(measures)) {
      val <- s[[measures[i]]]
      curves[[i]] <- series(s$day, val, paste("Slant", i), "Mean headline score", c(-1, 1))
      coverage[[length(coverage) + 1L]] <- data.frame(scope, variable = paste0("slant", i),
                                                      n = sum(!is.na(val)), mean = mean(val, na.rm = TRUE))
    }
    curves[[4]] <- series(p$day, p$poll, "Republican polling margin", "Percentage points", range(p$poll))
    coverage[[length(coverage) + 1L]] <- data.frame(scope, variable = "poll", n = nrow(p), mean = mean(p$poll))
    draw_panels(paste0("figure_1_", scope), curves, 2, 9, 6.5)
  }
  save_table(do.call(rbind, coverage), "figure_1_coverage")
}

survey_figure <- function() {
  d <- read.csv("tabs/figure_a4.csv")
  pdf("figs/figure_a4.pdf", width = 10, height = 4, useDingbats = FALSE)
  on.exit(dev.off())
  par(mfrow = c(1, 3), mar = c(4, 4, 2, 0.8), las = 1)
  colors <- c(Fox = "#984027", NYT = "#205A80", "Other news" = "#65715F")
  for (party in unique(d$party)) {
    plot(NA, xlim = c(0.6, 3.4), ylim = c(0, 1), main = party, xlab = "Debate", xaxt = "n",
         ylab = "Share choosing article", bty = "l")
    axis(1, at = 1:3)
    for (i in seq_along(colors)) {
      z <- d[d$party == party & d$choice == names(colors)[i], ]
      x <- z$debate + (i - 2) * 0.15
      segments(x, z$low, x, z$high, col = colors[i])
      points(x, z$share, col = colors[i], pch = 16)
    }
    if (party == "Independent") legend("top", names(colors), col = colors, pch = 16, bty = "n", cex = 0.75)
  }
}

supply_figure <- function() {
  d <- subset(read.csv("tabs/table_2.csv"), score == 1)
  png("figs/headline_slant.png", width = 1240, height = 520, res = 130)
  on.exit(dev.off())
  par(mfrow = c(1, 2), mar = c(4, 6, 3, 1), las = 1)
  for (year in c(2012, 2016)) {
    s <- d[d$year == year, ]
    s <- s[order(s$estimate), ]
    id <- seq_len(nrow(s))
    reference <- if (year == 2012) "Yahoo" else "Google"
    plot(NA, xlim = c(-0.85, 0.85), ylim = range(id) + c(-0.3, 0.3), yaxt = "n",
         ylab = "", xlab = paste("Difference from", reference), main = year, bty = "l")
    axis(2, at = id, labels = s$outlet)
    abline(v = 0, col = "#999999", lty = 3)
    half <- qt(0.975, s$days - 1) * s$se
    segments(s$estimate - half, id, s$estimate + half, id, col = "#1B5776", lwd = 2)
    points(s$estimate, id, pch = 16, col = "#1B5776")
  }
}
