ALTER TABLE IF EXISTS camddmw.program_year_dim
    ADD CONSTRAINT program_year_dim_pk PRIMARY KEY (op_year, unit_id, prg_code);
