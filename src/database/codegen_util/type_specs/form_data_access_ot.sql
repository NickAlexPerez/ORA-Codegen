CREATE OR REPLACE 
TYPE codegen_util.form_data_access_ot FORCE UNDER codegen_util.generator_form_ot (

  add_get_lock     NUMBER(1),
  add_row_types    NUMBER(1),
  add_forall       NUMBER(1),
  is_history_table NUMBER(1),
  trim_fields      NUMBER(1),
  use_type_pkg     NUMBER(1),

  ---------------------------------------------------------------------------------------------------------

  CONSTRUCTOR FUNCTION form_data_access_ot(self               IN OUT NOCOPY form_data_access_ot,
                                           p_add_get_lock     IN NUMBER,
                                           p_add_row_types    IN NUMBER,
                                           p_add_forall       IN NUMBER,
                                           p_is_history_table IN NUMBER,
                                           p_trim_fields      IN NUMBER,
                                           p_use_type_pkg     IN NUMBER,
                                           p_table            IN OUT NOCOPY codegen_util.table_definition_ot,
                                           p_options          IN OUT NOCOPY codegen_util.generator_options_ot,
                                           p_output           IN OUT NOCOPY codegen_util.generator_output_ot)
    RETURN SELF AS RESULT,

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE add_eff_date_variable(self    IN OUT NOCOPY form_data_access_ot,
                                         io_data IN OUT NOCOPY CLOB),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE add_call_reset_thru_date(self           IN OUT NOCOPY form_data_access_ot,
                                            io_data        IN OUT NOCOPY CLOB,
                                            p_eff_date_mod IN VARCHAR2 DEFAULT NULL),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE generate_header(self IN OUT NOCOPY form_data_access_ot),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_package_header(self    IN OUT NOCOPY form_data_access_ot,
                                        io_data IN OUT NOCOPY CLOB),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_header_row_exists(self    IN OUT NOCOPY form_data_access_ot,
                                           io_data IN OUT NOCOPY CLOB,
                                           p_name  IN VARCHAR2),

  --------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_header(self    IN OUT NOCOPY form_data_access_ot,
                                io_data IN OUT NOCOPY CLOB,
                                p_name  IN VARCHAR2),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_header_rt(self    IN OUT NOCOPY form_data_access_ot,
                                   io_data IN OUT NOCOPY CLOB,
                                   p_name  IN VARCHAR2),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_header_forall(self    IN OUT NOCOPY form_data_access_ot,
                                       io_data IN OUT NOCOPY CLOB,
                                       p_name  IN VARCHAR2),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_header_get(self    IN OUT NOCOPY form_data_access_ot,
                                    io_data IN OUT NOCOPY CLOB,
                                    p_name  IN VARCHAR2),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_package_body(self    IN OUT NOCOPY form_data_access_ot,
                                      io_data IN OUT NOCOPY CLOB),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_hist_reset_thru(self    IN OUT NOCOPY form_data_access_ot,
                                              io_data IN OUT NOCOPY CLOB),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_hist_ins(self    IN OUT NOCOPY form_data_access_ot,
                                       io_data IN OUT NOCOPY CLOB),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_ins(self    IN OUT NOCOPY form_data_access_ot,
                                  io_data IN OUT NOCOPY CLOB),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_ins_rt(self    IN OUT NOCOPY form_data_access_ot,
                                     io_data IN OUT NOCOPY CLOB),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_ins_forall(self    IN OUT NOCOPY form_data_access_ot,
                                         io_data IN OUT NOCOPY CLOB),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_upd(self    IN OUT NOCOPY form_data_access_ot,
                                  io_data IN OUT NOCOPY CLOB),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_upd_rt(self    IN OUT NOCOPY form_data_access_ot,
                                     io_data IN OUT NOCOPY CLOB),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_upd_forall(self    IN OUT NOCOPY form_data_access_ot,
                                         io_data IN OUT NOCOPY CLOB),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_upd_ins(self    IN OUT NOCOPY form_data_access_ot,
                                      io_data IN OUT NOCOPY CLOB),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_upd_ins_rt(self    IN OUT NOCOPY form_data_access_ot,
                                         io_data IN OUT NOCOPY CLOB),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_del(self    IN OUT NOCOPY form_data_access_ot,
                                  io_data IN OUT NOCOPY CLOB,
                                  p_name  IN VARCHAR2),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_get(self    IN OUT NOCOPY form_data_access_ot,
                                  io_data IN OUT NOCOPY CLOB,
                                  p_name  IN VARCHAR2),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_get_lock(self    IN OUT NOCOPY form_data_access_ot,
                                       io_data IN OUT NOCOPY CLOB,
                                       p_name  IN VARCHAR2),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_row_exists(self    IN OUT NOCOPY form_data_access_ot,
                                         io_data IN OUT NOCOPY CLOB,
                                         p_name  IN VARCHAR2),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE generate_body(self IN OUT NOCOPY form_data_access_ot),

  ---------------------------------------------------------------------------------------------------------

  OVERRIDING MEMBER PROCEDURE generate(self IN OUT NOCOPY form_data_access_ot)

  ---------------------------------------------------------------------------------------------------------

);
/


-- sqlcl_snapshot {"hash":"135bec39419874b6cdd0081953285e22995082c1","type":"TYPE_SPEC","name":"FORM_DATA_ACCESS_OT","schemaName":"codegen_util","sxml":""}