#!/usr/bin/env Rscript

# libraries
source("MNMLibraryCollection.R")
# load_rep_common_libraries()
load_database_interaction_libraries()

source("MNMDatabaseConnection.R")
source("MNMDatabaseToolbox.R")


# library("mapview") # debugging only
# mapviewOptions(platform = "mapdeck")



config_filepath <- file.path("./mnm_database_connection.conf")

commandline_args <- commandArgs(trailingOnly = TRUE)
if (length(commandline_args) > 0) {
  mirror <- commandline_args[1]
} else {
  mirror <- ""
  # mirror <- "-staging" # "-testing"
}


#_______________________________________________________________________________
#### LOCEVAL

# ... and mnmgwdb
locevaldb_mirror <- glue::glue("loceval{mirror}")

locevaldb <- connect_mnm_database(
  config_filepath,
  database_mirror = locevaldb_mirror
)
# keyring::keyring_delete(keyring = "mnmdb_temp")

# print(locevaldb$shellstring)


# Locations

stitch_table_connection(
  mnmdb = locevaldb,
  table_label = "LocationInfos",
  reference_table = "Locations",
  link_key_column = "location_id",
  lookup_columns = c("grts_address")
)

stitch_table_connection(
  mnmdb = locevaldb,
  table_label = "SampleUnits",
  reference_table = "Locations",
  link_key_column = "location_id",
  lookup_columns = c("grts_address")
)

stitch_table_connection(
  mnmdb = locevaldb,
  table_label = "Visits",
  reference_table = "Locations",
  link_key_column = "location_id",
  lookup_columns = c("grts_address")
)


stitch_table_connection(
  mnmdb = locevaldb,
  table_label = "LocationAssessments",
  reference_table = "Locations",
  link_key_column = "location_id",
  lookup_columns = c("grts_address")
)


stitch_table_connection(
  mnmdb = locevaldb,
  table_label = "LocationJournals",
  reference_table = "Locations",
  link_key_column = "location_id",
  lookup_columns = c("grts_address")
)


# SampleUnits

stitch_table_connection(
  mnmdb = locevaldb,
  table_label = "Replacements",
  reference_table = "SampleUnits",
  link_key_column = "sampleunit_id",
  lookup_columns = c("grts_address", "type"),
)

stitch_table_connection(
  mnmdb = locevaldb,
  table_label = "FieldCalendars",
  reference_table = "SampleUnits",
  link_key_column = "sampleunit_id",
  lookup_columns = c("grts_address", "type")
)

stitch_table_connection(
  mnmdb = locevaldb,
  table_label = "Visits",
  reference_table = "SampleUnits",
  link_key_column = "sampleunit_id",
  lookup_columns = c("grts_address", "type")
)

stitch_table_connection(
  mnmdb = locevaldb,
  table_label = "LocationAssessments",
  reference_table = "SampleUnits",
  link_key_column = "sampleunit_id",
  lookup_columns = c("grts_address", "type")
)

# Calendar

stitch_table_connection(
  mnmdb = locevaldb,
  table_label = "FieldCalendars",
  reference_table = "Visits",
  link_key_column = "visit_id",
  lookup_columns = c("grts_address", "type", "activity_group_id", "date_start")
)

stitch_table_connection(
  mnmdb = locevaldb,
  table_label = "Visits",
  reference_table = "FieldCalendars",
  link_key_column = "fieldcalendar_id",
  lookup_columns = c("grts_address", "type", "activity_group_id", "date_start")
)


# MHQ Polygons
#
stitch_table_connection(
  mnmdb = locevaldb,
  table_label = "MHQPolygons",
  reference_table = "Locations",
  link_key_column = "location_id",
  lookup_columns = c("grts_address")
)

stitch_table_connection(
  mnmdb = locevaldb,
  table_label = "MHQPolygons",
  reference_table = "SampleUnits",
  link_key_column = "sampleunit_id",
  lookup_columns = c("grts_address")
)





#_______________________________________________________________________________
#### MNMGWDB

# mirror from above
# mirror <- ""
# mirror <- "-staging"

# ... and mnmgwdb
mnmgwdb_mirror <- glue::glue("mnmgwdb{mirror}")

mnmgwdb <- connect_mnm_database(
  config_filepath,
  database_mirror = mnmgwdb_mirror
)

# print(mnmgwdb$shellstring)


stitch_table_connection(
  mnmdb = mnmgwdb,
  table_label = "SampleUnits",
  reference_table = "Locations",
  link_key_column = "location_id",
  lookup_columns = c("grts_address")
)


stitch_table_connection(
  mnmdb = mnmgwdb,
  table_label = "LocationInfos",
  reference_table = "Locations",
  link_key_column = "location_id",
  lookup_columns = c("grts_address")
)


stitch_table_connection(
  mnmdb = mnmgwdb,
  table_label = "LocationSoilInfos",
  reference_table = "Locations",
  link_key_column = "location_id",
  lookup_columns = c("grts_address")
)


stitch_table_connection(
  mnmdb = mnmgwdb,
  table_label = "LocationJournals",
  reference_table = "Locations",
  link_key_column = "location_id",
  lookup_columns = c("grts_address")
)


stitch_table_connection(
  mnmdb = mnmgwdb,
  table_label = "InstallationRemovals",
  reference_table = "Locations",
  link_key_column = "location_id",
  lookup_columns = c("grts_address")
)


# stitch_table_connection(
#   mnmdb = mnmgwdb,
#   table_label = "LocationEvaluations",
#   reference_table = "SampleUnits",
#   link_key_column = "sampleunit_id",
#   lookup_columns = c("grts_address", "type"),
#   reference_mod = function(x) if (x == "type") {"stratum"} else {x}
# )

# type and stratum must be matched
trgtab <- '"transfer"."LocationEvaluations"'
srctab <- 'SELECT
  sampleunit_id, grts_address, type
FROM "outbound"."SampleUnits" SU
LEFT JOIN (
  SELECT DISTINCT type, stratum
  FROM "metadata"."N2kHabStrata"
) AS STRATA
  ON STRATA.stratum = SU.stratum
'
update_string <- glue::glue("
UPDATE {trgtab} AS TRGTAB
  SET
    sampleunit_id = SRCTAB.sampleunit_id
  FROM ({srctab}) AS SRCTAB
  WHERE
   (TRGTAB.grts_address = SRCTAB.grts_address)
   AND (TRGTAB.type = SRCTAB.type)
;")

mnmgwdb$execute_sql(update_string, verbose = FALSE)



# --- new! ---
stitch_table_connection(
  mnmdb = mnmgwdb,
  table_label = "InstallationPoints",
  reference_table = "SampleUnits",
  link_key_column = "sampleunit_id",
  lookup_columns = c("grts_address", "stratum")
)


stitch_table_connection(
  mnmdb = mnmgwdb,
  table_label = "MHQPolygons",
  reference_table = "Locations",
  link_key_column = "location_id",
  lookup_columns = c("grts_address")
)

stitch_table_connection(
  mnmdb = mnmgwdb,
  table_label = "MHQPolygons",
  reference_table = "SampleUnits",
  link_key_column = "sampleunit_id",
  lookup_columns = c("grts_address")
)


# # the location id of coordinates is irrelevant
# stitch_table_connection(
#   mnmdb = mnmgwdb,
#   table_label = "Coordinates",
#   reference_table = "Locations",
#   link_key_column = "location_id",
#   lookup_columns = c("grts_address")
# )



# link FieldCalendars back to SampleUnits
stitch_table_connection(
  mnmdb = mnmgwdb,
  table_label = "FieldCalendars",
  reference_table = "SampleUnits",
  link_key_column = "sampleunit_id",
  lookup_columns = c("grts_address", "stratum")
  # reference_mod = function(x) if (x == "stratum") {"strata"} else {x}
)


# link FieldCalendars forward to Visits
stitch_table_connection(
  mnmdb = mnmgwdb,
  table_label = "FieldCalendars",
  reference_table = "Visits",
  link_key_column = "visit_id",
  lookup_columns = c("grts_address", "stratum", "activity_group_id", "date_start")
)


# link Visits back to Locations
stitch_table_connection(
  mnmdb = mnmgwdb,
  table_label = "Visits",
  reference_table = "Locations",
  link_key_column = "location_id",
  lookup_columns = c("grts_address")
)


# link Visits back to SampleUnits
stitch_table_connection(
  mnmdb = mnmgwdb,
  table_label = "Visits",
  reference_table = "SampleUnits",
  link_key_column = "sampleunit_id",
  lookup_columns = c("grts_address", "stratum")
  # reference_mod = function(x) if (x == "stratum") {"strata"} else {x}
)

# link Visits back to FieldCalendars
stitch_table_connection(
  mnmdb = mnmgwdb,
  table_label = "Visits",
  reference_table = "FieldCalendars",
  link_key_column = "fieldcalendar_id",
  lookup_columns = c("grts_address", "stratum", "activity_group_id", "date_start")
)


# mnmgwdb$query_table("Visits") %>%
#   count(is.na(sampleunit_id), is.na(fieldcalendar_id)) %>%
#   knitr::kable()



# REMOVED WIA/CSA/SPA


# there is `sampleunit_id` in "transfer"."ReplacementData"
# column names are non-standard, hence the "gefoefel".
trgtab <- '"transfer"."ReplacementData"'
srctab <- '"outbound"."SampleUnits"'
update_string <- glue::glue("
UPDATE {trgtab} AS TRGTAB
  SET
    sampleunit_id = SRCTAB.sampleunit_id
  FROM {srctab} AS SRCTAB
  WHERE
   (TRGTAB.grts_address_replacement = SRCTAB.grts_address)
   AND (TRGTAB.type = SRCTAB.stratum)
;")

mnmgwdb$execute_sql(update_string, verbose = FALSE)



# # no printout because this script is called as a helper from others.
# message("")
# message("________________________________________________________________")
# message(" >>>>>  Finished re-linking foreign keys. ")
# message("________________________________________________________________")



#_______________________________________________________________________________
#### MNMSURFDB

# mirror from above
# mirror <- "-staging"

# connect mnmsurfdb
mnmsurfdb_mirror <- glue::glue("mnmsurfdb{mirror}")

mnmsurfdb <- connect_mnm_database(
  config_filepath,
  database_mirror = mnmsurfdb_mirror
)

# print(mnmsurfdb$shellstring)


stitch_table_connection(
  mnmdb = mnmsurfdb,
  table_label = "SampleUnits",
  reference_table = "Locations",
  link_key_column = "location_id",
  lookup_columns = c("grts_address")
)


stitch_table_connection(
  mnmdb = mnmsurfdb,
  table_label = "LocationInfos",
  reference_table = "Locations",
  link_key_column = "location_id",
  lookup_columns = c("grts_address")
)


stitch_table_connection(
  mnmdb = mnmsurfdb,
  table_label = "LocationJournals",
  reference_table = "Locations",
  link_key_column = "location_id",
  lookup_columns = c("grts_address")
)


stitch_table_connection(
  mnmdb = mnmsurfdb,
  table_label = "LocationPlannings",
  reference_table = "Locations",
  link_key_column = "location_id",
  lookup_columns = c("grts_address")
)


# stitch_table_connection(
#   mnmdb = mnmsurfdb,
#   table_label = "LocationEvaluations",
#   reference_table = "SampleUnits",
#   link_key_column = "sampleunit_id",
#   lookup_columns = c("grts_address", "type"),
#   reference_mod = function(x) if (x == "type") {"stratum"} else {x}
# )

# type and stratum must be matched
trgtab <- '"transfer"."LocationEvaluations"'
srctab <- 'SELECT
  sampleunit_id, grts_address, type
FROM "outbound"."SampleUnits" SU
LEFT JOIN (
  SELECT DISTINCT type, stratum
  FROM "metadata"."N2kHabStrata"
) AS STRATA
  ON STRATA.stratum = SU.stratum
'
update_string <- glue::glue("
UPDATE {trgtab} AS TRGTAB
  SET
    sampleunit_id = SRCTAB.sampleunit_id
  FROM ({srctab}) AS SRCTAB
  WHERE
   (TRGTAB.grts_address = SRCTAB.grts_address)
   AND (TRGTAB.type = SRCTAB.type)
;")

mnmsurfdb$execute_sql(update_string, verbose = FALSE)


stitch_table_connection(
  mnmdb = mnmsurfdb,
  table_label = "MHQPolygons",
  reference_table = "Locations",
  link_key_column = "location_id",
  lookup_columns = c("grts_address")
)

stitch_table_connection(
  mnmdb = mnmsurfdb,
  table_label = "MHQPolygons",
  reference_table = "SampleUnits",
  link_key_column = "sampleunit_id",
  lookup_columns = c("grts_address")
)


# # the location id of coordinates is irrelevant
# stitch_table_connection(
#   mnmdb = mnmsurfdb,
#   table_label = "Coordinates",
#   reference_table = "Locations",
#   link_key_column = "location_id",
#   lookup_columns = c("grts_address")
# )




# link FieldCalendars back to SampleUnits
stitch_table_connection(
  mnmdb = mnmsurfdb,
  table_label = "FieldCalendars",
  reference_table = "SampleUnits",
  link_key_column = "sampleunit_id",
  lookup_columns = c("grts_address", "stratum")
)



# link Visits back to Locations
stitch_table_connection(
  mnmdb = mnmsurfdb,
  table_label = "Visits",
  reference_table = "Locations",
  link_key_column = "location_id",
  lookup_columns = c("grts_address")
)

# update `sampleunit_ids` on Visits? -> only indirect via FieldCalendars


# # link Visits back to SampleUnits and FieldCalendars
trgtab <- '"inbound"."Visits"'
srctab <- '"outbound"."FieldCalendars"'
update_string <- glue::glue("
UPDATE {trgtab} AS TRGTAB
  SET
    stratums = SRCTAB.stratums,
    sampleunit_ids = SRCTAB.sampleunit_ids,
    fieldcalendar_ids = SRCTAB.fieldcalendar_ids
  FROM (
    SELECT DISTINCT ON
        (grts_address, date_start, activity_group_id, matching_occasion)
      grts_address,
      date_start,
      activity_group_id,
      matching_occasion,
      ARRAY_AGG(DISTINCT stratum ORDER BY stratum) AS stratums,
      ARRAY_AGG(DISTINCT sampleunit_id ORDER BY sampleunit_id) AS sampleunit_ids,
      ARRAY_AGG(DISTINCT fieldcalendar_id ORDER BY fieldcalendar_id) AS fieldcalendar_ids
    FROM {srctab}
      WHERE NOT excluded
    GROUP BY
      grts_address, date_start, activity_group_id, matching_occasion
  ) AS SRCTAB
  WHERE
   (TRGTAB.grts_address = SRCTAB.grts_address)
   AND (TRGTAB.date_start = SRCTAB.date_start)
   AND (TRGTAB.activity_group_id = SRCTAB.activity_group_id)
   AND (SRCTAB.stratums && TRGTAB.stratums)
;")

mnmsurfdb$execute_sql(update_string, verbose = FALSE)


# link FieldCalendars back to Visits
trgtab <- '"outbound"."FieldCalendars"'
srctab <- '"inbound"."Visits"'
update_string <- glue::glue("
UPDATE {trgtab} AS TRGTAB
  SET
    visit_id = SRCTAB.visit_id
  FROM {srctab} AS SRCTAB
  WHERE
   (TRGTAB.grts_address = SRCTAB.grts_address)
   AND (TRGTAB.date_start = SRCTAB.date_start)
   AND (TRGTAB.activity_group_id = SRCTAB.activity_group_id)
   AND (TRGTAB.stratum = ANY(SRCTAB.stratums))
;")


mnmsurfdb$execute_sql(update_string, verbose = FALSE)


# link ChlorophyllMeasurements back to Locations
stitch_table_connection(
  mnmdb = mnmsurfdb,
  table_label = "ChlorophyllMeasurements",
  reference_table = "Locations",
  link_key_column = "location_id",
  lookup_columns = c("grts_address")
)

# mnmsurfdb$query_table("Visits") %>%
#   count(is.na(sampleunit_id), is.na(fieldcalendar_id)) %>%
#   knitr::kable()

# link Observations back to Visits
stitch_table_connection(
  mnmdb = mnmsurfdb,
  table_label = "Observations",
  reference_table = "Visits",
  link_key_column = "visit_id",
  lookup_columns =
    c("grts_address", "teammember_id", "date_visit")
)



# REMOVED WIA/CSA/SPA


# there is `sampleunit_id` in "transfer"."ReplacementData"
# column names are non-standard, hence the "gefoefel".
trgtab <- '"transfer"."ReplacementData"'
srctab <- '"outbound"."SampleUnits"'
update_string <- glue::glue("
UPDATE {trgtab} AS TRGTAB
  SET
    sampleunit_id = SRCTAB.sampleunit_id
  FROM {srctab} AS SRCTAB
  WHERE
   (TRGTAB.grts_address_replacement = SRCTAB.grts_address)
   AND (TRGTAB.type = SRCTAB.stratum)
;")

mnmsurfdb$execute_sql(update_string, verbose = FALSE)
