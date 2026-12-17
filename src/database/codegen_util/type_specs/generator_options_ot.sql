CREATE OR REPLACE 
TYPE codegen_util.generator_options_ot FORCE AS OBJECT (

  comment_char VARCHAR2(1),
  issue_key    VARCHAR2(32),
  author_name  VARCHAR2(30),

  ---------------------------------------------------------------------------------------------------------

  CONSTRUCTOR FUNCTION generator_options_ot(self           IN OUT NOCOPY generator_options_ot,
                                            p_comment_char IN VARCHAR2,
                                            p_issue_key    IN VARCHAR2,
                                            p_author_name  IN VARCHAR2)
    RETURN SELF AS RESULT

  ---------------------------------------------------------------------------------------------------------

);
/
