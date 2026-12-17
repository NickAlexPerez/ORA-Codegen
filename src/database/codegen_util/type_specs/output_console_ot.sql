CREATE OR REPLACE 
TYPE codegen_util.output_console_ot FORCE UNDER codegen_util.generator_output_ot (

  ---------------------------------------------------------------------------------------------------------

  CONSTRUCTOR FUNCTION output_console_ot(self IN OUT NOCOPY output_console_ot)
    RETURN SELF AS RESULT,

  ---------------------------------------------------------------------------------------------------------

  OVERRIDING MEMBER PROCEDURE write(self       IN OUT NOCOPY output_console_ot,
                                    p_filename IN VARCHAR2,
                                    p_data     IN OUT NOCOPY CLOB)

  ---------------------------------------------------------------------------------------------------------

);
/
