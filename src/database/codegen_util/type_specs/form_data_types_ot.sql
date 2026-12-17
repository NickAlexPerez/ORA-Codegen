CREATE OR REPLACE 
TYPE codegen_util.form_data_types_ot FORCE UNDER codegen_util.generator_form_ot (

  ---------------------------------------------------------------------------------------------------------

  CONSTRUCTOR FUNCTION form_data_types_ot(self      IN OUT NOCOPY form_data_types_ot,
                                          p_table   IN OUT NOCOPY codegen_util.table_definition_ot,
                                          p_options IN OUT NOCOPY codegen_util.generator_options_ot,
                                          p_output  IN OUT NOCOPY codegen_util.generator_output_ot)
    RETURN SELF AS RESULT,

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE generate_header(self IN OUT NOCOPY form_data_types_ot),

  ---------------------------------------------------------------------------------------------------------

  OVERRIDING MEMBER PROCEDURE generate(self IN OUT NOCOPY form_data_types_ot)

  ---------------------------------------------------------------------------------------------------------

);
/
