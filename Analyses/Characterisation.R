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

info(logger, "Starting characterisation - cohort code use")
# cohort code use ----
for (i in seq_along(jaki_codes)) {
  working_codes <- jaki_codes[i]
  working_cohort <- getCohortId(
    cohort = cdm$jaki_cohort,
    cohortName = names(jaki_codes)[i]
  )
  results[[paste("cohort_codes_", i)]] <- summariseCohortCodeUse(
    x = working_codes,
    cdm,
    cohortTable = "jaki_cohort",
    cohortId = working_cohort
  )
}

info(logger, "Starting characterisation - cohort attrition")
# cohort attrition -----
results[["attrition"]] <- summariseCohortAttrition(cdm$jaki_cohort)

# characteristics -----
# add indication flag to use for stratification
info(logger, "Starting characterisation - adding intersection flags")
cdm$jaki_cohort <- cdm$jaki_cohort |> 
  addCohortIntersectFlag(targetCohortTable = "indications", 
                         window = c(-Inf, 0), 
                         nameStyle = "{cohort_name}")

indication_vars <- settings(cdm$indications) |> 
  pull("cohort_name") |> 
  purrr::map(~ .x) # make into list to get them independently

results[["chars"]] <- summariseCharacteristics(cdm$jaki_cohort,
                                               strata = indication_vars,
  ageGroup = study_age_groups,
  cohortIntersectDays = list(
    "Indications" = list(
      targetCohortTable = "indications",
      window = c(-Inf, 0)
    )), 
  cohortIntersectFlag = list(
    "Indications" = list(
      targetCohortTable = "indications",
      window = c(-Inf, 0) 
    ),
  "Prior JAK inhibitor use" = list(
    targetCohortTable = "jaki_cohort",
    window = c(-Inf, -1) 
  ))
)

# large scale characteristics -----
info(logger, "Starting characterisation - large scale characteristics")
results[["lsc"]] <- summariseLargeScaleCharacteristics(
  cdm$jaki_cohort,
  window = list(c(-Inf, 0),
                c(-365, 0)),
  episodeInWindow = "condition_occurrence"
)
