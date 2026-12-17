CREATE OR REPLACE 
TYPE BODY codegen_util.generator_form_ot AS

  ---------------------------------------------------------------------------------------------------------

  CONSTRUCTOR FUNCTION generator_form_ot(self      IN OUT NOCOPY generator_form_ot,
                                         p_table   IN OUT NOCOPY codegen_util.table_definition_ot,
                                         p_options IN OUT NOCOPY codegen_util.generator_options_ot,
                                         p_output  IN OUT NOCOPY codegen_util.generator_output_ot)
    RETURN SELF AS RESULT AS
  BEGIN
    self.initialize(p_table   => p_table,
                    p_options => p_options,
                    p_output  => p_output);

    RETURN;
  END generator_form_ot;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE initialize(self      IN OUT NOCOPY generator_form_ot,
                              p_table   IN OUT NOCOPY codegen_util.table_definition_ot,
                              p_options IN OUT NOCOPY codegen_util.generator_options_ot,
                              p_output  IN OUT NOCOPY codegen_util.generator_output_ot) AS
  BEGIN
    self.definition := p_table;
    self.options    := p_options;
    self.output     := p_output;
  END initialize;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE prepare_generation(self IN OUT NOCOPY generator_form_ot) AS
  BEGIN
    self.pk_columns := self.definition.get_pk_columns;
    self.data_columns := self.definition.get_data_columns;
  END prepare_generation;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE generate(self IN OUT NOCOPY generator_form_ot) AS
  BEGIN
    raise_application_error(-20001, 'Unimplemented procedure');
  END generate;

  --------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE put_line(self   IN OUT NOCOPY generator_form_ot,
                            p_data IN OUT NOCOPY CLOB,
                            p_line IN VARCHAR2) AS
  BEGIN
    self.put(p_data => p_data,
             p_text => p_line || CHR(10));
  END put_line;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE put(self   IN OUT NOCOPY generator_form_ot,
                       p_data IN OUT NOCOPY CLOB,
                       p_text IN VARCHAR2) AS
  BEGIN
    dbms_lob.writeappend(lob_loc => p_data,
                         amount  => length(p_text),
                         buffer  => p_text);
  END put;

  ---------------------------------------------------------------------------------------------------------

END;
/
