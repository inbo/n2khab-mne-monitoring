#!/usr/bin/env Rscript


#_______________________________________________________________________________
### (0) libraries

message("._______________________________________________________________.")
message("|  sideloading outbound.FieldCalendars and depdc to mnmsurfdb   |")
message("._______________________________________________________________.")


source("MNMLibraryCollection.R")
load_database_interaction_libraries()

source("MNMDatabaseConnection.R")
source("MNMDatabaseToolbox.R")

#_______________________________________________________________________________
### (I) connect

# credentials are stored for easy access
config_filepath <- file.path("./mnm_database_connection.conf")

# These replacements are injected to `loceval`, then transferred to `mnmsurfdb`
database_label <- "mnmsurfdb"

# commandline_args <- commandArgs(trailingOnly = TRUE)
# if (length(commandline_args) > 0) {
#   suffix <- commandline_args[1]
# } else {
#   suffix <- ""
#   # suffix <- "-staging" # "-testing"
# }
suffix <- "-staging" # "-testing"

### connect to database
mnmsurfdb <- connect_mnm_database(
  config_filepath,
  database_mirror = glue::glue("{database_label}{suffix}")
)
# keyring::keyring_delete(keyring = "mnmdb_temp")

message(mnmsurfdb$shellstring)


update_cascade_lookup <- parametrize_cascaded_update(mnmsurfdb)

#_______________________________________________________________________________
### (II) load REP

tic <- function(toc) round(Sys.time() - toc, 1)
toc <- Sys.time()

snippet_base_path <<- rprojroot::find_root(rprojroot::is_git_root)
# # TEMPORARY adjustment pointing to adjacent branch (wip)
# snippet_base_path <<- normalizePath(file.path(snippet_base_path, "..", "n2khab-mne-monitoring_support"))

fresh_snippet_path <- file.path("data", "fresh_snippet_workspace.RData")
reload_rep_code_snippets(fresh_snippet_path)
message(glue::glue("Good morning!
  Loading the REP data and snippets took {tic(toc)} seconds today."
))

verify_rep_objects()

if (nrow(different_checksums) > 0) {
  knitr::kable(different_checksums)
}

#_______________________________________________________________________________
### (III) assemble data

# read csv

all_2027q1_activities <- read.csv(
  file = file.path("sideload", "mnmsurfdb_2027Q1_locations.csv")
)

# check that all types are valid
n2khabstrata_lookup <- mnmsurfdb$query_lookup(
  "N2kHabStrata",
  characteristic_columns = c("stratum")
)

check_strata <- all_2027q1_activities %>%
  dplyr::anti_join(
    n2khabstrata_lookup, by = dplyr::join_by(stratum)
  )

if (nrow(check_strata) > 0) {
  knitr::kable(check_strata)
  stop("^ some strata were not found!")
}

# append the right activity group
chosen_activitygroup <- "SURFLENTDATACOLL"

activity_groupid_lookup <- mnmsurfdb$query_columns(
    table_label = "ActivityGroups",
    select_columns = c("activity_group", "activity_group_id")
  ) %>% dplyr::filter(activity_group == chosen_activitygroup)

all_2027q1_activities %<>%
  dplyr::select(-tidyselect::any_of(c("activity_group", "activity_group_id"))) %>%
  dplyr::mutate(activity_group = chosen_activitygroup) %>%
  dplyr::left_join(activity_groupid_lookup, by = "activity_group") %>%
  dplyr::select(-activity_group)


# duplicate for date
visit_dates <- as.Date(c("2027-01-01", "2027-02-01", "2027-03-01"))

all_2027q1_activities %<>%
  dplyr::select(-tidyselect::any_of(c("date_start"))) %>%
  dplyr::mutate(date_start = c(as.data.frame(visit_dates))) %>%
  tidyr::unnest(date_start)


# join geometry column based on grts
grts_mh <- n2khab::read_GRTSmh()

grts_mh_index <- dplyr::tibble(
    id = seq_len(terra::ncell(grts_mh)),
    grts_address = values(grts_mh)[, 1]
  ) %>%
  dplyr::filter(!is.na(grts_address))

all_locations <- all_2027q1_activities %>%
  distinct(grts_address) %>%
  add_point_coords_grts(
    grts_var = "grts_address",
    spatrast = grts_mh,
    spatrast_index = grts_mh_index
  )
# mapview::mapview(all_locations)

sf::st_geometry(all_locations) <- "wkb_geometry"

# more REP info:
# https://inbo.github.io/mnedesigndata/reference/

surf_calendar_rep <- fag_stratum_grts_calendar %>%
  dplyr::select(-grts_address) %>% rename(grts_address = grts_address_final) %>%
  dplyr::filter(
    dplyr::between(
    date_start, as.Date("2027-01-01"), as.Date("2031-12-31")),
    field_activity_group == "SURFLENTDATACOLL"
    ) %>%
  dplyr::mutate_at(dplyr::vars(stratum, field_activity_group, inaccessible), as.character) %>%
  dplyr::semi_join(all_2027q1_activities, by = dplyr::join_by(grts_address, stratum))

check_not_in_rep <- all_2027q1_activities %>%
  dplyr::anti_join(
    surf_calendar_rep, by = dplyr::join_by(grts_address)
  )

if (nrow(check_not_in_rep) > 0) {
  knitr::kable(check_not_in_rep)
  stop("^ some sideloaded sample units were not found in the REP information!")
}


#_______________________________________________________________________________
### sidetrack 1: MHQ assessment info

existing_sampleunits <- mnmsurfdb$query_table("SampleUnits")

sampleunit_extrainfo <- fag_stratum_grts_calendar %>%
  dplyr::left_join(
    stratum_grts_spsamples_lentic_sf %>%
      dplyr::distinct(grts_address_final, stratum, polygon_id),
    by = dplyr::join_by(grts_address_final, stratum)
  ) %>%
  dplyr::distinct(
    grts_address_final, stratum, assessed_in_field, assessment_date, polygon_id) %>%
  dplyr::mutate_at(dplyr::vars(stratum), as.character) %>%
  dplyr::rename(
    grts_address = grts_address_final,
    has_mhq_assessment = assessed_in_field,
    date_mhq_assessment = assessment_date
  ) %>%
  dplyr::filter_out(is.na(date_mhq_assessment) & is.na(polygon_id)) %>%
  dplyr::semi_join(
    existing_sampleunits,
    join_by(grts_address, stratum)
  )

# sampleunit_extrainfo %>% knitr::kable()


# temptable strategy
srctab <- glue::glue("temp_sampleunits_update")
trgtab <- mnmsurfdb$get_namestring("SampleUnits")
lookup_criteria <- unlist(lapply(
  c("grts_address", "stratum"),
  FUN = function(col) glue::glue("TRGTAB.{col} = SRCTAB.{col}")
))
update_columns <- unlist(lapply(
  c(
    "has_mhq_assessment",
    "date_mhq_assessment",
    "polygon_id"
  ),
  FUN = function(col) glue::glue("{col} = SRCTAB.{col}")
))


# store updates in temp table
DBI::dbWriteTable(
  mnmsurfdb$connection,
  name = srctab,
  value = sampleunit_extrainfo,
  overwrite = TRUE,
  temporary = TRUE
)


update_string <- glue::glue("
  UPDATE {trgtab} AS TRGTAB
    SET {paste0(update_columns, collapse = ', ')}
    FROM {srctab} AS SRCTAB
    WHERE
      ({paste0(lookup_criteria, collapse = ') AND (')})
  ;")

mnmsurfdb$execute_sql(update_string, verbose = FALSE)


mnmsurfdb$execute_sql(glue::glue("DROP TABLE {srctab};"), verbose = TRUE)



#_______________________________________________________________________________
### Locations

existing_locations <- mnmsurfdb$query_table("Locations")

new_locations <- all_locations %>%
  dplyr::anti_join(existing_locations, by = dplyr::join_by(grts_address))


# shift aquatic locations to `point_on_surface`
aquatic_location_polygons <- stratum_grts_spsamples_lentic_sf %>%
  select(-grts_address, -stratum) %>%
  rename(grts_address = grts_address_final) %>%
  distinct() %>%
  mutate(
    grts_address = as.integer(grts_address),
    is_cell_center = FALSE
  ) %>%
  semi_join(
    new_locations %>% sf::st_drop_geometry(),
    by = join_by(grts_address)
  )

aquatic_polygon_points <- aquatic_location_polygons %>%
  sf::st_point_on_surface() %>%
  filter_out(sf::st_is_empty(geom))
sf::st_geometry(aquatic_polygon_points) <- "wkb_geometry"

locations_upload <- bind_rows(
  new_locations %>%
    anti_join(
      aquatic_polygon_points %>%
        sf::st_drop_geometry(),
      by = join_by(grts_address)
    ),
  aquatic_polygon_points %>%
    select(grts_address, is_cell_center) %>%
    distinct()
  )


prior_empty <- locations_upload %>%
  filter(sf::st_is_empty(wkb_geometry))

if (nrow(prior_empty) > 0) {
  print(prior_empty %>% knitr::kable())
  stop("There are empty geometries prior to uploading the `Locations` table!")
}

locations_lookup <- update_cascade_lookup(
  table_label = "Locations",
  new_data = locations_upload,
  index_columns = c("location_id"),
  characteristic_columns = c("grts_address"),
  tabula_rasa = FALSE,
  verbose = TRUE
)

if (is.null(locations_lookup)) {
  locations_lookup <- mnmsurfdb$query_lookup(
    "Locations",
    characteristic_columns = c("grts_address")
  )
}

check_empty_geoms <- mnmsurfdb$query_table("Locations") %>%
  filter(sf::st_is_empty(wkb_geometry))

if (nrow(check_empty_geoms) > 0) {
  print(check_empty_geoms %>% knitr::kable())
  stop("There are empty geometries in the `Locations` table!")
}


### LocationCells
units_cell_polygon[["grts_address_final"]] <-
  as.integer(units_cell_polygon[["grts_address_final"]])

# unit geometries (cells):
location_cells <-
  units_cell_polygon %>%
  inner_join(
    locations_lookup,
    by = join_by(grts_address_final == grts_address),
    relationship = "one-to-many",
    unmatched = "drop"
  ) %>%
  select(-grts_address_final) %>%
  relocate(geometry, .after = last_col())

sf::st_geometry(location_cells) <- "wkb_geometry"
# glimpse(location_cells)

message("________________________________________________________________")
message(glue::glue("DELETE/INSERT of metadata.LocationCells"))

mnmsurfdb$execute_sql(
  glue::glue('DELETE  FROM "metadata"."LocationCells";'),
  verbose = TRUE
)

mnmsurfdb$insert_data(
  table_label = "LocationCells",
  upload_data = location_cells
)

# TODO in the `710_mnmsurfdb_update_REP.qmd` script, there are extra LocationCells
# but those are for replacements, so I reckon they are not needed.

#_______________________________________________________________________________
### SampleUnits

# assemble all data
# View(surf_calendar_rep[[1]][[1]])
# # SELECT DISTINCT scheme_ps_targetpanels_served FROM "outbound"."SampleUnits";
# View(scheme_ps_target_paneldesign)

# surf_calendar_rep_allpanels <- surf_calendar_rep %>%
#   tidyr::unnest(scheme_moco_ps) %>%
#   rename(
#     date_start_fixed = date_start,
#     date_start = date_start_upcoming
#   ) %>%
#   dplyr::left_join(
#     scheme_moco_ps_spsubset_panel_calendar,
#     by = dplyr::join_by(scheme, module_combo_code, panel_set, date_start),
#     relationship = "many-to-many",
#     suffix = c("", "_dup")
#   )


# from snippets: get calendar with attrs but do not filter year
# (the extra SampleUnits / activities are preponed from future panels)
fag_stratum_grts_calendar_attribs <-
  fag_stratum_grts_calendar %>%
  dplyr::filter(
    dplyr::between(
    date_start, as.Date("2027-01-01"), as.Date("2031-12-31")),
    field_activity_group == "SURFLENTDATACOLL"
    ) %>%
  select(
    scheme_moco_ps,
    stratum,
    grts_address,
    starts_with("date"),
    field_activity_group,
    rank
  ) %>%
  extend_and_update_scheme_attributes() %>%
  unnest_and_join_sampling_unit_attributes()

fag_stratum_grts_calendar_attribs <-
  fag_stratum_grts_calendar_attribs %>%
  nest_and_flatten_scheme_ps_targetpanel(include_old = TRUE, for_fag_occasions = TRUE) %>%
  mark_matching_occasions() %>%
  relocate(
    scheme_ps_targetpanels_served,
    schemes_served_all,
    starts_with("nr_schemes")
  ) %>%
  relocate(matching_occasion, .after = rank)

check_not_in_rep <- all_2027q1_activities %>%
  dplyr::anti_join(
    fag_stratum_grts_calendar_attribs, by = dplyr::join_by(grts_address)
  )

if (nrow(check_not_in_rep) > 0) {
  knitr::kable(check_not_in_rep)
  stop("^ some sideloaded sample units were not found in the REP information!")
}

# required fields in SampleUnits:
#   schemes
#   scheme_ps_targetpanels_served
#   domain_part
#   is_forest
#   in_mhq_samples
#   has_mhq_assessment
#   date_mhq_assessment
#   polygon_id
#   is_replacement
#   was_replaced_by_grts
#   archive_version_id

sample_unit_columns <- c(
  "grts_address",
  "stratum",
  "scheme_ps_targetpanels_served",
  "schemes",
  "domain_part",
  "is_forest",
  "in_mhq_samples",
  "has_mhq_assessment",
  "date_mhq_assessment",
  "polygon_id",
  "is_replacement",
  "was_replaced_by_grts"
)


sample_units_updated <- fag_stratum_grts_calendar_attribs %>%
  rename_grts_address_final_to_grts_address(keep_original = FALSE) %>%
  # only retain the activities for this scheme
  # otherwise there are duplicates (schemes filled differently on LOCEVAL)
  dplyr::filter(field_activity_group == "SURFLENTDATACOLL") %>%
  dplyr::rename(
    has_mhq_assessment = last_type_assessment_in_field,
    date_mhq_assessment = last_type_assessment,
    schemes = schemes_served_all
  ) %>%
  dplyr::left_join(
    stratum_grts_spsamples_lentic_sf %>%
      dplyr::distinct(grts_address_final, stratum, polygon_id) %>%
      rename(grts_address = grts_address_final),
    by = dplyr::join_by(grts_address, stratum)
  ) %>%
  dplyr::relocate(grts_address) %>%
  dplyr::relocate(grts_join_method, .after = grts_address) %>%
  dplyr::mutate(
    previous_notes = NA # FUTURE TODO
  ) %>%
  dplyr::mutate(
    # TODO should this be handled by `apply_local_replacement_to_grts`?
    was_replaced_by_grts = NA,
    is_replacement = FALSE
  ) %>%
  dplyr::distinct(!!!rlang::syms(sample_unit_columns)) %>%
  dplyr::mutate(dplyr::across(c(
      scheme_ps_targetpanels_served,
      stratum,
      domain_part,
      schemes
    ), as.character)
  )

# consolidate-schemes-served

trimlist <- \(x) lapply(x, FUN = \(y) stringr::str_trim(y, side = "both"))
consolidate <- \(x) sort(unique(unlist(trimlist(x))))

sample_units_updated <- sample_units_updated %>% mutate(
    schemes = stringr::str_split(schemes, "\\|"),
    scheme_ps_targetpanels_served = stringr::str_split(scheme_ps_targetpanels_served, "\\|")
  ) %>%
  group_by(
    # old-school manual group-summarize-ungroup (because `across` does not work in `.by`)
    across(c(-schemes, -scheme_ps_targetpanels_served))
  ) %>%
  summarize(
    # sort and collapse all unique schemes and scheme/targetpanel combinations
    schemes = paste0(consolidate(schemes), collapse = "|"),
    scheme_ps_targetpanels_served = paste0(consolidate(scheme_ps_targetpanels_served), collapse = "|"),
    .groups = "drop_last"
  ) %>%
  ungroup()



sample_units_to_upload <- sample_units_updated %>%
  dplyr::semi_join(
    all_2027q1_activities,
    by = dplyr::join_by(grts_address, stratum)
  ) %>%
  dplyr::left_join(
    locations_lookup,
    by = dplyr::join_by(grts_address),
    relationship = "many-to-one"
  ) %>%
  dplyr::mutate_at(
    # some locations on `oldpanels` have as.character('NA') values in bool columns
    dplyr::vars(is_forest, in_mhq_samples), \(x) ifelse(is.na(x) | grepl('NA', x), FALSE, x)
  ) %>%
  dplyr::distinct()


table_label <- "SampleUnits"
data_nouveau <- sample_units_to_upload
sampleunit_characols <- c("grts_address", "stratum")
index_column <- mnmsurfdb$get_primary_key(table_label)

distribution <- categorize_data_update(
  mnmdb = mnmsurfdb,
  table_label = table_label,
  data_future = data_nouveau,
  input_precedence_columns = precedence_columns[[table_label]],
  characteristic_columns = sampleunit_characols,
)
print_category_count(distribution, table_label)



sampleunits_lookup <- redistribute_calendar_data(
  mnmdb = mnmsurfdb,
  table_label = table_label,
  distribution = distribution,
  index_columns = c(index_column),
  characteristic_columns = sampleunit_characols,
  skip = list("update" = FALSE, "upload" = FALSE, "archive" = TRUE)
)


#_______________________________________________________________________________
### LocationInfos

new_locinfos <- sampleunits_lookup %>%
  dplyr::distinct(
    grts_address
  ) %>%
  dplyr::mutate(
    log_creator = "maintenance",
    log_creation = convert_timestamp_to_ms_character(Sys.time()),
    log_user = "maintenance",
    log_update = convert_timestamp_to_ms_character(Sys.time())
  )

new_locinfos <- new_locinfos %>%
  dplyr::anti_join(
    mnmsurfdb$query_table("LocationInfos"),
    by = join_by(grts_address)
  ) %>%
  dplyr::left_join(
    locations_lookup,
    by = join_by(grts_address),
  )

locationinfo_lookup <- update_cascade_lookup(
  table_label = "LocationInfos",
  new_data = new_locinfos,
  index_columns = c("locationinfo_id"),
  characteristic_columns = c("grts_address"),
  tabula_rasa = FALSE,
  verbose = TRUE
)

#_______________________________________________________________________________
### FieldCalendars: ONLY SIDELOADED

fieldcalendar_characols <- c(
    "grts_address",
    "stratum",
    "date_start",
    "activity_group_id"
  )

## get planned activities: each month for each focal GRTS
existing_calendars <- mnmsurfdb$query_columns("FieldCalendars", fieldcalendar_characols)

extra_calendars <- all_2027q1_activities %>%
  dplyr::anti_join(
    existing_calendars,
    by = dplyr::join_by(!!!rlang::syms(fieldcalendar_characols))
  ) %>%
  dplyr::mutate(
    is_sideloaded = TRUE,
    date_end = (date_start %m+% months(1)) - 1,
    activity_rank = 1,
    priority = 9,
    wait_any = FALSE,
    wait_watersurface = FALSE,
    wait_3260 = FALSE,
    wait_7220 = FALSE,
    wait_floating = FALSE,
    wait_obsolete_types = FALSE,
    is_frozen = FALSE
  ) %>%
  update_date_interval() %>%
  dplyr::left_join(
    sampleunits_lookup,
    by = dplyr::join_by(grts_address, stratum)
  ) %>%
  # dplyr::left_join(
  #   locations_lookup,
  #   by = dplyr::join_by(grts_address)
  # ) %>%
  dplyr::mutate_at(dplyr::vars(date_interval), as.character) %>%
  relocate(grts_address, stratum, sampleunit_id)


extra_calendars %>% knitr::kable()
# extra_calendars %>%
#   distinct(grts_address, stratum) %>%
#   count(grts_address) %>%
#   filter(n > 1) %>%
#   knitr::kable()


table_label <- "FieldCalendars"
data_nouveau <- extra_calendars
characteristic_columns <- fieldcalendar_characols
index_column <- mnmsurfdb$get_primary_key(table_label)


# data_nouveau %>% select(!!!characteristic_columns) %>% saveRDS("./dumps/datelink_older.rds")
# data_nouveau %>% select(!!!characteristic_columns) %>% write.csv2("./dumps/datelink_older.csv")
distribution <- categorize_data_update(
  mnmdb = mnmsurfdb,
  table_label = table_label,
  data_future = data_nouveau,
  input_precedence_columns = precedence_columns[[glue::glue("{table_label}")]],
  characteristic_columns = characteristic_columns,
  exclude_columns = c("sampleunit_id") #, "fieldactivitycalendar_id") # , "archive_version_id"
)
print_category_count(distribution, table_label)



distribution$to_upload <- distribution$to_upload %>%
  mutate(
    log_user = "maintenance",
    log_update = convert_timestamp_to_ms_character(Sys.time()),
    excluded = FALSE,
    is_frozen = FALSE,
    # no_visit_planned = FALSE,
    done_planning = FALSE
  )


fieldcalendar_lookup <- redistribute_calendar_data(
  mnmdb = mnmsurfdb,
  table_label = table_label,
  distribution = distribution,
  index_columns = c(index_column),
  characteristic_columns = characteristic_columns,
  skip = list("update" = FALSE, "upload" = FALSE, "archive" = TRUE)
)


#_______________________________________________________________________________
### Matching Occasions

# (ignored for those 15 locations: no multi-types registered)



#_______________________________________________________________________________
### Visits

stitch_visits <- function() {

  stitch_table_connection(
    mnmdb = mnmsurfdb,
    table_label = "Visits",
    reference_table = "Locations",
    link_key_column = "location_id",
    lookup_columns = c("grts_address")
  )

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

}
stitch_visits()

#_______________________________________________________________________________

visits_characols <- c(
  "grts_address",
  "activity_group_id",
  "date_start"
)

fieldcalendars_aggregated <- mnmsurfdb$query_columns(
    "FieldCalendars"    ,
    c(fieldcalendar_characols,
      "matching_occasion",
      "fieldcalendar_id",
      "sampleunit_id"
      )
  ) %>%
  arrange(stratum, activity_group_id, grts_address, fieldcalendar_id) %>%
  summarize(
    fieldcalendar_ids = list(fieldcalendar_id),
    stratums = list(stratum),
    sampleunit_ids = list(sampleunit_id),
    .by = c(grts_address, activity_group_id, date_start, matching_occasion)
  )

# fieldcalendars_aggregated %>% glimpse()

potential_visits <- fieldcalendars_aggregated %>%
  select(
    tidyselect::any_of(c(
      visits_characols,
      "stratums", "sampleunit_ids", "fieldcalendar_ids"
    ))
  ) %>%
  left_join(
    locations_lookup,
    by = join_by(grts_address)
  ) %>%
  mutate(
    log_user = "maintenance",
    log_update = convert_timestamp_to_ms_character(Sys.time()),
    issues = FALSE,
    visit_done = FALSE
  )


visits_upload <- potential_visits %>%
  anti_join(
    mnmsurfdb$query_table("Visits"),
    by = join_by(!!!visits_characols)
  )




selection_of_activities <- list(
  "LenticVisits" = activity_groupid_lookup %>%
    filter(grepl("^SURFLENT", activity_group)) %>%
    pull(activity_group_id) %>% unique, # /WIA
  # "PositioningVisits" = activity_groupid_lookup %>%
  #   filter(grepl("^SPATPOSIT", activity_group)) %>%
  #   pull(activity_group_id) %>% unique, # /SPA
  "LoticVisits" = activity_groupid_lookup %>%
    filter(grepl("^SURFLOT", activity_group)) %>%
    pull(activity_group_id) %>% unique # /CSA
)

append_defaults <- list(
  # "InstallationVisits" = function(df) df %>%
  #   mutate(
  #     no_diver = FALSE,
  #     soilprofile_unclear = FALSE
  #   ) # /WIA
)




remaining_new_visits <- visits_upload


# quick fix: convert array cols to string manually
table_info <- mnmsurfdb$load_table_info("Visits")
table_info %>% pull(datatype)
array_columns <- table_info %>%
  dplyr::filter(grepl("array|[[]]", tolower(datatype))) %>%
  dplyr::pull(column)


if (length(array_columns) > 0 && nrow(remaining_new_visits) > 0) {
  wrap_curls <- \(arr_str) paste0(c("{", arr_str, "}"), collapse = "")
  listpaste <- \(arr) paste0(unlist(arr), collapse = ",")
  upload_prep <- \(x) wrap_curls(listpaste(x))

  # upload_prep(remaining_new_visits[1, "stratums"])
  for (col in array_columns) {
    remaining_new_visits <- remaining_new_visits %>%
      dplyr::mutate(
        {{col}} := unlist(purrr::map(!!rlang::sym(col), upload_prep))
      )
  }
} # convert arrays to string


# remaining_new_visits %>% glimpse()

# table_label <- "LenticVisits"
for (table_label in names(selection_of_activities)) {

  # subset the data by using selection_of_activities -> activity_group_id's
  select_activities <- selection_of_activities[[table_label]]
  special_visits <- remaining_new_visits %>%
    filter(activity_group_id %in% select_activities)

  # extra columns
  if (table_label %in% names(append_defaults)) {
    special_visits <- append_defaults[[table_label]](special_visits)
  }

  # append=upload data to the activity table
  # double-check existing to avoid dups
  # existing <- mnmsurfdb$query_table(table_label)
  sa_lookup <- upload_and_lookup(
    mnmsurfdb,
    table_label = table_label,
    data_to_append = special_visits,
    characteristic_columns = visits_characols,
    index_columns = c("visit_id"),
    verbose = TRUE
  )

  # anti-join remaining_new_visits
  remaining_new_visits <- remaining_new_visits %>%
    anti_join(
      special_visits,
      by = join_by(
        fieldcalendar_ids,
        grts_address,
        stratums,
        activity_group_id,
        date_start)
    )

}



other_visits_lookup <- upload_and_lookup(
  mnmsurfdb,
  table_label = "OtherVisits",
  data_to_append = remaining_new_visits,
  characteristic_columns = visits_characols,
  index_columns = c("othervisit_id"),
  verbose = TRUE
)



stitch_visits()

mnmsurfdb$query_table("Visits") %>%
  count(
    is.na(location_id),
    is.na(sampleunit_ids),
    is.na(fieldcalendar_ids)
  ) %>%
  knitr::kable()




trgtab <- mnmsurfdb$get_namestring("Visits")
srctab <- mnmsurfdb$get_namestring("FieldCalendars")
link_key_column <- "archive_version_id"
lookup_criteria <- c("SRCTAB.visit_id = TRGTAB.visit_id ")

update_string <- glue::glue("
  UPDATE {trgtab} AS TRGTAB
    SET
      {link_key_column} = SRCTAB.{link_key_column}
    FROM {srctab} AS SRCTAB
    WHERE
     ({paste0(lookup_criteria, collapse = ') AND (')})
  ;")

mnmsurfdb$execute_sql(update_string)

mnmsurfdb$query_table("FieldCalendars") %>%
  anti_join(
    mnmsurfdb$query_table("VisitsUnnested"),
    by = join_by(fieldcalendar_id, archive_version_id)
  ) %>% nrow()



#_______________________________________________________________________________
### Wrap-up

update_landuse_in_locationinfos(mnmsurfdb)



out <- processx::run(
  "Rscript",
  c("102_re_link_foreign_keys.R", suffix),
  spinner = TRUE,
  echo = TRUE
)

#_______________________________________________________________________________


# there were empty fields which I did not noticed while testing
#   -> see post hoc script in dbdev_backlog/timeline/2026-12-18.md
