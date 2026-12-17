CREATE OR REPLACE 
TYPE codegen_util.column_definition_ot FORCE AS OBJECT (

  id             NUMBER(9),
  name           VARCHAR2(64),
  datatype       VARCHAR2(64),
  data_length    NUMBER(9),
  data_precision NUMBER(9),
  data_scale     NUMBER(9),
  nullable       NUMBER(1),
  primary_key    NUMBER(1),

  ---------------------------------------------------------------------------------------------------------

  CONSTRUCTOR FUNCTION column_definition_ot(self             IN OUT NOCOPY column_definition_ot,
                                            p_id             IN NUMBER,
                                            p_name           IN VARCHAR2,
                                            p_datatype       IN VARCHAR2,
                                            p_data_length    IN NUMBER,
                                            p_data_precision IN NUMBER,
                                            p_data_scale     IN NUMBER,
                                            p_nullable       IN NUMBER,
                                            p_primary_key    IN NUMBER)
    RETURN SELF AS RESULT,

  ---------------------------------------------------------------------------------------------------------

  MEMBER FUNCTION format_name(self     IN OUT NOCOPY column_definition_ot,
                              p_prefix IN VARCHAR2 DEFAULT NULL)
    RETURN VARCHAR2,

  ---------------------------------------------------------------------------------------------------------

  MEMBER FUNCTION format_name_trimmed(self     IN OUT NOCOPY column_definition_ot,
                                      p_prefix IN VARCHAR2 DEFAULT NULL)
    RETURN VARCHAR2,

  ---------------------------------------------------------------------------------------------------------

  MEMBER FUNCTION is_thru_date(self IN OUT NOCOPY column_definition_ot)
    RETURN BOOLEAN,

  ---------------------------------------------------------------------------------------------------------

  MEMBER FUNCTION is_eff_date(self IN OUT NOCOPY column_definition_ot)
    RETURN BOOLEAN

  ---------------------------------------------------------------------------------------------------------
);
/
