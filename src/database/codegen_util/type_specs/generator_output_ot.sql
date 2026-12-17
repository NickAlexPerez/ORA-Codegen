CREATE OR REPLACE 
TYPE codegen_util.generator_output_ot FORCE AS OBJECT (

  dummy NUMBER(1),

  ---------------------------------------------------------------------------------------------------------

  CONSTRUCTOR FUNCTION generator_output_ot(self IN OUT NOCOPY generator_output_ot)
    RETURN SELF AS RESULT,

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE write(self       IN OUT NOCOPY generator_output_ot,
                         p_filename IN VARCHAR2,
                         p_data     IN OUT NOCOPY CLOB)

  ---------------------------------------------------------------------------------------------------------

) NOT INSTANTIABLE NOT FINAL;
/

