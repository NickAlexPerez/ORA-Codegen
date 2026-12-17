CREATE OR REPLACE 
TYPE BODY codegen_util.form_log_trigger_ot AS

  ---------------------------------------------------------------------------------------------------------

  CONSTRUCTOR FUNCTION form_log_trigger_ot(self        IN OUT NOCOPY form_log_trigger_ot,
                                           p_log_table IN OUT NOCOPY codegen_util.table_definition_ot,
                                           p_table     IN OUT NOCOPY codegen_util.table_definition_ot,
                                           p_options   IN OUT NOCOPY codegen_util.generator_options_ot,
                                           p_output    IN OUT NOCOPY codegen_util.generator_output_ot)
    RETURN SELF AS RESULT AS
  BEGIN
    self.initialize(p_table   => p_table,
                    p_options => p_options,
                    p_output  => p_output);

    self.log_definition := p_log_table;

    RETURN;
  END form_log_trigger_ot;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE write_log_set_pk_cols(self         IN OUT NOCOPY form_log_trigger_ot,
                                         io_data      IN OUT NOCOPY CLOB,
                                         p_col_prefix IN VARCHAR2) IS
  BEGIN
    FOR i IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
      self.put_line(io_data, '    l_log.' || self.pk_columns(i).format_name || ' := :' || upper(p_col_prefix) || '.' || self.pk_columns(i).format_name || ';');
    END LOOP;
  END write_log_set_pk_cols;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE write_value_line(self         IN OUT NOCOPY form_log_trigger_ot,
                                    io_data      IN OUT NOCOPY CLOB,
                                    p_column     IN codegen_util.column_definition_ot,
                                    p_col_prefix IN VARCHAR2,
                                    p_indent     IN VARCHAR2) IS
  BEGIN
    IF p_column.datatype = 'DATE' THEN
      self.put_line(io_data, p_indent || 'IF :'|| upper(p_col_prefix) || '.' || lower(p_column.name) || ' = TRUNC(:'
                                               || upper(p_col_prefix) || '.' || lower(p_column.name) || ') THEN');
      self.put_line(io_data, p_indent || '  l_log.db' || lower(p_col_prefix) ||
                    '_value := TO_CHAR(:' || upper(p_col_prefix) || '.' || lower(p_column.name) || ',''MM/DD/YYYY'');');
      self.put_line(io_data, p_indent || 'ELSE');
      self.put_line(io_data, p_indent || '  l_log.db' || lower(p_col_prefix) ||
                    '_value := TO_CHAR(:'|| upper(p_col_prefix) || '.' || lower(p_column.name) || ',''MM/DD/YYYY HH24:MI:SS'');');
      self.put_line(io_data, p_indent || 'END IF;');
    ELSE
      self.put_line(io_data, p_indent || 'l_log.db' || lower(p_col_prefix) || '_value := :'|| upper(p_col_prefix) || '.' || lower(p_column.name) || ';');
    END IF;
  END write_value_line;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE write_log_inserting_section(self    IN OUT NOCOPY form_log_trigger_ot,
                                               io_data IN OUT NOCOPY CLOB) IS
  BEGIN
    self.put_line(io_data, '  IF INSERTING THEN');
    self.write_log_set_pk_cols(io_data      => io_data,
                               p_col_prefix => 'NEW');
    self.put_line(io_data, '    l_log.dbid        := ' || lower(self.definition.schema) || '.seq_' || lower(self.definition.name) || '_log.NEXTVAL;');
    self.put_line(io_data, '    l_log.dbfield     := ''Created'';');
    self.put_line(io_data, '    l_log.dbold_value := NULL;');
    self.put_line(io_data, '    l_log.dbnew_value := NULL;');
    self.put_line(io_data, '    INSERT INTO ' || lower(self.definition.schema) || '.' || lower(self.definition.name) || '_log VALUES l_log;');
    self.put_line(io_data, '  END IF;');
    self.put_line(io_data, NULL);
  END write_log_inserting_section;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE write_log_deleting_section(self    IN OUT NOCOPY form_log_trigger_ot,
                                              io_data IN OUT NOCOPY CLOB) IS
  BEGIN
    self.put_line(io_data, '  IF DELETING THEN');
    self.write_log_set_pk_cols(io_data      => io_data,
                               p_col_prefix => 'OLD');
    self.put_line(io_data, '    l_log.dbid        := ' || lower(self.definition.schema) || '.seq_' || lower(self.definition.name) || '_log.NEXTVAL;');
    self.put_line(io_data, '    l_log.dbfield     := ''Deleted'';');
    self.put_line(io_data, '    l_log.dbold_value := NULL;');
    self.put_line(io_data, '    l_log.dbnew_value := NULL;');
    self.put_line(io_data, '    INSERT INTO ' || lower(self.definition.schema) || '.' || lower(self.definition.name) || '_log VALUES l_log;');

    FOR i IN self.data_columns.FIRST .. self.data_columns.LAST LOOP
      self.put_line(io_data, NULL);
      self.put_line(io_data, '    l_log.dbid        := ' || lower(self.definition.schema) || '.seq_' || lower(self.definition.name) || '_log.NEXTVAL;');
      self.put_line(io_data, '    l_log.dbfield     := ''' || lower(self.data_columns(i).name) || ''';');
      self.put_line(io_data, '    l_log.dbnew_value := NULL;');
      self.write_value_line(io_data      => io_data,
                            p_column     => self.data_columns(i),
                            p_col_prefix => 'OLD',
                            p_indent     => '    ');
      self.put_line(io_data, '    INSERT INTO ' || lower(self.definition.schema) || '.' || lower(self.definition.name) || '_log VALUES l_log;');
    END LOOP;

    self.put_line(io_data, '  END IF;');
    self.put_line(io_data, NULL);
  END write_log_deleting_section;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE write_log_value_diff(self     IN OUT NOCOPY form_log_trigger_ot,
                                        io_data  IN OUT NOCOPY CLOB,
                                        p_column IN OUT NOCOPY codegen_util.column_definition_ot) IS
  BEGIN
      self.put_line(io_data, NULL);
      self.put_line(io_data, '    IF (:OLD.' || lower(p_column.name) || ' != :NEW.' || lower(p_column.name) || ') OR');
      self.put_line(io_data, '       (:OLD.' || lower(p_column.name) || ' IS NULL AND :NEW.' || lower(p_column.name) || ' IS NOT NULL) OR');
      self.put_line(io_data, '       (:OLD.' || lower(p_column.name) || ' IS NOT NULL AND :NEW.' || lower(p_column.name) || ' IS NULL) THEN');
      self.put_line(io_data, '      l_log.dbid        := ' || lower(self.definition.schema) || '.seq_' || lower(self.definition.name) || '_log.NEXTVAL;');
      self.put_line(io_data, '      l_log.dbfield     := ''' || lower(p_column.name) || ''';');
      self.write_value_line(io_data      => io_data,
                            p_column     => p_column,
                            p_col_prefix => 'OLD',
                            p_indent     => '      ');
      self.write_value_line(io_data      => io_data,
                            p_column     => p_column,
                            p_col_prefix => 'NEW',
                            p_indent     => '      ');
      self.put_line(io_data, '      INSERT INTO ' || lower(self.definition.schema) || '.' || lower(self.definition.name) || '_log VALUES l_log;');
      self.put_line(io_data, '    END IF;');
  END write_log_value_diff;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE write_log_updating_section(self    IN OUT NOCOPY form_log_trigger_ot,
                                              io_data IN OUT NOCOPY CLOB) IS
  BEGIN
    self.put_line(io_data, '  IF UPDATING THEN');
    self.write_log_set_pk_cols(io_data      => io_data,
                               p_col_prefix => 'OLD');

    FOR i IN self.definition.column_list.FIRST .. self.definition.column_list.LAST LOOP
      self.write_log_value_diff(io_data  => io_data,
                                p_column => self.definition.column_list(i));
    END LOOP;

    self.put_line(io_data, '  END IF;');
  END write_log_updating_section;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE generate_body(self IN OUT NOCOPY form_log_trigger_ot) AS
    l_data             CLOB;
    l_filename         VARCHAR2(100);
    l_username_column  codegen_util.column_definition_ot;
    l_module_column    codegen_util.column_definition_ot;
    l_action_column    codegen_util.column_definition_ot;
  BEGIN
    dbms_lob.createtemporary(lob_loc => l_data,
                             cache   => FALSE);

    self.put_line(l_data, 'CREATE OR REPLACE TRIGGER ' || lower(self.definition.schema) || '.' || lower(self.definition.name) || '_ariud ');
    self.put_line(l_data, '  AFTER INSERT OR UPDATE OR DELETE ON ' || lower(self.definition.schema) || '.' || lower(self.definition.name));
    self.put_line(l_data, '  FOR EACH ROW');
    self.put_line(l_data, 'DECLARE');
    self.put_line(l_data, '  l_log ' || lower(self.definition.schema) || '.' || lower(self.definition.name) || '_log%ROWTYPE;');
    self.put_line(l_data, 'BEGIN');

    l_username_column := self.log_definition.get_column_by_name('dbusername');
    l_module_column := self.log_definition.get_column_by_name('dbusername');
    l_action_column := self.log_definition.get_column_by_name('dbaction');

    IF self.definition.column_exists('dbtimestamp') THEN
      self.put_line(l_data,'  l_log.dbtimestamp := SYSDATE;');
    END IF;

    IF l_username_column IS NOT NULL THEN
      self.put_line(l_data,'  l_log.dbusername  := util_user.pkg_environment_api.get_username(p_length => ' || l_username_column.data_length || ');');
    END IF;

    IF self.definition.column_exists(p_column => 'dbuser_id') THEN
      self.put_line(l_data,'  l_log.dbuser_id   := authentication_user.pkg_user_ext.get_current_user_id;');
    END IF;

    IF l_module_column IS NOT NULL THEN
      self.put_line(l_data,'  l_log.dbmodule    := SUBSTR(SYS_CONTEXT(''USERENV'',''MODULE''),1,' || l_module_column.data_length || ');');
    END IF;

    IF l_action_column IS NOT NULL THEN
      self.put_line(l_data,'  l_log.dbaction    := SUBSTR(SYS_CONTEXT(''USERENV'',''ACTION''),1,' || l_action_column.data_length || ');');
    END IF;

    self.write_log_inserting_section(io_data => l_data);
    self.write_log_deleting_section(io_data => l_data);
    self.write_log_updating_section(io_data => l_data);
    self.put_line(l_data, 'END;');
    self.put_line(l_data, '/');

    l_filename := upper(self.definition.name) ||'_ARIUD.trg';

    self.output.write(p_filename => l_filename,
                      p_data     => l_data);

    dbms_lob.freetemporary(lob_loc => l_data);
  END generate_body;

  ---------------------------------------------------------------------------------------------------------

  OVERRIDING MEMBER PROCEDURE generate(self IN OUT NOCOPY form_log_trigger_ot) AS
  BEGIN
    self.prepare_generation;

    self.generate_body;
  END generate;

  ---------------------------------------------------------------------------------------------------------

END;
/
