CREATE OR REPLACE 
TYPE BODY codegen_util.form_data_access_ot AS

  ---------------------------------------------------------------------------------------------------------

  CONSTRUCTOR FUNCTION form_data_access_ot(self               IN OUT NOCOPY form_data_access_ot,
                                           p_add_get_lock     IN NUMBER,
                                           p_add_row_types    IN NUMBER,
                                           p_add_forall       IN NUMBER,
                                           p_is_history_table IN NUMBER,
                                           p_trim_fields      IN NUMBER,
                                           p_use_type_pkg     IN NUMBER,
                                           p_table            IN OUT NOCOPY codegen_util.table_definition_ot,
                                           p_options          IN OUT NOCOPY codegen_util.generator_options_ot,
                                           p_output           IN OUT NOCOPY codegen_util.generator_output_ot)
    RETURN SELF AS RESULT AS
  BEGIN
    self.initialize(p_table   => p_table,
                    p_options => p_options,
                    p_output  => p_output);

    self.add_get_lock     := p_add_get_lock;
    self.add_row_types    := p_add_row_types;
    self.add_forall       := p_add_forall;
    self.is_history_table := p_is_history_table;
    self.trim_fields      := p_trim_fields;
    self.use_type_pkg     := p_use_type_pkg;

    RETURN;
  END form_data_access_ot;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE add_eff_date_variable(self    IN OUT NOCOPY form_data_access_ot,
                                         io_data IN OUT NOCOPY CLOB) IS
  BEGIN
    IF self.use_type_pkg = 1 THEN
      self.put_line(io_data, '    l_eff_date ' || lower(self.definition.schema) || '.pkg_' || lower(self.definition.name) || '_tp.dbeff_date_st;');
    ELSE
      self.put_line(io_data, '    l_eff_date ' || lower(self.definition.schema) || '.' || lower(self.definition.name) || '.dbeff_date%TYPE;');
    END IF;
  END add_eff_date_variable;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE add_call_reset_thru_date(self           IN OUT NOCOPY form_data_access_ot,
                                            io_data        IN OUT NOCOPY CLOB,
                                            p_eff_date_mod IN VARCHAR2 DEFAULT NULL) IS
    l_first_flag BOOLEAN;
    l_lpad_amt   NUMBER;
  BEGIN
    self.put(io_data, '      ' || codegen_util.pkg_data_access_rules.c_name_reset_thru_date || '(');
    l_first_flag := TRUE;

    FOR pk IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
      IF l_first_flag THEN
        l_first_flag := FALSE;
        l_lpad_amt   := 2;
      ELSE
        l_lpad_amt   := 24;
        self.put_line(io_data, ',');
      END IF;
      IF self.pk_columns(pk).is_eff_date THEN
        self.put(io_data, self.pk_columns(pk).format_name(p_prefix => 'p_') || ' => l_eff_date' || p_eff_date_mod);
      ELSE
        self.put(io_data, self.pk_columns(pk).format_name(p_prefix => 'p_') || ' => ' || self.pk_columns(pk).format_name(p_prefix => 'p_'));
      END IF;
    END LOOP;

    self.put_line(io_data, ');');
  END add_call_reset_thru_date;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE generate_header(self IN OUT NOCOPY form_data_access_ot) AS
    l_data     CLOB;
    l_filename VARCHAR2(100);
  BEGIN
    dbms_lob.createtemporary(lob_loc => l_data,
                             cache   => FALSE);

    self.put_line(l_data, 'CREATE OR REPLACE PACKAGE ' || lower(self.definition.schema) || '.pkg_' || lower(self.definition.name) || ' IS ');
    self.put_line(l_data, NULL);

    self.build_package_header(io_data => l_data);

    self.put_line(l_data, 'END pkg_' || lower(self.definition.name) || ';');
    self.put_line(l_data, '/');
    self.put_line(l_data, NULL);

    l_filename := 'PKG_' || upper(self.definition.name) || '.pks';

    self.output.write(p_filename => l_filename,
                      p_data     => l_data);

    dbms_lob.freetemporary(lob_loc => l_data);
  END generate_header;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_package_header(self    IN OUT NOCOPY form_data_access_ot,
                                        io_data IN OUT NOCOPY CLOB) AS
  BEGIN
    self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
    self.put_line(io_data, NULL);
    self.build_header(io_data => io_data,
                      p_name  => codegen_util.pkg_data_access_rules.c_name_ins);
    self.put_line(io_data, ';');
    self.put_line(io_data, NULL);

    IF self.add_row_types = 1 THEN
      self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
      self.put_line(io_data,  NULL);
      self.build_header_rt(io_data => io_data,
                           p_name  => codegen_util.pkg_data_access_rules.c_name_ins);
      self.put_line(io_data, ';');
      self.put_line(io_data, NULL);
    END IF;

    IF self.add_forall = 1 AND
       self.is_history_table = 0 AND
       self.data_columns.COUNT > 0 THEN
      self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
      self.put_line(io_data, NULL);
      self.build_header_forall(io_data => io_data,
                               p_name  => codegen_util.pkg_data_access_rules.c_name_ins);
      self.put_line(io_data, ';');
      self.put_line(io_data, NULL);
    END IF;

    IF self.pk_columns.COUNT > 0 AND
      (self.is_history_table = 0 OR
       NOT self.definition.column_exists(p_column => 'DBDATE_SEQ')) THEN
      self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
      self.put_line(io_data, NULL);
      self.build_header(io_data => io_data,
                        p_name  => codegen_util.pkg_data_access_rules.c_name_upd);
      self.put_line(io_data, ';');
      self.put_line(io_data, NULL);

      IF self.add_row_types = 1 THEN
        self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
        self.put_line(io_data, NULL);
        self.build_header_rt(io_data => io_data,
                             p_name  => codegen_util.pkg_data_access_rules.c_name_upd);
        self.put_line(io_data, ';');
        self.put_line(io_data, NULL);
      END IF;

      IF self.add_forall = 1 AND
         self.is_history_table = 0 AND
         self.data_columns.COUNT > 0 THEN
        self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
        self.put_line(io_data, NULL);
        self.build_header_forall(io_data => io_data,
                                 p_name  => codegen_util.pkg_data_access_rules.c_name_upd);
        self.put_line(io_data, ';');
        self.put_line(io_data, NULL);
      END IF;

      self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
      self.put_line(io_data, NULL);
      self.build_header(io_data => io_data,
                        p_name  => codegen_util.pkg_data_access_rules.c_name_upd_ins);
      self.put_line(io_data, ';');
      self.put_line(io_data, NULL);

      IF self.add_row_types = 1 THEN
        self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
        self.put_line(io_data, NULL);
        self.build_header_rt(io_data => io_data,
                             p_name  => codegen_util.pkg_data_access_rules.c_name_upd_ins);
        self.put_line(io_data, ';');
        self.put_line(io_data, NULL);
      END IF;
    END IF;

    self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
    self.put_line(io_data, NULL);
    self.build_header(io_data => io_data,
                      p_name  => codegen_util.pkg_data_access_rules.c_name_del);
    self.put_line(io_data, ';');
    self.put_line(io_data, NULL);

    IF self.is_history_table = 1 THEN
      self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
      self.put_line(io_data, NULL);
      self.build_header(io_data => io_data,
                        p_name  => codegen_util.pkg_data_access_rules.c_name_del_gt);
      self.put_line(io_data, ';');
      self.put_line(io_data, NULL);
    END IF;

    self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
    self.put_line(io_data, NULL);
    self.build_header_get(io_data => io_data,
                          p_name  => codegen_util.pkg_data_access_rules.c_name_get);
    self.put_line(io_data, ';');
    self.put_line(io_data, NULL);

    IF self.is_history_table = 1 THEN
      self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
      self.put_line(io_data, NULL);
      self.build_header_get(io_data => io_data,
                            p_name  => codegen_util.pkg_data_access_rules.c_name_get_eff);
      self.put_line(io_data, ';');
      self.put_line(io_data, NULL);
    END IF;

    IF self.add_get_lock = 1 THEN
      self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
      self.put_line(io_data, NULL);
      self.build_header_get(io_data => io_data,
                            p_name  => codegen_util.pkg_data_access_rules.c_name_get_lock);
      self.put_line(io_data, ';');
      self.put_line(io_data, NULL);

      IF self.is_history_table = 1 THEN
        self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
        self.put_line(io_data, NULL);
        self.build_header_get(io_data => io_data,
                              p_name  => codegen_util.pkg_data_access_rules.c_name_get_lock_eff);
        self.put_line(io_data, ';');
        self.put_line(io_data, NULL);
      END IF;
    END IF;

    self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
    self.put_line(io_data, NULL);
    self.build_header_row_exists(io_data => io_data,
                                 p_name  => codegen_util.pkg_data_access_rules.c_name_row_exists);
    self.put_line(io_data, ';');
    self.put_line(io_data, NULL);

    IF self.is_history_table = 1 THEN
      self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
      self.put_line(io_data, NULL);
      self.build_header_row_exists(io_data => io_data,
                                   p_name  => codegen_util.pkg_data_access_rules.c_name_row_exists_gt);
      self.put_line(io_data, ';');
      self.put_line(io_data, NULL);
    END IF;

    self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
    self.put_line(io_data, NULL);
  END build_package_header;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_header_rt(self    IN OUT NOCOPY form_data_access_ot,
                                   io_data IN OUT NOCOPY CLOB,
                                   p_name  IN VARCHAR2) AS
  BEGIN
    IF self.use_type_pkg = 1 THEN
      self.put_line(io_data,
                    '  PROCEDURE ' || p_name || '(p_rec IN ' || lower(self.definition.schema) || '.pkg_' || lower(self.definition.name) || '_tp.rt' );
    ELSE
      self.put_line(io_data,
                    '  PROCEDURE ' || p_name || '(p_rec IN ' || lower(self.definition.schema) || '.' || lower(self.definition.name) || '%ROWTYPE' );
    END IF;

    IF p_name IN (codegen_util.pkg_data_access_rules.c_name_upd, codegen_util.pkg_data_access_rules.c_name_upd_ins) THEN
      self.put_line(io_data,
                    lpad(',',length(p_name) + 13,' ')|| 'p_ignore_if_null IN BOOLEAN DEFAULT TRUE');
    END IF;
    self.put_line(io_data,
                  lpad(')',length(p_name) + 13,' '));
  END build_header_rt;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_header_forall(self    IN OUT NOCOPY form_data_access_ot,
                                       io_data IN OUT NOCOPY CLOB,
                                       p_name  IN VARCHAR2) AS
  BEGIN
    self.put_line(io_data,
                  '  PROCEDURE ' || p_name || '(p_recs IN ' || lower(self.definition.schema) || '.pkg_' || lower(self.definition.name) || '_tp.aat' );

    IF p_name IN (codegen_util.pkg_data_access_rules.c_name_upd, codegen_util.pkg_data_access_rules.c_name_upd_ins) THEN
      self.put_line(io_data,
                    lpad(',',length(p_name) + 13,' ')|| 'p_ignore_if_null IN BOOLEAN DEFAULT TRUE');
    END IF;
    self.put_line(io_data,
                  lpad(')',length(p_name) + 13,' '));
  END build_header_forall;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_header_get(self    IN OUT NOCOPY form_data_access_ot,
                                    io_data IN OUT NOCOPY CLOB,
                                    p_name  IN VARCHAR2) AS
    l_line      VARCHAR2(4000);
    l_pk_column codegen_util.column_definition_ot;
    l_add_comma BOOLEAN;
  BEGIN
    l_line := '  FUNCTION ' || p_name || '(';
    l_add_comma := FALSE;
    FOR pk IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
      l_pk_column := self.pk_columns(pk);

      IF l_add_comma THEN
        l_line := ',';
      ELSE
        l_add_comma := TRUE;
      END IF;

      IF self.use_type_pkg = 1 THEN
        l_line := l_line || l_pk_column.format_name(p_prefix => 'p_') || ' IN ' || self.definition.schema || '.pkg_' || self.definition.name || '_tp.' || l_pk_column.format_name() || '_st';
      ELSE
        l_line := l_line || l_pk_column.format_name(p_prefix => 'p_') || ' IN ' || self.definition.schema || '.' || self.definition.name || '.' || l_pk_column.format_name() || '%TYPE';
      END IF;
      self.put_line(io_data, l_line);
      l_line := NULL;
    END LOOP;
    IF p_name IN (codegen_util.pkg_data_access_rules.c_name_get_lock, codegen_util.pkg_data_access_rules.c_name_get_lock_eff) THEN
      self.put_line(io_data,
                    '                    ,p_lock_id IN locks_user.pkg_user_lock_tp.dblock_id_st)');
    ELSE
      self.put_line(io_data,
                    '               )');
    END IF;
    IF self.use_type_pkg = 1 THEN
      self.put_line(io_data,
                    '  RETURN ' || lower(self.definition.schema) || '.pkg_' || lower(self.definition.name) || '_tp.rt' );
    ELSE
      self.put_line(io_data,
                    '  RETURN ' || lower(self.definition.schema) || '.' || lower(self.definition.name) || '%ROWTYPE' );
    END IF;
  END build_header_get;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_header_row_exists(self    IN OUT NOCOPY form_data_access_ot,
                                           io_data IN OUT NOCOPY CLOB,
                                           p_name  IN VARCHAR2) AS
    l_line VARCHAR2(4000);
  BEGIN
    self.put_line(io_data, '  FUNCTION ' || p_name || '(');

    FOR pk IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
      l_line := NULL;

      IF pk > 1 THEN
        l_line := ',';
      END IF;

      IF self.use_type_pkg = 1 THEN
        l_line := l_line || self.pk_columns(pk).format_name(p_prefix => 'p_') || ' IN ' || self.definition.schema || '.pkg_' || self.definition.name || '_tp.' || self.pk_columns(pk).format_name || '_st';
      ELSE
        l_line := l_line || self.pk_columns(pk).format_name(p_prefix => 'p_') || ' IN ' || self.definition.schema || '.' || self.definition.name || '.' || self.pk_columns(pk).format_name || '%TYPE';
      END IF;

      self.put_line(io_data, l_line);
    END LOOP;

    self.put_line(io_data, '                     )');
    self.put_line(io_data, '  RETURN BOOLEAN');
  END build_header_row_exists;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_package_body(self    IN OUT NOCOPY form_data_access_ot,
                                      io_data IN OUT NOCOPY CLOB) AS
  BEGIN
    IF self.is_history_table = 1 THEN
      self.build_body_hist_reset_thru(io_data => io_data);
      self.build_body_hist_ins(io_data => io_data);
    ELSE
      self.build_body_ins(io_data => io_data);
    END IF;

    IF self.add_row_types = 1 THEN
      self.build_body_ins_rt(io_data => io_data);
    END IF;

    IF self.add_forall = 1 AND
       NOT self.is_history_table = 1 THEN
      self.build_body_ins_forall(io_data => io_data);
    END IF;

    IF self.data_columns.COUNT > 0 THEN
      IF NOT self.is_history_table = 1 OR NOT self.definition.column_exists(p_column => 'DBDATE_SEQ') THEN
        self.build_body_upd(io_data => io_data);

        IF self.add_row_types = 1 THEN
          self.build_body_upd_rt(io_data => io_data);
        END IF;

        IF self.add_forall = 1 AND
           NOT self.is_history_table = 1 AND
           self.data_columns.COUNT > 0 THEN
          self.build_body_upd_forall(io_data => io_data);
        END IF;

        self.build_body_upd_ins(io_data => io_data);

        IF self.add_row_types = 1 THEN
          self.build_body_upd_ins_rt(io_data => io_data);
        END IF;
      END IF;
    END IF;

    self.build_body_del(io_data => io_data,
                        p_name  => codegen_util.pkg_data_access_rules.c_name_del);
    IF self.is_history_table = 1 THEN
      self.build_body_del(io_data => io_data,
                          p_name  => codegen_util.pkg_data_access_rules.c_name_del_gt);
    END IF;

    self.build_body_get(io_data => io_data,
                        p_name  => codegen_util.pkg_data_access_rules.c_name_get);
    IF self.is_history_table = 1 THEN
      self.build_body_get(io_data => io_data,
                          p_name  => codegen_util.pkg_data_access_rules.c_name_get_eff);
    END IF;

    IF self.add_get_lock = 1 THEN
     self.build_body_get_lock(io_data => io_data,
                              p_name  => codegen_util.pkg_data_access_rules.c_name_get_lock);
      IF self.is_history_table = 1 THEN
        self.build_body_get_lock(io_data => io_data,
                                 p_name  => codegen_util.pkg_data_access_rules.c_name_get_lock_eff);
      END IF;
    END IF;

   self.build_body_row_exists(io_data => io_data,
                              p_name  => codegen_util.pkg_data_access_rules.c_name_row_exists);

    IF self.is_history_table = 1 THEN
      self.build_body_row_exists(io_data => io_data,
                                 p_name  => codegen_util.pkg_data_access_rules.c_name_row_exists_gt);
    END IF;

    self.put_line(io_data, NULL);
    self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
  END build_package_body;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_hist_reset_thru(self    IN OUT NOCOPY form_data_access_ot,
                                              io_data IN OUT NOCOPY CLOB) IS
    l_first_flag BOOLEAN;
    l_lpad_amt   NUMBER;
  BEGIN
    self.put_line(io_data, NULL);
    self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
    self.put_line(io_data, NULL);
    self.build_header(io_data => io_data,
                      p_name  => codegen_util.pkg_data_access_rules.c_name_reset_thru_date);
    self.put_line(io_data, '  IS');

    IF self.use_type_pkg = 1 THEN
      self.put_line(io_data, '    l_rec           ' || lower(self.definition.schema) || '.pkg_' || lower(self.definition.name) || '_tp.rt;');
    ELSE
      self.put_line(io_data, '    l_rec           ' || lower(self.definition.schema) || '.' || lower(self.definition.name) || '%ROWTYPE;');
    END IF;

    self.add_eff_date_variable(io_data => io_data);

    IF self.use_type_pkg = 1 THEN
      self.put_line(io_data, '    l_next_eff_date ' || lower(self.definition.schema) || '.pkg_' || lower(self.definition.name) || '_tp.dbeff_date_st;');
    ELSE
      self.put_line(io_data, '    l_next_eff_date ' || lower(self.definition.schema) || '.' || lower(self.definition.name) || '.dbeff_date%TYPE;');
    END IF;

    self.put_line(io_data, '  BEGIN');
    self.put_line(io_data, '    l_eff_date := TRUNC(p_eff_date);');
    self.put(io_data, '    l_rec      := get_eff(');
    l_first_flag := TRUE;

    FOR pk IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
      IF l_first_flag THEN
        l_first_flag := FALSE;
        l_lpad_amt   := 2;
      ELSE
        l_lpad_amt   := 28;
        self.put_line(io_data, ',');
      END IF;

      IF self.pk_columns(pk).is_eff_date THEN
        self.put(io_data, self.pk_columns(pk).format_name(p_prefix => 'p_') || ' => l_eff_date');
      ELSE
        self.put(io_data, self.pk_columns(pk).format_name(p_prefix => 'p_') || ' => ' || self.pk_columns(pk).format_name(p_prefix => 'p_'));
      END IF;
    END LOOP;

    self.put_line(io_data, ');');

    self.put_line(io_data, '    BEGIN');
    self.put_line(io_data, '      SELECT MIN(dbeff_date)');
    self.put_line(io_data, '        INTO l_next_eff_date');
    self.put_line(io_data, '        FROM ' || lower(self.definition.schema) || '.' || lower(self.definition.name));
    self.put(io_data, '       WHERE ');
    l_first_flag := TRUE;

    FOR pk IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
      IF self.pk_columns(pk).is_eff_date THEN
        CONTINUE;
      END IF;

      IF l_first_flag THEN
        l_first_flag := FALSE;
      ELSE
        self.put(io_data, '         AND ');
      END IF;

      self.put_line(io_data, self.pk_columns(pk).format_name || ' = ' || self.pk_columns(pk).format_name(p_prefix => 'p_'));
    END LOOP;

    self.put_line(io_data, '         AND dbeff_date > l_rec.dbeff_date;');
    self.put_line(io_data, '    EXCEPTION');
    self.put_line(io_data, '      WHEN no_data_found THEN');
    self.put_line(io_data, '        l_next_eff_date := NULL;');
    self.put_line(io_data, '    END;');

    self.put_line(io_data, '    UPDATE ' || self.definition.schema || '.' || self.definition.name);
    self.put_line(io_data, '       SET dbthru_date = l_next_eff_date');
    self.put(io_data, '     WHERE ');
    l_first_flag := TRUE;

    FOR pk IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
      IF self.pk_columns(pk).is_eff_date THEN
        CONTINUE;
      END IF;

      IF l_first_flag THEN
        l_first_flag := FALSE;
      ELSE
        self.put(io_data, '       AND ');
      END IF;

      self.put_line(io_data, self.pk_columns(pk).format_name || ' = ' || self.pk_columns(pk).format_name(p_prefix => 'p_'));
    END LOOP;

    self.put_line(io_data, '       AND dbeff_date = l_rec.dbeff_date;');
    self.put_line(io_data, '  END ' || codegen_util.pkg_data_access_rules.c_name_reset_thru_date || ';');
  EXCEPTION
    WHEN OTHERS THEN
      --pkg_error.log(p_desc => 'build_body_hist_reset_thru');
      RAISE;
  END build_body_hist_reset_thru;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_hist_ins(self    IN OUT NOCOPY form_data_access_ot,
                                       io_data IN OUT NOCOPY CLOB) IS
    l_first_flag BOOLEAN;
    l_lpad_amt   NUMBER;
  BEGIN
    self.put_line(io_data, NULL);
    self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
    self.put_line(io_data, NULL);
    self.build_header(io_data => io_data,
                      p_name  => codegen_util.pkg_data_access_rules.c_name_ins);
    self.put_line(io_data, ' IS');
    self.add_eff_date_variable(io_data => io_data);

    IF self.use_type_pkg = 1 THEN
      self.put_line(io_data, '     l_current_rec ' || lower(self.definition.schema) || '.pkg_' || lower(self.definition.name) || '_tp.rt;');
      self.put_line(io_data, '     l_rec         ' || lower(self.definition.schema) || '.pkg_' || lower(self.definition.name) || '_tp.rt;');
    ELSE
      self.put_line(io_data, '     l_current_rec ' || lower(self.definition.schema) || '.' || lower(self.definition.name) || '%ROWTYPE;');
      self.put_line(io_data, '     l_rec         ' || lower(self.definition.schema) || '.' || lower(self.definition.name) || '%ROWTYPE;');
    END IF;

    self.put_line(io_data, '  BEGIN');
    self.put_line(io_data, '    l_eff_date      := TRUNC(p_eff_date);');
    self.put_line(io_data, '    BEGIN');
    self.put(io_data, '      l_current_rec := get_eff(');
    l_first_flag := TRUE;

    FOR pk IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
      IF l_first_flag THEN
        l_first_flag := FALSE;
        l_lpad_amt   := 2;
      ELSE
        l_lpad_amt   := 33;
        self.put_line(io_data, ',');
      END IF;
      self.put(io_data, self.pk_columns(pk).format_name(p_prefix => 'p_') || ' => ' ||
                        self.pk_columns(pk).format_name(p_prefix => 'p_'));
    END LOOP;

    self.put_line(io_data, ');');
    self.put_line(io_data, '    EXCEPTION');
    self.put_line(io_data, '      WHEN no_data_found THEN');
    self.put_line(io_data, '        l_current_rec := NULL;');
    self.put_line(io_data, '    END;');
    self.put_line(io_data, NULL);

    FOR pk IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
      IF self.pk_columns(pk).is_eff_date THEN
        self.put_line(io_data, '    l_rec.dbeff_date := l_eff_date;');
      ELSE
        IF self.trim_fields = 1 THEN
          self.put_line(io_data, '    l_rec.' || self.pk_columns(pk).format_name || ' := '
                                              || self.pk_columns(pk).format_name_trimmed(p_prefix => 'p_') || ';');
        ELSE
          self.put_line(io_data, '    l_rec.' || self.pk_columns(pk).format_name || ' := '
                                              || self.pk_columns(pk).format_name(p_prefix => 'p_') || ';');
        END IF;
      END IF;
    END LOOP;

    FOR pk IN self.data_columns.FIRST .. self.data_columns.LAST LOOP
      IF self.data_columns(pk).is_thru_date THEN
        self.put_line(io_data, '    l_rec.dbthru_date := l_current_rec.dbthru_date;');
      ELSE
        IF self.trim_fields = 1 THEN
          self.put_line(io_data, '    l_rec.' || self.data_columns(pk).format_name || ' := '
                                              || self.data_columns(pk).format_name_trimmed(p_prefix => 'p_') || ';');
        ELSE
          self.put_line(io_data, '    l_rec.' || self.data_columns(pk).format_name || ' := '
                                              || self.data_columns(pk).format_name(p_prefix => 'p_') || ';');
        END IF;
      END IF;
    END LOOP;

    self.put_line(io_data, '    INSERT INTO ' || self.definition.schema || '.' || self.definition.name || ' VALUES l_rec;');
    self.put_line(io_data, NULL);
    self.put_line(io_data, '    IF l_current_rec.' || self.pk_columns(1).format_name || ' IS NULL THEN');
    self.add_call_reset_thru_date(io_data => io_data);
    self.put_line(io_data, '    ELSE');
    self.put_line(io_data, '      UPDATE '|| self.definition.schema || '.' || self.definition.name);
    self.put_line(io_data, '         SET dbthru_date = l_eff_date');
    self.put(io_data, '       WHERE ');
    l_first_flag := TRUE;

    FOR pk IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
      IF self.pk_columns(pk).is_eff_date THEN
        CONTINUE;
      END IF;
      IF l_first_flag THEN
        l_first_flag := FALSE;
      ELSE
        self.put(io_data, '       AND ');
      END IF;
      IF self.trim_fields = 1 THEN
        self.put_line(io_data, self.pk_columns(pk).format_name || ' = ' ||
                               self.pk_columns(pk).format_name_trimmed(p_prefix => 'p_'));
      ELSE
        self.put_line(io_data, self.pk_columns(pk).format_name || ' = ' ||
                               self.pk_columns(pk).format_name(p_prefix => 'p_'));
      END IF;
    END LOOP;

    self.put_line(io_data, '        AND dbeff_date = l_current_rec.dbeff_date;');
    self.put_line(io_data, '    END IF;');
    self.put_line(io_data, '  END ' || codegen_util.pkg_data_access_rules.c_name_ins || ';');
  END build_body_hist_ins;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_ins_rt(self    IN OUT NOCOPY form_data_access_ot,
                                     io_data IN OUT NOCOPY CLOB) IS
    l_line VARCHAR2(4000);
  BEGIN
    self.put_line(io_data, NULL);
    self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
    self.put_line(io_data, NULL);

    self.build_header_rt(io_data => io_data,
                         p_name  => codegen_util.pkg_data_access_rules.c_name_ins);

    self.put_line(io_data, ' IS');

    self.put_line(io_data, '  BEGIN ');
    self.put_line(io_data, '    ins(');

    FOR pk IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
      l_line := '        ';

      IF pk > 1 THEN
        l_line := l_line || ',';
      END IF;

      l_line := l_line || self.pk_columns(pk).format_name(p_prefix => 'p_') || ' => p_rec.' || self.pk_columns(pk).format_name;
      self.put_line(io_data, l_line);
    END LOOP;

    IF self.data_columns.COUNT > 0 THEN
      FOR col IN self.data_columns.FIRST .. self.data_columns.LAST LOOP
        IF self.is_history_table = 1 AND self.data_columns(col).is_thru_date THEN
          CONTINUE;
        END IF;

        l_line := self.data_columns(col).format_name(p_prefix => ',p_') || ' => p_rec.' || self.data_columns(col).format_name;
        self.put_line(io_data, l_line);
      END LOOP;
    END IF;

    self.put_line(io_data, ');');
    self.put_line(io_data, ' END ins;');
  END build_body_ins_rt;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_ins_forall(self    IN OUT NOCOPY form_data_access_ot,
                                         io_data IN OUT NOCOPY CLOB) IS
    l_line VARCHAR2(4000);
  BEGIN
    self.put_line(io_data, NULL);
    self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
    self.put_line(io_data, NULL);

    self.build_header_forall(io_data => io_data,
                             p_name  => codegen_util.pkg_data_access_rules.c_name_ins);

    self.put_line(io_data, ' IS');

    self.put_line(io_data, '  BEGIN ');
    self.put_line(io_data, '    FORALL i IN INDICES OF p_recs');
    self.put_line(io_data, '      INSERT INTO ' || lower(self.definition.schema || '.' || lower(self.definition.name)));
    self.put_line(io_data, '        (');

    FOR pk IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
      l_line := '        ';

      IF pk > 1 THEN
        l_line := l_line || '       ,';
      END IF;

      l_line := l_line || self.pk_columns(pk).format_name;
      self.put_line(io_data, l_line);
    END LOOP;

    IF self.data_columns.COUNT > 0 THEN
      FOR col IN self.data_columns.FIRST .. self.data_columns.LAST LOOP
        self.put_line(io_data, '       ,' || self.data_columns(col).format_name);
      END LOOP;
    END IF;

    self.put_line(io_data, '        )');
    self.put_line(io_data, '      VALUES');
    self.put_line(io_data, '        (');

    FOR pk IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
      l_line := '        ';

      IF pk > 1 THEN
        l_line := l_line || '       ,';
      END IF;

      IF self.trim_fields = 1 THEN
        l_line := l_line || self.pk_columns(pk).format_name_trimmed(p_prefix => 'p_recs(i).');
      ELSE
        l_line := l_line || self.pk_columns(pk).format_name(p_prefix => 'p_recs(i).');
      END IF;

      self.put_line(io_data, l_line);
    END LOOP;

    IF self.data_columns.COUNT > 0 THEN
      FOR col IN self.data_columns.FIRST .. self.data_columns.LAST LOOP
        IF self.trim_fields = 1 THEN
          self.put_line(io_data, '       ,' || self.data_columns(col).format_name_trimmed(p_prefix => 'p_recs(i).'));
        ELSE
          self.put_line(io_data, '       ,' || self.data_columns(col).format_name(p_prefix => 'p_recs(i).'));
        END IF;
      END LOOP;
    END IF;

    self.put_line(io_data, '        );');
    self.put_line(io_data,  ' END ins;');
  END build_body_ins_forall;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_ins(self    IN OUT NOCOPY form_data_access_ot,
                                  io_data IN OUT NOCOPY CLOB) IS
    l_line VARCHAR2(4000);
  BEGIN
    self.put_line(io_data, NULL);
    self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
    self.put_line(io_data, NULL);
    self.build_header(io_data => io_data,
                      p_name  => codegen_util.pkg_data_access_rules.c_name_ins);
    self.put_line(io_data, ' IS');

    self.put_line(io_data,
'  BEGIN
    INSERT INTO ' || self.definition.schema || '.' || self.definition.name || '(');

    FOR pk IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
      l_line := '               ';
      IF pk > 1 THEN
        l_line := l_line || ',';
      END IF;
      l_line := l_line || self.pk_columns(pk).format_name;

      self.put_line(io_data, l_line);
    END LOOP;

    IF self.data_columns.COUNT > 0 THEN
      FOR col IN self.data_columns.FIRST .. self.data_columns.LAST LOOP
        l_line := '              ,' || self.data_columns(col).format_name;
        self.put_line(io_data, l_line);
      END LOOP;
    END IF;

    self.put_line(io_data, '    ) VALUES (');

    FOR pk IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
      l_line := '               ';

      IF pk > 1 THEN
        l_line := l_line || ',';
      END IF;

      IF self.trim_fields = 1 THEN
        l_line := l_line || self.pk_columns(pk).format_name_trimmed('p_');
      ELSE
        l_line := l_line || self.pk_columns(pk).format_name('p_');
      END IF;

      self.put_line(io_data, l_line);
    END LOOP;

    IF self.data_columns.COUNT > 0 THEN
      FOR col IN self.data_columns.FIRST .. self.data_columns.LAST LOOP
        IF self.trim_fields = 1 THEN
          l_line := '              ,' || self.data_columns(col).format_name_trimmed(p_prefix => 'p_');
        ELSE
          l_line := '              ,' || self.data_columns(col).format_name(p_prefix => 'p_');
        END IF;

        self.put_line(io_data, l_line);
      END LOOP;
    END IF;

    self.put_line(io_data, ');');
    self.put_line(io_data, ' END ins;');
  END build_body_ins;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_upd(self    IN OUT NOCOPY form_data_access_ot,
                                  io_data IN OUT NOCOPY CLOB) IS
    l_line      VARCHAR2(4000);
    l_add_comma BOOLEAN;
    PROCEDURE write_update_statement(p_include_nvl IN BOOLEAN) IS
    BEGIN
      self.put_line(io_data, '      UPDATE ' || self.definition.schema || '.' || self.definition.name);
      self.put_line(io_data, '         SET ');
      l_add_comma := FALSE;

      FOR col IN self.data_columns.FIRST .. self.data_columns.LAST LOOP
        l_line := '             ';
        IF self.is_history_table = 1 AND self.data_columns(col).is_thru_date THEN
          CONTINUE;
        ELSE
          IF l_add_comma THEN
            l_line := l_line || ',';
          ELSE
            l_add_comma := TRUE;
          END IF;

          l_line := l_line || self.data_columns(col).format_name || ' = ';

          IF p_include_nvl THEN
            IF self.trim_fields = 1 THEN
              l_line := l_line || 'COALESCE(' || self.data_columns(col).format_name_trimmed(p_prefix => 'p_') || ',' || self.data_columns(col).format_name || ')';
             ELSE
              l_line := l_line || 'COALESCE(' || self.data_columns(col).format_name(p_prefix => 'p_') || ',' || self.data_columns(col).format_name || ')';
            END IF;
          ELSE
            IF self.trim_fields = 1 THEN
              l_line := l_line || self.data_columns(col).format_name_trimmed(p_prefix => 'p_');
            ELSE
              l_line := l_line || self.data_columns(col).format_name(p_prefix => 'p_');
            END IF;
          END IF;

          self.put_line(io_data, l_line);
        END IF;
      END LOOP;

      self.put_line(io_data, '       WHERE ');

      l_add_comma := FALSE;

      FOR pk IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
        l_line := '             ';
        IF l_add_comma THEN
          l_line := l_line || ' AND ';
        ELSE
          l_add_comma := TRUE;
        END IF;
        IF self.is_history_table = 1 AND self.pk_columns(pk).is_eff_date THEN
          l_line := l_line || 'dbeff_date = l_eff_date';
        ELSE
          IF self.trim_fields = 1 THEN
            l_line := l_line || self.pk_columns(pk).format_name || ' = ' || self.pk_columns(pk).format_name_trimmed(p_prefix => 'p_');
          ELSE
            l_line := l_line || self.pk_columns(pk).format_name || ' = ' || self.pk_columns(pk).format_name(p_prefix => 'p_');
          END IF;
        END IF;

        self.put_line(io_data, l_line);
      END LOOP;
      self.put_line(io_data, '      ;');
    END;
  BEGIN
      self.put_line(io_data, NULL);
      self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
      self.put_line(io_data, NULL);

      self.build_header(io_data => io_data,
                        p_name  => codegen_util.pkg_data_access_rules.c_name_upd);

      self.put_line(io_data, ' IS');
      IF self.is_history_table = 1 THEN
        self.add_eff_date_variable(io_data => io_data);
        self.put_line(io_data, '  BEGIN');
        self.put_line(io_data, '    l_eff_date := TRUNC(p_eff_date);');
      ELSE
        self.put_line(io_data, '  BEGIN');
      END IF;
      self.put_line(io_data, '    IF COALESCE(p_ignore_if_null,TRUE) THEN');
      write_update_statement(p_include_nvl => TRUE);
      self.put_line(io_data, '    ELSE');
      write_update_statement(p_include_nvl => FALSE);
      self.put_line(io_data, '    END IF;');

      self.put_line(io_data, ' END upd;');
  END build_body_upd;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_upd_rt(self    IN OUT NOCOPY form_data_access_ot,
                                     io_data IN OUT NOCOPY CLOB) IS
    l_line VARCHAR2(4000);
  BEGIN
    self.put_line(io_data, NULL);
    self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
    self.put_line(io_data, NULL);

    self.build_header_rt(io_data => io_data,
                         p_name  => codegen_util.pkg_data_access_rules.c_name_upd);

    self.put_line(io_data, ' IS');

    self.put_line(io_data, '  BEGIN ');
    self.put_line(io_data, '    upd(');

    FOR pk IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
      l_line := '        ';
      IF pk > 1 THEN
        l_line := l_line || ',';
      END IF;
      l_line := l_line || self.pk_columns(pk).format_name(p_prefix => 'p_') || ' => p_rec.' || self.pk_columns(pk).format_name;

      self.put_line(io_data, l_line);
    END LOOP;

    IF self.data_columns.COUNT > 0 THEN
      FOR col IN self.data_columns.FIRST .. self.data_columns.LAST LOOP
        IF self.is_history_table = 1 AND self.data_columns(col).is_thru_date THEN
          CONTINUE;
        END IF;

        l_line := self.data_columns(col).format_name(p_prefix => ',p_') || ' => p_rec.' || self.data_columns(col).format_name;
        self.put_line(io_data, l_line);
      END LOOP;
    END IF;

    self.put_line(io_data, ',p_ignore_if_null => p_ignore_if_null);');
    self.put_line(io_data, ' END upd;');
  END build_body_upd_rt;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_upd_forall(self    IN OUT NOCOPY form_data_access_ot,
                                         io_data IN OUT NOCOPY CLOB) IS
    l_line VARCHAR2(4000);
  BEGIN
    self.put_line(io_data, NULL);
    self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
    self.put_line(io_data, NULL);
    self.build_header_forall(io_data => io_data,
                             p_name  => codegen_util.pkg_data_access_rules.c_name_upd);
    self.put_line(io_data, ' IS');
    self.put_line(io_data, '  BEGIN');
    self.put_line(io_data, '    IF COALESCE(p_ignore_if_null,TRUE) THEN');
    self.put_line(io_data, '    FORALL i IN INDICES OF p_recs');
    self.put_line(io_data, '      UPDATE ' || self.definition.schema || '.' || self.definition.name);
    self.put_line(io_data, '         SET ');

    FOR col IN self.data_columns.FIRST .. self.data_columns.LAST LOOP
      l_line := '        ';
      IF col > 1 THEN
        l_line := l_line || ',';
      END IF;

      l_line := l_line || self.data_columns(col).format_name || ' = COALESCE(';

      IF self.trim_fields = 1 THEN
        l_line := l_line || self.data_columns(col).format_name_trimmed(p_prefix => 'p_recs(i).');
      ELSE
        l_line := l_line || self.data_columns(col).format_name(p_prefix => 'p_recs(i).');
      END IF;

      l_line := l_line || ',' || self.data_columns(col).format_name || ')';
      self.put_line(io_data, l_line);
    END LOOP;

    self.put_line(io_data, '       WHERE ');

    FOR pk IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
      l_line := '        ';

      IF pk > 1 THEN
        l_line := l_line || 'AND ';
      END IF;

      l_line := l_line || self.pk_columns(pk).format_name || ' = ';

      IF self.trim_fields = 1 THEN
        l_line := l_line || self.pk_columns(pk).format_name_trimmed(p_prefix => 'p_recs(i).');
      ELSE
        l_line := l_line || self.pk_columns(pk).format_name(p_prefix => 'p_recs(i).');
      END IF;

      self.put_line(io_data, l_line);
    END LOOP;

    self.put_line(io_data, '       ;');
    self.put_line(io_data, '    ELSE');
    self.put_line(io_data, '    FORALL i IN INDICES OF p_recs');
    self.put_line(io_data, '      UPDATE ' || self.definition.schema || '.' || self.definition.name);
    self.put_line(io_data, '         SET ');

    FOR col IN self.data_columns.FIRST .. self.data_columns.LAST LOOP
      l_line := '        ';

      IF col > 1 THEN
        l_line := l_line || ',';
      END IF;

      l_line := l_line || self.data_columns(col).format_name || ' = ';

      IF self.trim_fields = 1 THEN
        l_line := l_line || self.data_columns(col).format_name_trimmed(p_prefix => 'p_recs(i).');
      ELSE
        l_line := l_line || self.data_columns(col).format_name(p_prefix => 'p_recs(i).');
      END IF;

      self.put_line(io_data, l_line);
    END LOOP;

    self.put_line(io_data, '       WHERE ');

    FOR pk IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
      l_line := '        ';

      IF pk > 1 THEN
        l_line := l_line || 'AND ';
      END IF;

      l_line := l_line || self.pk_columns(pk).format_name || ' = ';

      IF self.trim_fields = 1 THEN
        l_line := l_line || self.pk_columns(pk).format_name_trimmed(p_prefix => 'p_recs(i).');
      ELSE
        l_line := l_line || self.pk_columns(pk).format_name(p_prefix => 'p_recs(i).');
      END IF;

      self.put_line(io_data, l_line);
    END LOOP;

    self.put_line(io_data, '       ;');
    self.put_line(io_data, '    END IF;');
    self.put_line(io_data, ' END upd;');
  END build_body_upd_forall;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_upd_ins(self    IN OUT NOCOPY form_data_access_ot,
                                      io_data IN OUT NOCOPY CLOB) IS
    l_line      VARCHAR2(4000);
    l_add_comma BOOLEAN;
    PROCEDURE write_procedure_call(p_name                IN VARCHAR2,
                                   p_include_ignore_null IN BOOLEAN) IS
    BEGIN
      self.put_line(io_data, '    ' || p_name || '(');
      l_add_comma := FALSE;

      FOR pk IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
        l_line := '        ';

        IF l_add_comma THEN
          l_line := l_line || ',';
        ELSE
          l_add_comma := TRUE;
        END IF;

        l_line := l_line || self.pk_columns(pk).format_name(p_prefix => 'p_') || ' => ' || self.pk_columns(pk).format_name(p_prefix => 'p_');

        self.put_line(io_data, l_line);
      END LOOP;

      FOR col IN self.data_columns.FIRST .. self.data_columns.LAST LOOP
        IF self.is_history_table = 1 AND self.data_columns(col).is_thru_date THEN
          CONTINUE;
        END IF;

        l_line := '        ,';
        l_line := l_line || self.data_columns(col).format_name(p_prefix => 'p_') || ' => ' || self.data_columns(col).format_name(p_prefix => 'p_');

        self.put_line(io_data, l_line);
      END LOOP;
      IF p_include_ignore_null THEN
        self.put_line(io_data, '       ,p_ignore_if_null => p_ignore_if_null');
      END IF;
      self.put_line(io_data, '       );');
    END;
  BEGIN
    self.put_line(io_data, NULL);
    self.put_line(io_data,  '  ---------------------------------------------------------------------------------------------------------');
    self.put_line(io_data,  NULL);

    self.build_header(io_data => io_data,
                      p_name  => codegen_util.pkg_data_access_rules.c_name_upd_ins);
    self.put_line(io_data, ' IS');
    self.put_line(io_data, '  BEGIN');
    write_procedure_call(p_name                => 'upd',
                         p_include_ignore_null => TRUE);
    self.put_line(io_data, '    IF SQL%ROWCOUNT = 0 THEN');
    write_procedure_call(p_name                => 'ins',
                         p_include_ignore_null => FALSE);
    self.put_line(io_data, '    END IF;');
    self.put_line(io_data, '  END upd_ins;');
  END build_body_upd_ins;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_upd_ins_rt(self    IN OUT NOCOPY form_data_access_ot,
                                         io_data IN OUT NOCOPY CLOB) IS
  BEGIN
    self.put_line(io_data, NULL);
    self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
    self.put_line(io_data, NULL);

    self.build_header_rt(io_data => io_data,
                         p_name  => codegen_util.pkg_data_access_rules.c_name_upd_ins);

    self.put_line(io_data, ' IS');
    self.put_line(io_data,
'  BEGIN
    upd(p_rec => p_rec,
        p_ignore_if_null => p_ignore_if_null);
    IF SQL%ROWCOUNT = 0 THEN
      ins(p_rec => p_rec);
    END IF;
   END upd_ins;');
  END build_body_upd_ins_rt;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_del(self    IN OUT NOCOPY form_data_access_ot,
                                  io_data IN OUT NOCOPY CLOB,
                                  p_name  IN VARCHAR2) IS
    l_line    VARCHAR2(4000);
    l_purpose VARCHAR2(200);
  BEGIN
    self.put_line(io_data, NULL);
    self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
    self.put_line(io_data, NULL);
    self.build_header(io_data => io_data,
                      p_name  => p_name);
    self.put_line(io_data, ' IS');

    IF p_name = codegen_util.pkg_data_access_rules.c_name_del_gt THEN
      l_purpose := 'Delete statement for all records greater than or equal to the date for the ' || self.definition.name || ' table';
    ELSE
      l_purpose := 'Delete statement for ' || self.definition.name || ' table';
    END IF;

    IF self.is_history_table = 1 THEN
      self.add_eff_date_variable(io_data => io_data);
      self.put_line(io_data, '  BEGIN');
      self.put_line(io_data, '    l_eff_date := TRUNC(p_eff_date);');
    ELSE
      self.put_line(io_data, '  BEGIN');
    END IF;

    self.put_line(io_data, '    DELETE FROM ' || lower(self.definition.schema) || '.' || lower(self.definition.name));
    self.put_line(io_data, '     WHERE ');

    FOR pk IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
      l_line := '           ';

      IF pk > 1 THEN
        l_line := l_line || 'AND ';
      END IF;

      IF self.is_history_table = 1 AND self.pk_columns(pk).is_eff_date THEN
        IF p_name = codegen_util.pkg_data_access_rules.c_name_del_gt THEN
          l_line := l_line || self.pk_columns(pk).format_name || ' >= l_eff_date';
        ELSE
          l_line := l_line || self.pk_columns(pk).format_name || ' = l_eff_date';
        END IF;
      ELSE
        l_line := l_line || self.pk_columns(pk).format_name || ' = ';

        IF self.trim_fields = 1 THEN
          l_line := l_line || self.pk_columns(pk).format_name_trimmed(p_prefix => 'p_');
        ELSE
          l_line := l_line || self.pk_columns(pk).format_name(p_prefix => 'p_');
        END IF;
      END IF;

      self.put_line(io_data, l_line);
    END LOOP;

    self.put_line(io_data, '           ;');

    IF self.is_history_table = 1 THEN
      self.put_line(io_data, '    IF SQL%ROWCOUNT > 0 THEN');
      self.put_line(io_data, '      BEGIN');
      self.add_call_reset_thru_date(io_data        => io_data,
                                    p_eff_date_mod => ' - 1');
      self.put_line(io_data, '      EXCEPTION');
      self.put_line(io_data, '        WHEN no_data_found THEN');
      self.put_line(io_data, '          NULL;');
      self.put_line(io_data, '      END;');
      self.put_line(io_data, '    END IF;');
    END IF;

    self.put_line(io_data, '  END ' || p_name || ';');
  END build_body_del;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_get(self    IN OUT NOCOPY form_data_access_ot,
                                  io_data IN OUT NOCOPY CLOB,
                                  p_name  IN VARCHAR2) IS
    l_line    VARCHAR2(4000);
    l_add_and BOOLEAN;
    l_purpose VARCHAR2(200);
  BEGIN
    self.put_line(io_data, NULL);
    self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
    self.put_line(io_data, NULL);
    self.build_header_get(io_data => io_data,
                          p_name  => p_name);
    self.put_line(io_data,' IS');

    IF p_name = codegen_util.pkg_data_access_rules.c_name_get_eff THEN
      l_purpose := 'Gets the rowtype record by effective date for the ' || lower(self.definition.name) || ' table';
    ELSE
      l_purpose := 'Gets the rowtype record by the primary key of the ' || lower(self.definition.name) || ' table';
    END IF;

    IF self.use_type_pkg = 1 THEN
      self.put_line(io_data, '      l_result ' || lower(self.definition.schema) || '.pkg_' || lower(self.definition.name) || '_tp.rt;');
    ELSE
      self.put_line(io_data, '      l_result ' || lower(self.definition.schema) || '.' || lower(self.definition.name) || '%ROWTYPE;');
    END IF;

    IF self.is_history_table = 1 THEN
      self.add_eff_date_variable(io_data => io_data);
      self.put_line(io_data, '  BEGIN');
      self.put_line(io_data, '      l_eff_date := TRUNC(p_eff_date);');
    ELSE
      self.put_line(io_data, '  BEGIN ');
    END IF;

    self.put_line(io_data, '    SELECT *');
    self.put_line(io_data, '      INTO l_result');
    self.put_line(io_data, '      FROM ' || lower(self.definition.schema) || '.' || lower(self.definition.name));
    self.put_line(io_data, '     WHERE ');
    l_add_and := FALSE;

    FOR pk IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
      l_line := '           ';

      IF l_add_and THEN
        l_line := l_line || 'AND ';
      ELSE
        l_add_and := TRUE;
      END IF;

      IF self.is_history_table = 1 AND self.pk_columns(pk).is_eff_date THEN
        IF p_name = codegen_util.pkg_data_access_rules.c_name_get_eff THEN
          l_line := l_line || ' dbeff_date <= l_eff_date';
        ELSE
          l_line := l_line || ' dbeff_date = l_eff_date';
        END IF;
      ELSE
        l_line := l_line || self.pk_columns(pk).format_name || ' = ';

        IF self.trim_fields = 1 THEN
          l_line := l_line || self.pk_columns(pk).format_name_trimmed(p_prefix => 'p_');
        ELSE
          l_line := l_line || self.pk_columns(pk).format_name(p_prefix => 'p_');
        END IF;
      END IF;

      self.put_line(io_data, l_line);
    END LOOP;

    IF p_name = codegen_util.pkg_data_access_rules.c_name_get_eff THEN
      self.put_line(io_data, '           AND (dbthru_date > l_eff_date OR dbthru_date IS NULL)');
    END IF;

    self.put_line(io_data,  '           ;');
    self.put_line(io_data,  '    RETURN l_result;');
    self.put_line(io_data,  '  END ' || p_name || '; ');
  END build_body_get;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_get_lock(self    IN OUT NOCOPY form_data_access_ot,
                                       io_data IN OUT NOCOPY CLOB,
                                       p_name  IN VARCHAR2) IS
    l_line    VARCHAR2(4000);
    l_purpose VARCHAR2(200);
  BEGIN
    self.put_line(io_data, NULL);
    self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
    self.put_line(io_data, NULL);
    self.build_header_get(io_data => io_data,
                          p_name  => p_name);
    self.put_line(io_data, ' IS');

    IF p_name = codegen_util.pkg_data_access_rules.c_name_get_lock_eff THEN
      l_purpose := 'Gets the rowtype record based on effective date of the ' || lower(self.definition.name) || ' table with a lock';
    ELSE
      l_purpose := 'Gets the rowtype record by the primary key of the ' || lower(self.definition.name) || ' table with a lock';
    END IF;

    self.put_line(io_data,
'      l_unique     NUMBER(1);
      l_tab_rowids locks_user.t_tab_rowid := locks_user.t_tab_rowid();
      l_username   VARCHAR2(30);
      l_lock_user  VARCHAR2(10);
      l_table      locks_user.pkg_user_lock_tp.dbtable_name_st;');

    IF self.use_type_pkg = 1 THEN
      self.put_line(io_data,
      '      l_result ' || lower(self.definition.schema) || '.pkg_' || lower(self.definition.name) || '_tp.rt;');
    ELSE
      self.put_line(io_data,
      '      l_result ' || lower(self.definition.schema) || '.' || lower(self.definition.name) || '%ROWTYPE;');
    END IF;

    IF self.is_history_table = 1 THEN
      self.add_eff_date_variable(io_data => io_data);
      self.put_line(io_data, '  BEGIN');
      self.put_line(io_data, '      l_eff_date           := TRUNC(p_eff_date);');
    ELSE
      self.put_line(io_data, '  BEGIN ');
    END IF;

    self.put_line(io_data, '    l_lock_user := util_user.pkg_environment_api.get_username;');
    self.put_line(io_data, '    --Get the ROWID''s of the records ');
    self.put_line(io_data, '    SELECT ROWID BULK COLLECT ');
    self.put_line(io_data, '      INTO l_tab_rowids ');
    self.put_line(io_data, '      FROM ' || lower(self.definition.schema) || '.' || lower(self.definition.name));
    self.put_line(io_data, '     WHERE ');

    FOR pk IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
      IF self.is_history_table = 1 AND self.pk_columns(pk).is_eff_date THEN
        CONTINUE;
      END IF;

      l_line := '           ';

      IF pk > 1 THEN
        l_line := l_line || 'AND ';
      END IF;

      l_line := l_line || self.pk_columns(pk).format_name || ' = ';

      IF self.trim_fields = 1 THEN
        l_line := l_line || self.pk_columns(pk).format_name_trimmed(p_prefix => 'p_');
      ELSE
        l_line := l_line || self.pk_columns(pk).format_name(p_prefix => 'p_');
      END IF;

      self.put_line(io_data, l_line);
    END LOOP;

    IF self.is_history_table = 1 THEN
      IF p_name = codegen_util.pkg_data_access_rules.c_name_get_lock_eff THEN
        self.put_line(io_data, '           AND dbeff_date <= l_eff_date');
        self.put_line(io_data, '           AND (dbthru_date > l_eff_date OR dbthru_date IS NULL)');
      ELSE
        self.put_line(io_data, '           AND dbeff_date = l_eff_date');
      END IF;
    END IF;

    self.put_line(io_data, '                 ;');
    self.put_line(io_data, NULL);
    self.put_line(io_data, '    l_table := ''' || upper(self.definition.schema) || '.' || upper(self.definition.name) || ''';');
    self.put_line(io_data, NULL);
    self.put_line(io_data, '    --Begin exception block
      --This will attempt to lock the records, if successful then it will insert
      --the rowids into the lock table. If it is unsuccessful then it will get
      --an exception and it will attempt to find who has the record locked.');
    self.put_line(io_data, '    BEGIN ');
    self.put_line(io_data, '      SELECT *');
    self.put_line(io_data, '        INTO l_result');
    self.put_line(io_data, '        FROM ' || lower(self.definition.schema) || '.' || lower(self.definition.name));
    self.put_line(io_data, '       WHERE ');

    FOR pk IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
      IF self.is_history_table = 1 AND self.pk_columns(pk).is_eff_date THEN
        CONTINUE;
      END IF;

      l_line := '             ';

      IF pk > 1 THEN
        l_line := l_line || 'AND ';
      END IF;

      l_line := l_line || self.pk_columns(pk).format_name || ' = ';

      IF self.trim_fields = 1 THEN
        l_line := l_line || self.pk_columns(pk).format_name_trimmed(p_prefix => 'p_');
      ELSE
        l_line := l_line || self.pk_columns(pk).format_name(p_prefix => 'p_');
      END IF;

      self.put_line(io_data, l_line);
    END LOOP;

    IF self.is_history_table = 1 THEN
      IF p_name = codegen_util.pkg_data_access_rules.c_name_get_lock_eff THEN
        self.put_line(io_data, '           AND dbeff_date <= l_eff_date');
        self.put_line(io_data, '           AND (dbthru_date > l_eff_date OR dbthru_date IS NULL)');
      ELSE
        self.put_line(io_data, '           AND dbeff_date = l_eff_date');
      END IF;
    END IF;

    self.put_line(io_data, '       FOR UPDATE NOWAIT;');
    self.put_line(io_data,
'      /******************************************************/
      --This procedure will insert the rowid, table name, user, and lockID into the
      --lock table. "l_unique" is a return value.
      locks_user.pkg_locks.insert_lock(l_tab_rowids, l_table, l_lock_user, p_lock_id, l_unique);
    EXCEPTION
      WHEN pkg_exp.resource_busy_with_nowait THEN
        --Gets the username that has that row locked
        locks_user.pkg_locks.get_user(l_tab_rowids, l_table, l_username);
        Raise_application_error(-20020, l_username);
    END;
    --If l_unique = 0 then everything is fine and the package ends, if l_unique = 1
    --then there was a constraint error when inserting the rowids and it must delete
    --the records and re-insert the rowid''s.
    IF l_unique = 1 THEN
      --Since we were able to acquire a lock now delete all the records
      --from the lock table and reinsert them
      locks_user.pkg_locks.delete_lock(l_table, l_tab_rowids);
      locks_user.pkg_locks.insert_lock(l_tab_rowids, l_table, l_lock_user, p_lock_id, l_unique);
    END IF;');
    self.put_line(io_data, '    RETURN l_result; ');
    self.put_line(io_data, '  END ' || p_name || '; ');
  END build_body_get_lock;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_body_row_exists(self    IN OUT NOCOPY form_data_access_ot,
                                         io_data IN OUT NOCOPY CLOB,
                                         p_name  IN VARCHAR2) IS
    l_line    VARCHAR2(4000);
    l_purpose VARCHAR2(200);
  BEGIN
    self.put_line(io_data, NULL);
    self.put_line(io_data, '  ---------------------------------------------------------------------------------------------------------');
    self.put_line(io_data, NULL);
    self.build_header_row_exists(io_data => io_data,
                                 p_name  => p_name);
    self.put_line(io_data, ' IS');

    IF p_name = codegen_util.pkg_data_access_rules.c_name_row_exists_gt THEN
      l_purpose := 'Returns true if records exists greater than or equal to the passed in date for the ' || lower(self.definition.name) || ' table';
    ELSE
      l_purpose := 'Returns true if the primary key of the ' || lower(self.definition.name) || ' table exists';
    END IF;

    IF self.is_history_table = 1 THEN
      self.add_eff_date_variable(io_data => io_data);
      self.put_line(io_data, '    l_dummy     PLS_INTEGER;');
      self.put_line(io_data, '  BEGIN');
      self.put_line(io_data, '    l_eff_date := TRUNC(p_eff_date);');
    ELSE
      self.put_line(io_data, '    l_dummy PLS_INTEGER;');
      self.put_line(io_data, '  BEGIN');
    END IF;

    self.put_line(io_data, '    SELECT 1');
    self.put_line(io_data, '      INTO l_dummy');
    self.put_line(io_data, '      FROM ' || lower(self.definition.schema) || '.' || lower(self.definition.name));
    self.put_line(io_data, '     WHERE ');

    FOR pk IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
      l_line := '           ';

      IF pk > 1 THEN
        l_line := l_line || 'AND ';
      END IF;

      IF self.is_history_table = 1 AND self.pk_columns(pk).is_eff_date THEN
        IF p_name = codegen_util.pkg_data_access_rules.c_name_row_exists_gt THEN
          l_line := l_line || self.pk_columns(pk).format_name || ' >= l_eff_date';
        ELSE
          l_line := l_line || self.pk_columns(pk).format_name || ' = l_eff_date';
        END IF;
      ELSE
        l_line := l_line || self.pk_columns(pk).format_name || ' = ';

        IF self.trim_fields = 1 THEN
          l_line := l_line || self.pk_columns(pk).format_name_trimmed(p_prefix => 'p_');
        ELSE
          l_line := l_line || self.pk_columns(pk).format_name(p_prefix => 'p_');
        END IF;
      END IF;

      self.put_line(io_data, l_line);
    END LOOP;

    self.put_line(io_data, '           ;');
    self.put_line(io_data, '    RETURN TRUE;');
    self.put_line(io_data, '  EXCEPTION');
    self.put_line(io_data, '    WHEN no_data_found THEN');
    self.put_line(io_data, '      RETURN FALSE;');
    self.put_line(io_data, '    WHEN too_many_rows THEN');
    self.put_line(io_data, '      RETURN TRUE;');
    self.put_line(io_data,  '  END ' || p_name || ';');
  END build_body_row_exists;

  --------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE build_header(self    IN OUT NOCOPY form_data_access_ot,
                                io_data IN OUT NOCOPY CLOB,
                                p_name  IN VARCHAR2) AS
    l_line      VARCHAR2(4000);
    l_add_comma BOOLEAN;
  BEGIN
    self.put_line(io_data, '  PROCEDURE ' || p_name || '(');
    l_add_comma := FALSE;
    FOR pk IN self.pk_columns.FIRST .. self.pk_columns.LAST LOOP
      l_line := NULL;
      IF l_add_comma THEN
        l_line := ',';
      ELSE
        l_add_comma := TRUE;
      END IF;
      l_line := l_line || self.pk_columns(pk).format_name(p_prefix => 'p_') || ' IN ' || self.definition.schema;
      IF self.use_type_pkg = 1 THEN
        l_line := l_line || '.pkg_' || self.definition.name || '_tp.' || self.pk_columns(pk).format_name || '_st';
      ELSE
        l_line := l_line || '.' || self.definition.name || '.' || self.pk_columns(pk).format_name || '%TYPE';
      END IF;
      self.put_line(io_data, l_line);
    END LOOP;

    IF p_name NOT IN (codegen_util.pkg_data_access_rules.c_name_del, codegen_util.pkg_data_access_rules.c_name_del_gt, codegen_util.pkg_data_access_rules.c_name_reset_thru_date) AND
       self.data_columns.COUNT > 0 THEN
      FOR col IN self.data_columns.FIRST .. self.data_columns.LAST
      LOOP
        IF self.is_history_table = 1 AND
           self.data_columns(col).is_thru_date THEN
          CONTINUE;
        END IF;
        l_line := self.data_columns(col).format_name(p_prefix => ',p_') || ' IN ' || self.definition.schema;
        IF self.use_type_pkg = 1 THEN
          l_line := l_line || '.pkg_' || self.definition.name || '_tp.' || self.data_columns(col).format_name || '_st DEFAULT NULL';
        ELSE
          l_line := l_line || '.' || self.definition.name || '.' || self.data_columns(col).format_name || '%TYPE DEFAULT NULL';
        END IF;
        self.put_line(io_data, l_line);
      END LOOP;
    END IF;

    IF p_name IN (codegen_util.pkg_data_access_rules.c_name_upd, codegen_util.pkg_data_access_rules.c_name_upd_ins) THEN
      self.put_line(io_data, lpad(',', length(p_name) + 13, ' ') || 'p_ignore_if_null IN BOOLEAN DEFAULT TRUE');
    END IF;
    self.put_line(io_data, lpad(')', length(p_name) + 13, ' '));
  END build_header;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE generate_body(self IN OUT NOCOPY form_data_access_ot) AS
    l_data     CLOB;
    l_filename VARCHAR2(100);
  BEGIN
    dbms_lob.createtemporary(lob_loc => l_data,
                             cache   => FALSE);

    self.put_line(l_data, 'CREATE OR REPLACE PACKAGE BODY ' || lower(self.definition.schema) || '.pkg_' || lower(self.definition.name) || ' IS');

    self.build_package_body(io_data => l_data);

    self.put_line(l_data, NULL);
    self.put_line(l_data, ' END pkg_' || lower(self.definition.name) || ';');
    self.put_line(l_data, '/');
    self.put_line(l_data, NULL);

    l_filename := 'PKG_' || upper(self.definition.name) || '.pkb';

    self.output.write(p_filename => l_filename,
                      p_data     => l_data);

    dbms_lob.freetemporary(lob_loc => l_data);
  END generate_body;

  ---------------------------------------------------------------------------------------------------------

  OVERRIDING MEMBER PROCEDURE generate(self IN OUT NOCOPY form_data_access_ot) AS
  BEGIN
    self.prepare_generation;

    self.generate_header;
    self.generate_body;
  END generate;

  ---------------------------------------------------------------------------------------------------------

END;
/

