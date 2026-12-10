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

if (nrow(cohortCount(cdm$denominator) |>
  filter(number_records > 0)) > 0) {
  info(logger, "Estimating incidence based on each JAK inhibitor")
  results[["incidence_individual"]] <- estimateIncidence(
    cdm = cdm,
    denominatorTable = "denominator",
    outcomeTable = "jaki_outcome_cohort",
    interval = "years",
    outcomeWashout = Inf,
    repeatedEvents = FALSE
  )

  info(logger, "Estimating incidence based on overall JAK inhibitors")
  results[["incidence_overall"]] <- estimateIncidence(
    cdm = cdm,
    denominatorTable = "denominator",
    outcomeTable = "jaki_outcome_cohort_any",
    interval = "years",
    outcomeWashout = Inf,
    repeatedEvents = FALSE
  )
} else {
  cli::cli_warn("Skipping incidence analysis as denominator cohort is empty")
}

if (nrow(cohortCount(cdm$denominator) |>
         filter(number_records > 0)) > 0) {
  info(logger, "Estimating incidence based on each JAK inhibitor")
  results[["incidence_individual_censor"]] <- estimateIncidence(
    cdm = cdm,
    denominatorTable = "denominator",
    outcomeTable = "jaki_outcome_cohort",
    censorTable = "jaki_outcome_cohort_any_first",
    interval = "years",
    outcomeWashout = Inf,
    repeatedEvents = FALSE
  )
  
  info(logger, "Estimating incidence based on overall JAK inhibitors")
  results[["incidence_overall_censor"]] <- estimateIncidence(
    cdm = cdm,
    denominatorTable = "denominator",
    outcomeTable = "jaki_outcome_cohort_any",
    censorTable = "jaki_outcome_cohort_any_first",
    interval = "years",
    outcomeWashout = Inf,
    repeatedEvents = FALSE
  )
} else {
  cli::cli_warn("Skipping incidence analysis as denominator cohort is empty")
}
