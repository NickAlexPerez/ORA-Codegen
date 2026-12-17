CREATE OR REPLACE TYPE codegen_util.form_log_trigger_ot FORCE UNDER codegen_util.generator_form_ot (

  log_definition codegen_util.table_definition_ot,

  ---------------------------------------------------------------------------------------------------------

  CONSTRUCTOR FUNCTION form_log_trigger_ot(self        IN OUT NOCOPY form_log_trigger_ot,
                                           p_log_table IN OUT NOCOPY codegen_util.table_definition_ot,
                                           p_table     IN OUT NOCOPY codegen_util.table_definition_ot,
                                           p_options   IN OUT NOCOPY codegen_util.generator_options_ot,
                                           p_output    IN OUT NOCOPY codegen_util.generator_output_ot)
    RETURN SELF AS RESULT,

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE write_log_set_pk_cols(self         IN OUT NOCOPY form_log_trigger_ot,
                                         io_data      IN OUT NOCOPY CLOB,
                                         p_col_prefix IN VARCHAR2),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE write_value_line(self         IN OUT NOCOPY form_log_trigger_ot,
                                    io_data      IN OUT NOCOPY CLOB,
                                    p_column     IN codegen_util.column_definition_ot,
                                    p_col_prefix IN VARCHAR2,
                                    p_indent     IN VARCHAR2),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE write_log_inserting_section(self    IN OUT NOCOPY form_log_trigger_ot,
                                               io_data IN OUT NOCOPY CLOB),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE write_log_deleting_section(self    IN OUT NOCOPY form_log_trigger_ot,
                                              io_data IN OUT NOCOPY CLOB),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE write_log_value_diff(self     IN OUT NOCOPY form_log_trigger_ot,
                                        io_data  IN OUT NOCOPY CLOB,
                                        p_column IN OUT NOCOPY codegen_util.column_definition_ot),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE write_log_updating_section(self    IN OUT NOCOPY form_log_trigger_ot,
                                              io_data IN OUT NOCOPY CLOB),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE generate_body(self IN OUT NOCOPY form_log_trigger_ot),

  ---------------------------------------------------------------------------------------------------------

  OVERRIDING MEMBER PROCEDURE generate(self IN OUT NOCOPY form_log_trigger_ot)

  ---------------------------------------------------------------------------------------------------------

);
/
