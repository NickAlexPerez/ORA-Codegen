CREATE OR REPLACE 
PACKAGE codegen_util.pkg_data_access_rules IS

  ---------------------------------------------------------------------------------------------------------

  c_name_ins             CONSTANT VARCHAR2(30) := 'ins';
  c_name_upd             CONSTANT VARCHAR2(30) := 'upd';
  c_name_upd_ins         CONSTANT VARCHAR2(30) := 'upd_ins';
  c_name_del             CONSTANT VARCHAR2(30) := 'del';
  c_name_del_gt          CONSTANT VARCHAR2(30) := 'del_gt';
  c_name_get             CONSTANT VARCHAR2(30) := 'get';
  c_name_get_lock        CONSTANT VARCHAR2(30) := 'get_lock';
  c_name_get_lock_eff    CONSTANT VARCHAR2(30) := 'get_lock_eff';
  c_name_get_eff         CONSTANT VARCHAR2(30) := 'get_eff';
  c_name_row_exists      CONSTANT VARCHAR2(30) := 'row_exists';
  c_name_row_exists_gt   CONSTANT VARCHAR2(30) := 'row_exists_gt';
  c_name_reset_thru_date CONSTANT VARCHAR2(30) := 'reset_thru_date';

  ---------------------------------------------------------------------------------------------------------

END pkg_data_access_rules;
/

