GRANT SELECT ON atelier.protocols,atelier.criteria,atelier.routes,atelier.readings,atelier.protocol_sheet TO lens_tikhonov_op,lens_tikhonov_ro;
GRANT INSERT ON atelier.routes,atelier.readings TO lens_tikhonov_op;
GRANT USAGE ON SEQUENCE atelier.readings_reading_id_seq TO lens_tikhonov_op;
