CREATE OR REPLACE 
TYPE BODY codegen_util.table_definition_ot AS

  ---------------------------------------------------------------------------------------------------------

  CONSTRUCTOR FUNCTION table_definition_ot(self          IN OUT NOCOPY table_definition_ot,
                                           p_schema      IN VARCHAR2,
                                           p_name        IN VARCHAR2,
                                           p_column_list IN OUT NOCOPY codegen_util.column_definition_tt)
    RETURN SELF AS RESULT AS
  BEGIN
    self.schema      := p_schema;
    self.name        := p_name;
    self.column_list := p_column_list;

    RETURN;
  END table_definition_ot;

  ---------------------------------------------------------------------------------------------------------

  MEMBER FUNCTION get_pk_columns(self IN OUT NOCOPY table_definition_ot)
    RETURN codegen_util.column_definition_tt AS
    l_result codegen_util.column_definition_tt := codegen_util.column_definition_tt();
  BEGIN
    FOR i IN 1 .. self.column_list.LAST LOOP
      IF self.column_list(i).primary_key = 1 THEN
        l_result.extend(1);

        l_result(l_result.count) := self.column_list(i);
      END IF;
    END LOOP;

    RETURN l_result;
  END get_pk_columns;

  ---------------------------------------------------------------------------------------------------------

  MEMBER FUNCTION get_data_columns(self IN OUT NOCOPY table_definition_ot)
    RETURN codegen_util.column_definition_tt AS
    l_result codegen_util.column_definition_tt := codegen_util.column_definition_tt();
  BEGIN
    FOR i IN 1 .. self.column_list.LAST LOOP
      IF self.column_list(i).primary_key = 0 THEN
        l_result.extend(1);

        l_result(l_result.count) := self.column_list(i);
      END IF;
    END LOOP;

    RETURN l_result;
  END get_data_columns;

  --------------------------------------------------------------------------------------------------------

  MEMBER FUNCTION get_column_by_name(self     IN OUT NOCOPY table_definition_ot,
                                     p_column IN VARCHAR2)
    RETURN codegen_util.column_definition_ot AS
  BEGIN
    FOR i IN 1 .. self.column_list.COUNT LOOP
      IF self.column_list(i).name = upper(p_column) THEN
        RETURN self.column_list(i);
      END IF;
    END LOOP;

    RETURN NULL;
  END;

  --------------------------------------------------------------------------------------------------------

  MEMBER FUNCTION column_exists(self     IN OUT NOCOPY table_definition_ot,
                                p_column IN VARCHAR2)
    RETURN BOOLEAN AS
  BEGIN
    RETURN self.get_column_by_name(p_column => p_column) IS NOT NULL;
  END column_exists;

  ---------------------------------------------------------------------------------------------------------

END;
/

