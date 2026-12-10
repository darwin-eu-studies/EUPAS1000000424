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

# renv ----
renv::restore()

# load required packages ----
library(omopgenerics)
library(CDMConnector)
library(CodelistGenerator)
library(IncidencePrevalence)
library(PatientProfiles)
library(CohortCharacteristics)
library(DrugUtilisation)
library(CohortConstructor)
library(OmopSketch)
library(dplyr)
library(stringr)
library(DBI)
library(odbc)
library(RPostgres)
library(log4r)

# database details -----
db <- DBI::dbConnect("....")

# The name of your database to be used when reporting results
db_name <- "...."

# The name of the schema that contains the OMOP CDM with patient-level data
cdm_schema <- "...."

# The name of the schema where results tables will be created
write_schema <- "...."

# A prefix that will be used when creating any tables during the study execution
write_prefix <- "...."

cdm <- cdmFromCon(db, 
                  cdmName = db_name,
                  cdmSchema = cdm_schema, 
                  writeSchema = write_schema, 
                  writePrefix = write_prefix)

# set minimum cell count ----
min_cell_count <- 5

# run study -----
source("RunStudy.R")
