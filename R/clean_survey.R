# Turns the raw Qualtrics export into the anonymised data the report uses.
# Run from the project root: Rscript R/clean_survey.R

library(qualtRics)
library(here)
library(tidyverse)

raw <- read_survey(here("data/raw/skyvote_december_feature_2026-12-24.csv"))

likert_levels <- c("Extremely unlikely", "Somewhat unlikely", "Neither likely nor unlikely",
                   "Somewhat likely", "Extremely likely")
frequency_levels <- c("Probably Never", "Only for big events", "Monthly", "Weekly", "Daily")

data_clean <- raw |>
  # Real, consenting, completed responses only (drops the Survey Preview test run)
  filter(Status == "IP Address", Consent == "I agree to take part", Finished) |>
  transmute(
    respondent = row_number(),
    channel    = factor(src),
    # Qualtrics labels mix "18–24" and "25 - 34"; make them consistent
    age        = factor(str_replace_all(Q11, "\\s*[–-]\\s*", "–"), ordered = TRUE),
    audience   = factor(Q1),
    # A/B split: each respondent saw one wording of the sky guide question (Q2)
    wording    = factor(if_else(!is.na(`Q2...16`), "AI", "plain"), levels = c("plain", "AI")),
    likelihood = factor(coalesce(`Q2...16`, `Q2...17`), levels = likert_levels, ordered = TRUE),
    likelihood_score = as.integer(likelihood),
    # Ranks: 1 = would use most, 5 = least. The guide item is the AI or plain version shown.
    rank_meteor   = Q3_1,
    rank_eclipse  = Q3_2,
    rank_planets  = Q3_3,
    rank_guide    = coalesce(Q3_4, Q3_5),
    rank_calendar = Q3_6,
    frequency       = factor(Q4, levels = frequency_levels, ordered = TRUE),
    frequency_score = as.integer(frequency),
    other_idea = Q5
  ) |>
  mutate(across(starts_with("rank_"), as.integer))  # also drops Qualtrics label attributes

# Self-checks
stopifnot(
  nrow(data_clean) > 0,
  all(levels(data_clean$age) %in% c("18–24", "25–34", "35–44", "45–54")),
  # Every label matched a level (no silent NAs from typos in the export)
  sum(!is.na(data_clean$likelihood)) == sum(!is.na(coalesce(raw$`Q2...16`, raw$`Q2...17`)) & raw$Status == "IP Address" & raw$Consent == "I agree to take part" & raw$Finished, na.rm = TRUE)
)
# Each answered ranking uses 1 to 5 exactly once
ranks <- select(data_clean, starts_with("rank_"))
answered <- rowSums(!is.na(ranks)) > 0
stopifnot(all(apply(ranks[answered, ], 1, \(r) setequal(na.omit(r), 1:5))))

saveRDS(data_clean, here("data/clean/survey_clean.rds"))
message("Wrote ", nrow(data_clean), " responses to data/clean/survey_clean.rds")
