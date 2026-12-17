CREATE OR REPLACE 
TYPE codegen_util.table_definition_ot FORCE AS OBJECT (

  schema VARCHAR2(64),
  name   VARCHAR2(64),

  column_list codegen_util.column_definition_tt,

  ---------------------------------------------------------------------------------------------------------

  CONSTRUCTOR FUNCTION table_definition_ot(self          IN OUT NOCOPY table_definition_ot,
                                           p_schema      IN VARCHAR2,
                                           p_name        IN VARCHAR2,
                                           p_column_list IN OUT NOCOPY codegen_util.column_definition_tt)
    RETURN SELF AS RESULT,

  ---------------------------------------------------------------------------------------------------------

  MEMBER FUNCTION get_pk_columns(self IN OUT NOCOPY table_definition_ot)
    RETURN codegen_util.column_definition_tt,

  ---------------------------------------------------------------------------------------------------------

  MEMBER FUNCTION get_data_columns(self IN OUT NOCOPY table_definition_ot)
    RETURN codegen_util.column_definition_tt,

  --------------------------------------------------------------------------------------------------------

  MEMBER FUNCTION get_column_by_name(self     IN OUT NOCOPY table_definition_ot,
                                     p_column IN VARCHAR2)
    RETURN codegen_util.column_definition_ot,

  --------------------------------------------------------------------------------------------------------

  MEMBER FUNCTION column_exists(self     IN OUT NOCOPY table_definition_ot,
                                p_column IN VARCHAR2)
    RETURN BOOLEAN

  ---------------------------------------------------------------------------------------------------------

);
/
