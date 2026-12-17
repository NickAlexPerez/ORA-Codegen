CREATE OR REPLACE 
TYPE codegen_util.output_table_ot FORCE UNDER codegen_util.generator_output_ot (

  output_id NUMBER(9),
  seq_id    NUMBER(9),

  ---------------------------------------------------------------------------------------------------------

  CONSTRUCTOR FUNCTION output_table_ot(self IN OUT NOCOPY output_table_ot)
    RETURN SELF AS RESULT,

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE get_key(self     IN OUT NOCOPY output_table_ot,
                           o_output OUT NUMBER,
                           o_seq    OUT NUMBER),

  ---------------------------------------------------------------------------------------------------------

  OVERRIDING MEMBER PROCEDURE write(self       IN OUT NOCOPY output_table_ot,
                                    p_filename IN VARCHAR2,
                                    p_data     IN OUT NOCOPY CLOB)

  ---------------------------------------------------------------------------------------------------------

);
/
