CREATE OR REPLACE PACKAGE BODY codegen_util.pkg_codegen IS

  ---------------------------------------------------------------------------------------------------------

  FUNCTION get_output(p_output_type IN NUMBER)
    RETURN codegen_util.generator_output_ot IS
    l_result codegen_util.generator_output_ot;
  BEGIN
    CASE p_output_type
      WHEN 1 THEN l_result := codegen_util.output_console_ot();
      WHEN 2 THEN l_result := codegen_util.output_table_ot();
      ELSE raise_application_error(-20001, 'Invalid output type specified');
    END CASE;

    RETURN l_result;
  EXCEPTION
    WHEN OTHERS THEN
      RAISE;
  END get_output;

  ---------------------------------------------------------------------------------------------------------

  FUNCTION get_table(p_schema IN VARCHAR2,
                     p_table  IN VARCHAR2)
    RETURN codegen_util.table_definition_ot IS
    l_columns     codegen_util.column_definition_tt;
    l_table       codegen_util.table_definition_ot;
    l_table_count NUMBER(9);
    l_pk_name     VARCHAR2(128);
  BEGIN
    SELECT COUNT(*)
      INTO l_table_count
      FROM all_tables
     WHERE owner      = p_schema
       AND table_name = p_table;

    IF l_table_count = 0 THEN
      raise_application_error(-20001, 'Specified table does not exist!');
    END IF;

    BEGIN
      SELECT constraint_name
        INTO l_pk_name
        FROM all_constraints
       WHERE constraint_type = 'P'
         AND owner      = p_schema
         AND table_name = p_table;
    EXCEPTION
      WHEN no_data_found THEN
        raise_application_error(-20001, 'Not building you code for a table without a primary key sucka!');
    END;

    SELECT codegen_util.column_definition_ot(p_id             => c.column_id,
                                            p_name           => lower(c.column_name),
                                            p_datatype       => c.data_type,
                                            p_data_length    => c.data_length,
                                            p_data_precision => c.data_precision,
                                            p_data_scale     => c.data_scale,
                                            p_nullable       => decode(c.nullable, 'Y', 1, 0),
                                            p_primary_key    => CASE WHEN pk.column_name IS NOT NULL THEN 1 ELSE 0 END)
      BULK COLLECT INTO l_columns
      FROM all_tab_cols c
      LEFT JOIN all_cons_columns pk
        ON pk.owner           = c.owner
       AND pk.constraint_name = l_pk_name
       AND pk.table_name      = c.table_name
       AND pk.column_name     = c.column_name
     WHERE c.owner      = p_schema
       AND c.table_name = p_table
     ORDER BY c.column_id;

    IF l_columns.count = 0 THEN
      raise_application_error(-20001, 'Specified table has no columns!');
    END IF;

    l_table := codegen_util.table_definition_ot(p_schema      => lower(p_schema),
                                               p_name        => lower(p_table),
                                               p_column_list => l_columns);

    RETURN l_table;
  EXCEPTION
    WHEN OTHERS THEN
      RAISE;
  END get_table;

  ---------------------------------------------------------------------------------------------------------

  FUNCTION get_options(p_comment_char IN VARCHAR2,
                       p_issue_key    IN VARCHAR2)
    RETURN codegen_util.generator_options_ot IS
    l_comment_char VARCHAR2(1);
    l_issue_key    VARCHAR2(32);
    l_author_name  VARCHAR2(30);
  BEGIN
    l_comment_char := coalesce(p_comment_char, '9');
    l_issue_key := coalesce(p_issue_key, 'ADD-ISSUE-KEY');
    l_author_name := trim(upper(substr(replace(coalesce(sys_context('APEX$SESSION','APP_USER'),
                                                        sys_context('USERENV', 'OS_USER')),
                                               'INNOUT\'),
                                       1, 30)));

    RETURN codegen_util.generator_options_ot(p_comment_char => l_comment_char,
                                            p_issue_key    => l_issue_key,
                                            p_author_name  => l_author_name);
  EXCEPTION
    WHEN OTHERS THEN
      RAISE;
  END get_options;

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
                          p_output_type      IN NUMBER DEFAULT codegen_util.pkg_rules.c_output_type_table) IS
    l_output  codegen_util.generator_output_ot;
    l_table   codegen_util.table_definition_ot;
    l_options codegen_util.generator_options_ot;
    l_form    codegen_util.form_data_access_ot;
  BEGIN
    l_output := get_output(p_output_type => p_output_type);
    l_table := get_table(p_schema => upper(p_owner),
                         p_table  => upper(p_table));
    l_options := get_options(p_comment_char => p_comment_char,
                             p_issue_key    => p_issue_key);
    l_form := codegen_util.form_data_access_ot(p_add_get_lock     => CASE WHEN p_add_get_lock THEN 1 ELSE 0 END,
                                              p_add_forall       => CASE WHEN p_add_forall THEN 1 ELSE 0 END,
                                              p_add_row_types    => CASE WHEN p_add_row_types THEN 1 ELSE 0 END,
                                              p_is_history_table => CASE WHEN p_is_history_table THEN 1 ELSE 0 END,
                                              p_trim_fields      => CASE WHEN p_trim_fields THEN 1 ELSE 0 END,
                                              p_use_type_pkg     => CASE WHEN p_use_type_pkg THEN 1 ELSE 0 END,
                                              p_table            => l_table,
                                              p_options          => l_options,
                                              p_output           => l_output);
    l_form.generate;
  EXCEPTION
    WHEN OTHERS THEN
      RAISE;
  END create_access;

  ---------------------------------------------------------------------------------------------------------

  PROCEDURE create_types(p_owner        IN all_tab_cols.owner%TYPE,
                         p_table        IN all_tab_cols.table_name%TYPE DEFAULT NULL,
                         p_comment_char IN VARCHAR2 DEFAULT '9',
                         p_issue_key    IN VARCHAR2 DEFAULT NULL,
                         p_output_type  IN NUMBER DEFAULT codegen_util.pkg_rules.c_output_type_table) IS
    l_output  codegen_util.generator_output_ot;
    l_table   codegen_util.table_definition_ot;
    l_options codegen_util.generator_options_ot;
    l_form    codegen_util.form_data_types_ot;
  BEGIN
    l_output := get_output(p_output_type => p_output_type);
    l_table := get_table(p_schema => upper(p_owner),
                         p_table  => upper(p_table));
    l_options := get_options(p_comment_char => p_comment_char,
                             p_issue_key    => p_issue_key);
    l_form := codegen_util.form_data_types_ot(p_table   => l_table,
                                             p_options => l_options,
                                             p_output  => l_output);
    l_form.generate;
  EXCEPTION
    WHEN OTHERS THEN
      RAISE;
  END create_types;

  ---------------------------------------------------------------------------------------------------------

  PROCEDURE create_log_trigger(p_owner        IN all_tab_cols.owner%TYPE,
                               p_table        IN all_tab_cols.table_name%TYPE,
                               p_comment_char IN VARCHAR2 DEFAULT '9',
                               p_issue_key    IN VARCHAR2 DEFAULT NULL,
                               p_output_type  IN NUMBER DEFAULT codegen_util.pkg_rules.c_output_type_table) IS
    l_output    codegen_util.generator_output_ot;
    l_log_table codegen_util.table_definition_ot;
    l_table     codegen_util.table_definition_ot;
    l_options   codegen_util.generator_options_ot;
    l_form      codegen_util.form_log_trigger_ot;
  BEGIN
    l_output := get_output(p_output_type => p_output_type);
    l_table := get_table(p_schema => upper(p_owner),
                         p_table  => upper(p_table));
    l_options := get_options(p_comment_char => p_comment_char,
                             p_issue_key    => p_issue_key);

    BEGIN
      l_log_table := get_table(p_schema => upper(p_owner),
                               p_table  => upper(p_table) || '_LOG');
    EXCEPTION
      WHEN OTHERS THEN
        raise_application_error(-20001, 'Invalid log table');
    END;

    l_form := codegen_util.form_log_trigger_ot(p_log_table => l_log_table,
                                              p_table     => l_table,
                                              p_options   => l_options,
                                              p_output    => l_output);
    l_form.generate;
  EXCEPTION
    WHEN OTHERS THEN
      RAISE;
  END create_log_trigger;

  ---------------------------------------------------------------------------------------------------------

END pkg_codegen;
/