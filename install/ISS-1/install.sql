/*
-- run these as admin in Database Actions

create user codegen_util identified by "lkj3fs3lk3f3Kflkajsie";

grant create session to codegen_util;
grant create table to codegen_util;
grant create procedure to codegen_util;
grant create type to codegen_util;
grant create view to codegen_util;
grant create sequence to codegen_util;
grant create trigger to codegen_util;
*/

prompt create tables
@../../src/database/codegen_util/tables/output_gtt.sql

prompt type specs
@../../src/database/codegen_util/type_specs/column_definition_ot.sql
@../../src/database/codegen_util/type_specs/column_definition_ot.sql
@../../src/database/codegen_util/type_specs/column_definition_tt.sql
@../../src/database/codegen_util/type_specs/table_definition_ot.sql
@../../src/database/codegen_util/type_specs/generator_options_ot.sql
@../../src/database/codegen_util/type_specs/generator_output_ot.sql
@../../src/database/codegen_util/type_specs/generator_form_ot.sql
@../../src/database/codegen_util/type_specs/form_data_access_ot.sql
@../../src/database/codegen_util/type_specs/form_data_types_ot.sql
@../../src/database/codegen_util/type_specs/form_log_trigger_ot.sql
@../../src/database/codegen_util/type_specs/generator_file_ot.sql
@../../src/database/codegen_util/type_specs/generator_file_tt.sql
@../../src/database/codegen_util/type_specs/output_console_ot.sql
@../../src/database/codegen_util/type_specs/output_table_ot.sql

prompt rules packages
@../../src/database/codegen_util/package_specs/pkg_rules.sql
@../../src/database/codegen_util/package_specs/pkg_data_access_rules.sql
@../../src/database/codegen_util/package_specs/pkg_codegen.sql


prompt type bodies
@../../src/database/codegen_util/type_bodies/column_definition_ot.sql
@../../src/database/codegen_util/type_bodies/form_data_access_ot.sql
@../../src/database/codegen_util/type_bodies/form_data_types_ot.sql
@../../src/database/codegen_util/type_bodies/form_log_trigger_ot.sql
@../../src/database/codegen_util/type_bodies/generator_form_ot.sql
@../../src/database/codegen_util/type_bodies/generator_options_ot.sql
@../../src/database/codegen_util/type_bodies/generator_output_ot.sql
@../../src/database/codegen_util/type_bodies/output_console_ot.sql
@../../src/database/codegen_util/type_bodies/output_table_ot.sql
@../../src/database/codegen_util/type_bodies/table_definition_ot.sql

prompt package bodies
@../../src/database/codegen_util/package_bodies/pkg_codegen.sql


