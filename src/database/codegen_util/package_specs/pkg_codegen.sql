CREATE OR REPLACE 
PACKAGE codegen_util.pkg_codegen AUTHID current_user IS

  ---------------------------------------------------------------------------------------------------------

  PROCEDURE create_access(p_owner            IN VARCHAR2,
                          p_table            IN VARCHAR2,
                          p_add_get_lock     IN BOOLEAN DEFAULT FALSE,
                          p_add_forall       IN BOOLEAN DEFAULT FALSE,
                          p_add_row_types    IN BOOLEAN DEFAULT FALSE,
                          p_is_history_table IN BOOLEAN DEFAULT FALSE,
                          p_trim_fields      IN BOOLEAN DEFAULT FALSE,
                          p_comment_char     IN VARCHAR2 DEFAULT NULL,
                          p_use_type_pkg     IN BOOLEAN DEFAULT FALSE,
                          p_issue_key        IN VARCHAR2 DEFAULT NULL,
                          p_output_type      IN NUMBER DEFAULT codegen_util.pkg_rules.c_output_type_table);

  ---------------------------------------------------------------------------------------------------------

  PROCEDURE create_types(p_owner        IN all_tab_cols.owner%TYPE,
                         p_table        IN all_tab_cols.table_name%TYPE DEFAULT NULL,
                         p_comment_char IN VARCHAR2 DEFAULT '9',
                         p_issue_key    IN VARCHAR2 DEFAULT NULL,
                         p_output_type  IN NUMBER DEFAULT codegen_util.pkg_rules.c_output_type_table);

  ---------------------------------------------------------------------------------------------------------

  PROCEDURE create_log_trigger(p_owner        IN all_tab_cols.owner%TYPE,
                               p_table        IN all_tab_cols.table_name%TYPE,
                               p_comment_char IN VARCHAR2 DEFAULT '9',
                               p_issue_key    IN VARCHAR2 DEFAULT NULL,
                               p_output_type  IN NUMBER DEFAULT codegen_util.pkg_rules.c_output_type_table);

  ---------------------------------------------------------------------------------------------------------

END pkg_codegen;
/

