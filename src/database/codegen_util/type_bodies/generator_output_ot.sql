CREATE OR REPLACE 
TYPE BODY codegen_util.generator_output_ot AS

  ---------------------------------------------------------------------------------------------------------

  CONSTRUCTOR FUNCTION generator_output_ot(self IN OUT NOCOPY generator_output_ot)
    RETURN SELF AS RESULT AS
  BEGIN
    RETURN;
  END generator_output_ot;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE write(self       IN OUT NOCOPY generator_output_ot,
                         p_filename IN VARCHAR2,
                         p_data     IN OUT NOCOPY CLOB) AS
  BEGIN
    raise_application_error(-20001, 'Unimplemented procedure');
  END write;

  ---------------------------------------------------------------------------------------------------------

END;
/
