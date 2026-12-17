CREATE OR REPLACE 
TYPE BODY codegen_util.output_console_ot AS

  ---------------------------------------------------------------------------------------------------------

  CONSTRUCTOR FUNCTION output_console_ot(self IN OUT NOCOPY output_console_ot)
    RETURN SELF AS RESULT AS
  BEGIN
    RETURN;
  END output_console_ot;

  ---------------------------------------------------------------------------------------------------------

  OVERRIDING MEMBER PROCEDURE write(self       IN OUT NOCOPY output_console_ot,
                                    p_filename IN VARCHAR2,
                                    p_data     IN OUT NOCOPY CLOB) AS
    c_chunk_size  CONSTANT PLS_INTEGER := 20000;
    l_data_length PLS_INTEGER;
    l_line_end    PLS_INTEGER;
    l_offset      PLS_INTEGER := 1;

    PROCEDURE emit_range(p_start  IN PLS_INTEGER,
                         p_length IN PLS_INTEGER) IS
      l_chunk_length PLS_INTEGER;
      l_chunk_start  PLS_INTEGER := p_start;
      l_remaining    PLS_INTEGER := p_length;
    BEGIN
      IF l_remaining = 0 THEN
        dbms_output.put_line(NULL);
        RETURN;
      END IF;

      WHILE l_remaining > 0 LOOP
        l_chunk_length := least(c_chunk_size, l_remaining);
        dbms_output.put_line(dbms_lob.substr(lob_loc => p_data,
                                             amount  => l_chunk_length,
                                             offset  => l_chunk_start));
        l_chunk_start := l_chunk_start + l_chunk_length;
        l_remaining := l_remaining - l_chunk_length;
      END LOOP;
    END emit_range;
  BEGIN
    dbms_output.enable(buffer_size => NULL);
    dbms_output.put_line(p_filename || ':');

    IF p_data IS NULL THEN
      RETURN;
    END IF;

    l_data_length := dbms_lob.getlength(p_data);
    WHILE l_offset <= l_data_length LOOP
      l_line_end := dbms_lob.instr(lob_loc => p_data,
                                   pattern => CHR(10),
                                   offset  => l_offset,
                                   nth     => 1);

      IF l_line_end = 0 THEN
        emit_range(p_start  => l_offset,
                   p_length => l_data_length - l_offset + 1);
        EXIT;
      END IF;

      emit_range(p_start  => l_offset,
                 p_length => l_line_end - l_offset);
      l_offset := l_line_end + 1;
    END LOOP;
  END write;

  ---------------------------------------------------------------------------------------------------------

END;
/
