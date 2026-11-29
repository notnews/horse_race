source("R/sources.R")
source("R/figures.R")
dir.create("figs", showWarnings = FALSE)
campaign_figures(2012)
campaign_figures(2016)
trends <- read_source("trends", "googletrends.dta")
panels <- lapply(c("nyt2012", "fox2012", "nyt2016", "fox2016"), function(field) {
  outlet <- if (startsWith(field, "nyt")) "NYT" else "Fox"
  year <- sub("^[a-z]+", "", field)
  series(trends$day, trends[[field]], paste(outlet, year), "Search interest", c(0, 100))
})
draw_panels("figure_a3", panels, 2, 9, 6.5)
survey_figure()
supply_figure()
