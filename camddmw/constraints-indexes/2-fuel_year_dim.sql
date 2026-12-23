ALTER TABLE IF EXISTS camddmw.fuel_year_dim
    ADD CONSTRAINT fuel_year_dim_pk PRIMARY KEY (op_year, unit_id, fuel_code, "indicator");

ALTER TABLE IF EXISTS camddmw.fuel_year_dim
    ADD CONSTRAINT fuel_year_dim_fk FOREIGN KEY (unit_id, op_year) 
	REFERENCES camddmw.unit_fact(unit_id, op_year) ON DELETE CASCADE;	
