CREATE OR REPLACE 
TYPE BODY codegen_util.generator_options_ot AS

  ---------------------------------------------------------------------------------------------------------

  CONSTRUCTOR FUNCTION generator_options_ot(self           IN OUT NOCOPY generator_options_ot,
                                            p_comment_char IN VARCHAR2,
                                            p_issue_key    IN VARCHAR2,
                                            p_author_name  IN VARCHAR2)
    RETURN SELF AS RESULT AS
  BEGIN
    self.comment_char := p_comment_char;
    self.issue_key    := p_issue_key;
    self.author_name  := p_author_name;

    RETURN;
  END generator_options_ot;

  ---------------------------------------------------------------------------------------------------------

END;
/

