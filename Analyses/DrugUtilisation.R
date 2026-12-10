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

info(logger, "Summarising drug utilisation")
# treatment duration -----
for (i in seq_along(meds$ingredient_name)) {
  working_ingredient_name <- meds |>
    filter(ingredient_name == ingredient_name[i]) |>
    pull(ingredient_name)
  working_concept_id <- meds |>
    filter(ingredient_name == working_ingredient_name) |>
    pull(concept_id)
  working_cohort_id <- settings(cdm$jaki_cohort) |>
    filter(cohort_name == working_ingredient_name) |>
    pull(cohort_definition_id)

  if (nrow(cohortCount(cdm$jaki_cohort) |>
    filter(cohort_definition_id == working_cohort_id) |>
    filter(number_records > 0)) > 0) {
    cli::cli_inform("Summarising duration for {working_ingredient_name}")

    results[[paste0("duration_",
                    working_ingredient_name)]] <- summariseDrugUtilisation(
      cdm$jaki_cohort,
      cohortId = working_cohort_id,
      ingredientConceptId = working_concept_id,
      numberExposures = FALSE,
      numberEras = FALSE,
      daysExposed = TRUE,
      daysPrescribed = FALSE,
      timeToExposure = FALSE,
      initialExposureDuration = FALSE,
      initialQuantity = FALSE,
      cumulativeQuantity = FALSE,
      initialDailyDose = FALSE,
      cumulativeDose = FALSE
    )
  } else {
    cli::cli_inform("Skipping {working_ingredient_name} as empty cohort")
  }
}

info(logger, "Summarising indications")
# indications ----
results[["indications"]] <- summariseIndication(cdm$jaki_cohort,
  indicationCohortName = "indications_any",
  mutuallyExclusive = FALSE,
  indicationWindow = list(c(-Inf, 0)),
  unknownIndicationTable = "condition_occurrence"
)
