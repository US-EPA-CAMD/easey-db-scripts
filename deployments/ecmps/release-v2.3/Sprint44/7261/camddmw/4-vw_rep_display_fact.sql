-- View: camddmw.vw_rep_display_fact

create or replace view camddmw.vw_rep_display_fact
as
select  d.unit_id::numeric(12) as unit_id,
        d.op_year::numeric(4) as op_year,
        d.primary_rep_info
  from  camddmw.MV_REP_DISPLAY_FACT d;
