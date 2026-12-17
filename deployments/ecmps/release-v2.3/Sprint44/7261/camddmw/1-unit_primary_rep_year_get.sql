create or replace function camddmw.UNIT_PRIMARY_REP_YEAR_GET()
    returns table
    (
        unit_id numeric(12),
        op_year numeric(4),
        ppl_id numeric(12),
        begin_date timestamp(0),
        end_date timestamp(0)
    )
 language plpgsql
as $function$
declare
    ryd_cursor cursor for
        select  ryd.unit_id,
                ryd.op_year,
                ryd.ppl_id,
                ryd.begin_date::date as begin_date,
                ryd.end_date::date as end_date
          from  camddmw.REP_YEAR_DIM ryd
         where  ( ryd.rep_code = 'PRM' or ryd.rep_code is null ) --? Do we want to include the nulls?  They do exist.
         group
            by  ryd.unit_id,
                ryd.op_year,
                ryd.ppl_id,
                ryd.begin_date::date,
                ryd.end_date::date
         order
            by  ryd.unit_id,
                ryd.op_year,
                ryd.ppl_id,
                ryd.begin_date::date,
                ryd.end_date::date desc;
    
    read_record record;
    work_record record;
begin
    
    open ryd_cursor;
    
    fetch next from ryd_cursor into work_record;
    
    if found then
    
        loop
            
            fetch next from ryd_cursor into read_record;
            
        exit when not found;
            
            if -- Determine Whether unit_id/op_year/ppl_id Combination has changed
               ( read_record.unit_id != work_record.unit_id ) or
               ( read_record.op_year != work_record.op_year ) or
               ( read_record.ppl_id  != work_record.ppl_id  )
               or
               -- Determine Whether a Date Range Gap Occurred
               ( work_record.end_date is not null ) and ( read_record.begin_date > work_record.end_date + 1 )
            then
                
                -- Include Row for Previous unit_id/op_year/ppl_id Combination or Range
                unit_id := work_record.unit_id;
                op_year := work_record.op_year;
                ppl_id := work_record.ppl_id;
                begin_date := work_record.begin_date;
                end_date := work_record.end_date;
                
                return next;
                
                work_record := read_record;
                
            elsif -- Determine Whether the Working End Date Should Be Extended
                  ( work_record.end_date is not null ) and ( ( read_record.end_date is null ) or ( read_record.end_date > work_record.end_date ) )
            then
                
                work_record.end_date := read_record.end_date;
                
            end if;
            
        end loop;
        
        -- Include Row for the Last unit_id/op_year/ppl_id Combination
        unit_id := work_record.unit_id;
        op_year := work_record.op_year;
        ppl_id := work_record.ppl_id;
        begin_date := work_record.begin_date;
        end_date := work_record.end_date;
        
        return next;
    
    end if;
    
    close ryd_cursor;
    
end;
$function$
;
