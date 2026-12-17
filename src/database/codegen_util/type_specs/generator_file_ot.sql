CREATE OR REPLACE 
TYPE codegen_util.generator_file_ot FORCE AS OBJECT (

  filename   VARCHAR2(128),
  table_type NUMBER(9),
  schema     VARCHAR2(32),
  table_name VARCHAR2(30)

  ---------------------------------------------------------------------------------------------------------

);
/

