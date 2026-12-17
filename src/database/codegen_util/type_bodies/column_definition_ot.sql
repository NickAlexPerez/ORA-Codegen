CREATE OR REPLACE TYPE BODY codegen_util.column_definition_ot AS

  ---------------------------------------------------------------------------------------------------------

  CONSTRUCTOR FUNCTION column_definition_ot(self             IN OUT NOCOPY column_definition_ot,
                                            p_id             IN NUMBER,
                                            p_name           IN VARCHAR2,
                                            p_datatype       IN VARCHAR2,
                                            p_data_length    IN NUMBER,
                                            p_data_precision IN NUMBER,
                                            p_data_scale     IN NUMBER,
                                            p_nullable       IN NUMBER,
                                            p_primary_key    IN NUMBER)
    RETURN SELF AS RESULT AS
  BEGIN
    self.id             := p_id;
    self.name           := p_name;
    self.datatype       := p_datatype;
    self.data_length    := p_data_length;
    self.data_precision := p_data_precision;
    self.data_scale     := p_data_scale;
    self.nullable       := p_nullable;
    self.primary_key    := p_primary_key;

    RETURN;
  END column_definition_ot;

  ---------------------------------------------------------------------------------------------------------

  MEMBER FUNCTION format_name(self     IN OUT NOCOPY column_definition_ot,
                              p_prefix IN VARCHAR2 DEFAULT NULL)
    RETURN VARCHAR2 AS
  BEGIN
    IF (substr(self.name, 0, 2) = 'db') THEN
      IF (p_prefix LIKE '%p_') THEN
        RETURN p_prefix || substr(self.name, 3);
      ELSE
        RETURN p_prefix || self.name;
      END IF;
    ELSE
      RETURN p_prefix || self.name;
    END IF;
  END format_name;

  ---------------------------------------------------------------------------------------------------------

  MEMBER FUNCTION format_name_trimmed(self     IN OUT NOCOPY column_definition_ot,
                                      p_prefix IN VARCHAR2 DEFAULT NULL)
    RETURN VARCHAR2 AS
  BEGIN
    CASE upper(trim(self.datatype))
      WHEN 'VARCHAR2' THEN
          RETURN 'TRIM(' || self.format_name(p_prefix => p_prefix) || ')';
      WHEN 'DATE' THEN
          RETURN 'TRUNC(' || self.format_name(p_prefix => p_prefix) || ')';
      ELSE
        RETURN self.format_name(p_prefix => p_prefix);
    END CASE;
  END format_name_trimmed;

  ---------------------------------------------------------------------------------------------------------

  MEMBER FUNCTION is_thru_date(self IN OUT NOCOPY column_definition_ot)
    RETURN BOOLEAN AS
  BEGIN
    IF upper(self.name) = 'DBTHRU_DATE' THEN
      RETURN TRUE;
    ELSE
      RETURN FALSE;
    END IF;
  END is_thru_date;

  ---------------------------------------------------------------------------------------------------------

  MEMBER FUNCTION is_eff_date(self IN OUT NOCOPY column_definition_ot)
    RETURN BOOLEAN AS
  BEGIN
    IF upper(self.name) = 'DBEFF_DATE' THEN
      RETURN TRUE;
    ELSE
      RETURN FALSE;
    END IF;
  END is_eff_date;

  ---------------------------------------------------------------------------------------------------------

END;
/
