create materialized view camddmw.MV_REP_DISPLAY_FACT
as 
select  pry.unit_id,
        pry.op_year,
        string_agg
        (
            ppl_id || 
            case
                when ( pry.op_year = extract( year from pry.begin_date ) ) and ( pry.op_year = extract( year from pry.end_date ) )
                then ' (Started ' || to_char( pry.begin_date, 'Mon dd, YYYY' ) || ')(Ended ' || to_char( pry.end_date, 'Mon dd, YYYY' ) || ')'
                when ( pry.op_year = extract( year from pry.begin_date ) )
                then ' (Started ' || to_char( pry.begin_date, 'Mon dd, YYYY' ) || ')'
                when ( pry.op_year = extract( year from pry.end_date ) )
                then ' (Ended ' || to_char( pry.end_date, 'Mon dd, YYYY' ) || ')'
                else ''
            end,
            ', ' order by pry.begin_date
        ) as primary_rep_info
  from  camddmw.UNIT_PRIMARY_REP_YEAR_GET() pry
 group
    by  pry.unit_id,
        pry.op_year
 order
    by  pry.unit_id,
        pry.op_year;


comment on materialized view camddmw.MV_REP_DISPLAY_FACT is 'Contains the primary rep information for unit and year combinations.';