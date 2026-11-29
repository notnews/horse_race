read_survey <- function() {
  waves <- lapply(1:3, function(wave) {
    d <- read_source("survey", sprintf("survey%dresults.dta", wave))
    d$passed <- d[[paste0("correctAnswer", wave)]] %in% 1
    d$debate <- wave
    d[c("debate", "workerid", "passed", "partyid", "candidatechoice", "education",
        "gender", "age", "D2", "R2", "Fox", "NYT", "HR")]
  })
  d <- do.call(rbind, waves)
  d$debate <- factor(d$debate)
  d$HC <- as.integer(d$candidatechoice == "Hillary Clinton")
  d$DT <- as.integer(d$candidatechoice == "Donald Trump")
  d$party <- ifelse(d$D2 == 1, "Democrat", ifelse(d$R2 == 1, "Republican", "Independent"))
  d$choice <- ifelse(d$Fox == 1, "Fox", ifelse(d$NYT == 1, "NYT", "Other news"))
  stopifnot(all(d$HR == d$Fox + d$NYT), all(d$D2 + d$R2 <= 1))
  d
}

survey_characteristics <- function(d) {
  fields <- c("partyid", "candidatechoice", "education", "gender", "age")
  do.call(rbind, lapply(fields, function(field) {
    x <- d[[field]]
    counts <- table(x[nzchar(x) & !is.na(x)])
    data.frame(field, value = names(counts), count = as.integer(counts),
               n = sum(counts), share = as.numeric(prop.table(counts)))
  }))
}

survey_models <- function(d) {
  results <- list()
  for (group in c("party", "candidate")) {
    variables <- if (group == "party") c("D2", "R2") else c("HC", "DT")
    samples <- c("published", "all_reading_scores", if (group == "candidate") "observed_preference")
    for (sample in samples) {
      eligible <- subset(d, partyid != "Other" & gender != "")
      if (sample != "all_reading_scores") eligible <- subset(eligible, passed)
      if (sample == "observed_preference") eligible <- subset(eligible, candidatechoice != "")
      terms <- c(paste0("debate * (", paste(variables, collapse = " + "), ")"), "education", "gender", "age", "partyid")
      for (outcome in c("NYT", "Fox", "HR")) {
        fit <- lm(reformulate(terms, outcome), eligible, na.action = na.fail)
        robust <- sandwich::vcovHC(fit, type = "HC1")
        worker <- sandwich::vcovCL(fit, cluster = eligible$workerid, type = "HC1")
        for (wave in 2:3) {
          main <- paste0("debate", wave)
          for (variable in variables) {
            interaction <- paste(main, variable, sep = ":")
            contrast <- c(main, interaction)
            results[[length(results) + 1L]] <- data.frame(
              group, sample, outcome, wave, variable, n = nobs(fit), workers = length(unique(eligible$workerid)),
              estimate = unname(coef(fit)[interaction]), se = sqrt(robust[interaction, interaction]),
              worker_se = sqrt(worker[interaction, interaction]), within_change = sum(coef(fit)[contrast]),
              within_se = sqrt(sum(robust[contrast, contrast])), adjusted_r2 = summary(fit)$adj.r.squared
            )
          }
        }
      }
    }
  }
  do.call(rbind, results)
}

survey_choices <- function(d) {
  counts <- as.data.frame(with(d, table(party, debate, choice)))
  names(counts)[4] <- "count"
  counts$n <- with(counts, ave(count, party, debate, FUN = sum))
  counts$share <- counts$count / counts$n
  # The source figure uses a t interval for a sample mean of a binary variable.
  half <- with(counts, qt(0.975, n - 1) * sqrt(share * (1 - share) / (n - 1)))
  transform(counts, low = share - half, high = share + half)
}
