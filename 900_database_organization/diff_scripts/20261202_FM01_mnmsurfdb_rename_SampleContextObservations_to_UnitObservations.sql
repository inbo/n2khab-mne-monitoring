
BEGIN;

ALTER TABLE "inbound"."SampleContextObservations" RENAME TO "inbound"."UnitObservations";

ALTER TABLE "inbound"."UnitObservations" RENAME COLUMN samplecontextobservation_id TO unitobservation_id;


ALTER INDEX "SampleContextObservations_pkey" RENAME TO "SampleContextObservations_pkey"
    "Observations_grts_address_check"
    "SampleContextObservations_coverage_rate_check"
    "SampleContextObservations_coverage_rate_unit_check"
    "SampleContextObservations_emergents_check"
    "SampleContextObservations_emergents_unit_check"
    "SampleContextObservations_float_nymphaeids_check"
    "SampleContextObservations_float_nymphaeids_unit_check"
    "SampleContextObservations_float_pleustophytes_check"
    "SampleContextObservations_float_pleustophytes_unit_check"
    "SampleContextObservations_max_depth_cm_check"
    "SampleContextObservations_metaphyton_check"
    "SampleContextObservations_metaphyton_unit_check"
    "SampleContextObservations_submers_coverage_check"
    "SampleContextObservations_submers_pvi_check"

    "Observations_ogc_fid_not_null"
    "Observations_observation_id_not_null"
    "Observations_log_creator_not_null"
    "Observations_log_creation_not_null"
    "Observations_log_user_not_null"
    "Observations_log_update_not_null"
    "Observations_teammember_id_not_null"
    "Observations_date_visit_not_null"
    "Observations_location_not_null"
    "Observations_alert_not_null"
    "Observations_is_linked_to_visit_not_null"
    "SampleContextObservations_samplecontextobservation_id_not_null"


Triggers:
    log_samplecontextobservations BEFORE UPDATE ON inbound."SampleContextObservations" FOR EACH ROW EXECUTE FUNCTION metadata.sync_mod()

COMMIT;
