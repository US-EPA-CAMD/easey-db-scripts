create materialized view camddmw.MV_REP_DISPLAY_FACT
as 
select  res.unit_id,
        res.op_year,
        string_agg( res.rep_info, ', ' ) as primary_rep_info
  from  (
            select  pry.unit_id,
                    pry.op_year,
                    (
                        pry.ppl_id::text ||
                        case
                           when ( pry.op_year = extract( year from pry.begin_date ) ) and ( pry.op_year = extract( year from pry.end_date ) )
                           then ' (Started ' || to_char( pry.begin_date, 'Mon dd, YYYY' ) || ')(Ended ' || to_char( pry.end_date, 'Mon dd, YYYY' ) || ')'
                           when ( pry.op_year = extract( year from pry.begin_date ) )
                           then ' (Started ' || to_char( pry.begin_date, 'Mon dd, YYYY' ) || ')'
                           when ( pry.op_year = extract( year from pry.end_date ) )
                           then ' (Ended ' || to_char( pry.end_date, 'Mon dd, YYYY' ) || ')'
                           else ''
                        end
                    ) as rep_info,
                    (
                        row_number() over
                        (
                            partition
                                by  pry.unit_id,
                                    pry.op_year,
                                    pry.ppl_id
                             order
                                by  pry.unit_id,
                                    pry.op_year,
                                    pry.begin_date
                        )
                    ) as row_num
              from  camddmw.UNIT_PRIMARY_REP_YEAR_GET() pry
             group
                by  pry.unit_id,
                    pry.op_year,
                    pry.ppl_id,
                    pry.begin_date,
                    pry.end_date
             order
                by  pry.unit_id,
                    pry.op_year,
                    pry.begin_date,
                    ( 
                        row_number() over
                        (
                            partition
                                by  pry.unit_id,
                                    pry.op_year,
                                    pry.ppl_id
                             order
                                by  pry.unit_id,
                                    pry.op_year,
                                    pry.begin_date
                        )
                    )
        ) res
 where  res.row_num = 1
 group
    by  res.unit_id,
        res.op_year;


comment on materialized view camddmw.MV_REP_DISPLAY_FACT is 'Contains the primary rep information for unit and year combinations.';