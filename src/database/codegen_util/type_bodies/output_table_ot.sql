CREATE OR REPLACE 
TYPE BODY codegen_util.output_table_ot AS

  ---------------------------------------------------------------------------------------------------------

  CONSTRUCTOR FUNCTION output_table_ot(self IN OUT NOCOPY output_table_ot)
    RETURN SELF AS RESULT AS
  BEGIN
    self.output_id := NULL;
    self.seq_id    := 1;

    RETURN;
  END output_table_ot;

  ---------------------------------------------------------------------------------------------------------

  MEMBER PROCEDURE get_key(self     IN OUT NOCOPY output_table_ot,
                           o_output OUT NUMBER,
                           o_seq    OUT NUMBER) AS
  BEGIN
    IF self.output_id IS NULL THEN
      SELECT coalesce(max(dboutput), 0) + 1
        INTO self.output_id
        FROM codegen_util.output_gtt;
    END IF;

    o_output := self.output_id;
    o_seq    := self.seq_id;

    self.seq_id := self.seq_id + 1;
  END get_key;

  ---------------------------------------------------------------------------------------------------------

  OVERRIDING MEMBER PROCEDURE write(self       IN OUT NOCOPY output_table_ot,
                                    p_filename IN VARCHAR2,
                                    p_data     IN OUT NOCOPY CLOB) AS
    l_output NUMBER(9);
    l_seq    NUMBER(9);
  BEGIN
    self.get_key(o_output => l_output,
                 o_seq    => l_seq);

    INSERT INTO codegen_util.output_gtt
           (dboutput,
            dbseq,
            dbname,
            dbtimestamp,
            dbtext)
    VALUES (l_output,
            l_seq,
            p_filename,
            current_timestamp,
            p_data);
  END write;

  ---------------------------------------------------------------------------------------------------------

END;
/
