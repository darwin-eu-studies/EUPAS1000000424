# Copyright 2026 European Medicines Agency
#
# This software is developed by the DARWIN EU Coordination Centre
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#
# This study code contains unmodified open source dependencies.

# start log ----
resultsFolder <- here::here("Results")
log_file <- paste0(here::here(resultsFolder), "/log.txt")
logger <- create.logger()
logfile(logger) <- log_file
level(logger) <- "INFO"

# CDM manipulations -----
info(logger, "Manipulating CDM object")
# drop anyone missing sex or year of birth
cdm$person <- cdm$person |>
  filter(
    !is.na(gender_concept_id),
    !is.na(year_of_birth)
  )

# Shared study parameters ----
info(logger, "Setting up study parameters")
study_period_start <- as.Date("2017-01-01")
if (str_detect(tolower(cdmName(cdm)), "germany")) {
  study_period_end <- cdm$observation_period |>
    summarise(max_obs_end = max(observation_period_end_date, na.rm = TRUE)) |>
    collect() |>
    mutate(study_period_end = clock::add_months(max_obs_end, -6)) |>
    pull("study_period_end")
  study_period_end <- as.Date(study_period_end)
} else {
  study_period_end <- as.Date(NA)
}

if (str_detect(tolower(cdmName(cdm)), "vid")){
  cdm$observation_period <- cdm$observation_period |>
    inner_join (cdm$observation_period |>
                  group_by(person_id) |> 
                  summarise(
                    min_obs_start_date = min(observation_period_start_date),
                    min_obs_end_date = min(observation_period_end_date)
                  ),
                by = c("person_id", 
                       "observation_period_start_date" = "min_obs_start_date",
                       "observation_period_end_date" = "min_obs_end_date")) |>
    compute(temporary = FALSE, 
            name = "observation_period")
}
  
study_age_groups <- list(
  c(0, 3),
  c(4, 12),
  c(13, 18),
  c(19, 40),
  c(41, 60),
  c(61, 150)
)
study_sex <- c("Both", "Male", "Female")
study_prior_observation <- 365

# Instantiate Cohorts ----
info(logger, "Starting to instantiate cohorts")
source(here::here("Cohorts", "InstantiateCohorts.R"))
# denominator cohort - for incidence analysis
# jaki_outcome_cohort - for incidence outcome
# jaki_outcome_cohort_any - for incidence outcome
# jaki_cohort - for characterisation and drug utilisation
# jaki_indication_cohort - for characterisation 
# jaki_indication_cohort_any - for drug utilisation indication summary

# Results object  ----
results <- list()

# Get cdm summary ----
info(logger, "Getting cdm summary")
results[["snapshot"]] <- summariseOmopSnapshot(cdm)
results[["obs_period"]] <- summariseObservationPeriod(cdm$observation_period)

# Run incidence analysis ----
info(logger, "Starting incidence analysis")
source(here::here("Analyses", "Incidence.R"))

# Run characterisation ----
info(logger, "Starting characterisation analysis")
source(here::here("Analyses", "Characterisation.R"))

# Run drug utilisation ----
info(logger, "Starting drug utilisation analysis")
source(here::here("Analyses", "DrugUtilisation.R"))

# Export all the results ----
info(logger, "Exporting results")
results <- results |>
  vctrs::list_drop_empty() |>
  omopgenerics::bind() |>
  omopgenerics::newSummarisedResult()
exportSummarisedResult(results,
  minCellCount = min_cell_count,
  path = here::here("Results")
)
