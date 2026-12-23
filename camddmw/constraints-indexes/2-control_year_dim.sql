ALTER TABLE IF EXISTS camddmw.control_year_dim
    ADD CONSTRAINT control_year_dim_pk PRIMARY KEY (op_year, unit_id, control_code, "parameter");

ALTER TABLE IF EXISTS camddmw.control_year_dim
    ADD CONSTRAINT control_year_dim_fk FOREIGN KEY (unit_id, op_year) 
	REFERENCES camddmw.unit_fact(unit_id, op_year) ON DELETE CASCADE;	
