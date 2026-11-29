source("R/sources.R")
source("R/headlines.R")
source("R/daily.R")
source("R/survey.R")
dir.create("tabs", showWarnings = FALSE)
headline <- lapply(c(2012, 2016), headline_results)
save_table(rbind(headline[[1]]$means, headline[[2]]$means), "table_1")
models <- rbind(headline[[1]]$models, headline[[2]]$models)
for (id in unique(models$exhibit)) {
  save_table(models[models$exhibit == id, ], paste0("table_", tolower(id)))
}

set.seed(2020)
daily <- rbind(daily_results(2012, draws = 500L), daily_results(2016, draws = 500L))
save_table(daily, "table_3")
save_table(daily_results(2016, six_outlets = TRUE, draws = 500L), "table_3_six_outlets")

survey <- read_survey()
eligible <- subset(survey, passed & partyid != "Other")
save_table(survey_characteristics(eligible), "table_a5")
save_table(survey_models(survey), "table_a4")
save_table(survey_choices(eligible), "figure_a4")
flow <- with(survey, as.data.frame(table(debate, choice, passed)))
save_table(flow, "reading_check")

appearances <- read_source(2016, "days2016.dta")
examples <- subset(appearances, date == as.Date("2016-11-07") & !is.na(Slant1) &
                     src %in% c("fox", "google", "nyt", "wapo", "wsj", "yahoo"))
save_table(examples[order(examples$src, examples$headline),
                    c("date", "src", "headline", "Slant1", "Slant2", "Slant3", "on2016top10")], "table_a2")

source("R/diagnostics.R")
save_table(rbind(block_intervals("wsj", 1, "poll"), block_intervals("nyt", 2, "other_slant")), "daily_block_intervals")
save_table(rbind(story_support(2012), story_support(2016)), "headline_score_counts")
