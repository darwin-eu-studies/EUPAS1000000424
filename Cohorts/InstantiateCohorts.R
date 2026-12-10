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

# denominator cohort - for incidence analysis -----
info(logger, "Instantiating denominator cohort")
cdm <- generateDenominatorCohortSet(cdm,
  name = "denominator",
  cohortDateRange = c(
    study_period_start,
    study_period_end
  ),
  daysPriorObservation = study_prior_observation
)

# jaki_outcome_cohort - for incidence outcome -----
meds <- tibble(
  ingredient_name = c(
    "abrocitinib", "filgotinib", "baricitinib", "upadacitinib", "tofacitinib"
  ),
  concept_id = c(
    1758974, 35891916, 1510627, 1361580, 42904205
  )
)
jaki_codes <- getDrugIngredientCodes(cdm,
  name = meds |> pull("concept_id"),
  nameStyle = "{concept_name}"
)

info(logger, "Instantiating JAK-inhibitor outcomes cohorts")
cdm <- generateDrugUtilisationCohortSet(
  cdm = cdm,
  name = "jaki_outcome_cohort",
  conceptSet = jaki_codes,
  gapEra = 90
)

# jaki_outcome_cohort_any - for incidence outcome -----
cdm$jaki_outcome_cohort_any <- unionCohorts(
  cdm$jaki_outcome_cohort,
  cohortName = "jaki_any",
  name = "jaki_outcome_cohort_any"
)

cdm$jaki_outcome_cohort_any_first <- cdm$jaki_outcome_cohort_any |>
  requireIsFirstEntry(name = "jaki_outcome_cohort_any_first")

# jaki_cohort - for characterisation and drug utilisation  -----
info(logger, "Imposing constrains on JAK-inhibitor outcomes cohorts")
cdm$jaki_cohort <- cdm$jaki_outcome_cohort |>
  requireIsFirstEntry(name = "jaki_cohort") |>
  requireInDateRange(
    dateRange = c(
      study_period_start,
      study_period_end
    ),
    name = "jaki_cohort"
  ) |>
  requirePriorObservation(
    minPriorObservation = study_prior_observation,
    name = "jaki_cohort"
  ) |>
  requireAge(ageRange = c(0, 150))

# jaki_indication_cohort - for characterisation and drug utilisation -----
info(logger, "Instantiating indication cohorts")
indication_codes <- importCodelist(here::here("Cohorts", "indications"),
  type = "csv"
)
cdm$indications <- conceptCohort(
  cdm = cdm,
  conceptSet = indication_codes,
  name = "indications",
  exit = "event_start_date",
  subsetCohort = "jaki_cohort"
) |> 
  exitAtObservationEnd()

# jaki_indication_cohort_any ----
cdm$indications_any <- unionCohorts(
  cdm$indications,
  cohortName = "indication_any",
  name = "indications_any"
)
