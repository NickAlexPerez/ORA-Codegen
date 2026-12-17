CREATE OR REPLACE 
TYPE codegen_util.generator_form_ot FORCE AS OBJECT (

  definition codegen_util.table_definition_ot,
  options    codegen_util.generator_options_ot,
  output     codegen_util.generator_output_ot,

  pk_columns   codegen_util.column_definition_tt,
  data_columns codegen_util.column_definition_tt,

  ---------------------------------------------------------------------------------------------------------

  CONSTRUCTOR FUNCTION generator_form_ot(self      IN OUT NOCOPY generator_form_ot,
                                         p_table   IN OUT NOCOPY codegen_util.table_definition_ot,
                                         p_options IN OUT NOCOPY codegen_util.generator_options_ot,
                                         p_output  IN OUT NOCOPY codegen_util.generator_output_ot)
    RETURN SELF AS RESULT,

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE initialize(self      IN OUT NOCOPY generator_form_ot,
                              p_table   IN OUT NOCOPY codegen_util.table_definition_ot,
                              p_options IN OUT NOCOPY codegen_util.generator_options_ot,
                              p_output  IN OUT NOCOPY codegen_util.generator_output_ot),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE prepare_generation(self IN OUT NOCOPY generator_form_ot),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE generate(self IN OUT NOCOPY generator_form_ot),

  --------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE put_line(self   IN OUT NOCOPY generator_form_ot,
                            p_data IN OUT NOCOPY CLOB,
                            p_line IN VARCHAR2),

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE put(self   IN OUT NOCOPY generator_form_ot,
                       p_data IN OUT NOCOPY CLOB,
                       p_text IN VARCHAR2)

  ---------------------------------------------------------------------------------------------------------

) NOT INSTANTIABLE NOT FINAL;
/

