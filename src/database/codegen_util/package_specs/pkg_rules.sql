CREATE OR REPLACE 
PACKAGE codegen_util.pkg_rules IS

  ---------------------------------------------------------------------------------------------------------

  c_form_type_data_access CONSTANT NUMBER := 1;
  c_form_type_types       CONSTANT NUMBER := 2;
  c_form_type_log_trigger CONSTANT NUMBER := 3;

  ---------------------------------------------------------------------------------------------------------

  c_table_type_types          CONSTANT NUMBER := 1;
  c_table_type_access_regular CONSTANT NUMBER := 2;
  c_table_type_access_history CONSTANT NUMBER := 3;
  c_table_type_log            CONSTANT NUMBER := 4;

  ---------------------------------------------------------------------------------------------------------

  c_output_type_console CONSTANT NUMBER := 1;
  c_output_type_table   CONSTANT NUMBER := 2;

  ---------------------------------------------------------------------------------------------------------

END pkg_rules;
/
