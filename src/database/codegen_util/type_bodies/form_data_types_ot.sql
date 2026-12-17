CREATE OR REPLACE 
TYPE BODY codegen_util.form_data_types_ot AS

  ---------------------------------------------------------------------------------------------------------

  CONSTRUCTOR FUNCTION form_data_types_ot(self      IN OUT NOCOPY form_data_types_ot,
                                          p_table   IN OUT NOCOPY codegen_util.table_definition_ot,
                                          p_options IN OUT NOCOPY codegen_util.generator_options_ot,
                                          p_output  IN OUT NOCOPY codegen_util.generator_output_ot)
    RETURN SELF AS RESULT AS
  BEGIN
    self.initialize(p_table   => p_table,
                    p_options => p_options,
                    p_output  => p_output);

    RETURN;
  END form_data_types_ot;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE generate_header(self IN OUT NOCOPY form_data_types_ot) AS
    l_data     CLOB;
    l_filename VARCHAR2(100);
  BEGIN
    dbms_lob.createtemporary(lob_loc => l_data,
                             cache   => FALSE);

    self.put_line(l_data, 'CREATE OR REPLACE PACKAGE ' || lower(self.definition.schema) || '.pkg_' || lower(self.definition.name) || '_tp IS');

    --Create rowtype
    self.put_line(l_data, '  SUBTYPE rt IS ' || lower(self.definition.name) || '%ROWTYPE;');
    self.put_line(l_data, NULL);

    --Loop through all columns and create %TYPE
    FOR x IN self.definition.column_list.FIRST .. self.definition.column_list.LAST LOOP
      self.put_line(l_data, '  SUBTYPE ' || self.definition.column_list(x).name || '_st IS ' || lower(self.definition.name) || '.' || self.definition.column_list(x).name || '%TYPE;');
    END LOOP;

    self.put_line(l_data, NULL);
    self.put_line(l_data, '  TYPE rc IS REF CURSOR RETURN ' || lower(self.definition.name) || '%ROWTYPE;');
    self.put_line(l_data, NULL);
    self.put_line(l_data, '  TYPE aat IS TABLE OF ' || lower(self.definition.name) || '%ROWTYPE INDEX BY BINARY_INTEGER;');
    self.put_line(l_data, NULL);

    --Loop through all columns and create collection types
    FOR x IN self.definition.column_list.FIRST .. self.definition.column_list.LAST LOOP
      self.put_line(l_data, '  TYPE ' || self.definition.column_list(x).name || '_ct IS TABLE OF ' || lower(self.definition.name) || '.' || self.definition.column_list(x).name || '%TYPE INDEX BY BINARY_INTEGER;');
    END LOOP;

    self.put_line(l_data, NULL);
    self.put_line(l_data, 'END pkg_' || lower(self.definition.name) || '_tp;');
    self.put_line(l_data, '/');

    l_filename := 'PKG_' || upper(self.definition.name) || '_TP' || '.pks';

    self.output.write(p_filename => l_filename,
                      p_data     => l_data);

    dbms_lob.freetemporary(lob_loc => l_data);
  END generate_header;

  ---------------------------------------------------------------------------------------------------------

  OVERRIDING MEMBER PROCEDURE generate(self IN OUT NOCOPY form_data_types_ot) AS
  BEGIN
    self.prepare_generation;

    self.generate_header;
  END generate;

  ---------------------------------------------------------------------------------------------------------

END;
/
