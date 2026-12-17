create or replace procedure camddmw.dm_refresh_all_unit_data
(
    in  fullRefresh_in              boolean,
    in  incrementalRefreshDate_in   date,
    out errorJson_out               json,
    out result_out                  boolean
)
as
$$
declare
    cProcedureName constant text := 'dm_refresh_all_unit_data';

    -- Stacked Diagnostic Variables
    vErrorReturnedSqlstate      text;
    vErrorMessageText           text;
    vErrorPgExceptionDetail     text;
    vErrorPgExceptionHint       text;
    vErrorPgExceptionContext    text;
    vErrorSchemaName            text;
    vErrorTableName             text;
    vErrorColumnName            text;
    vErrorConstraintName        text;
begin    
    RAISE INFO 'clear_tables start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_clear_tables(fullRefresh_in, incrementalRefreshDate_in, errorJson_out, result_out);
    if not result_out then
    	raise exception '%-%', 'dm_refresh_clear_tables', errorJson_out;
    end if;
    
    RAISE INFO 'program_year_dim start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_program_year_dim(errorJson_out, result_out);
    if not result_out then
    	return;
    end if;
    
    RAISE INFO 'unit_phase_year_dim start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_unit_phase_year_dim(errorJson_out, result_out);
    if not result_out then
    	return;
    end if;
    
    RAISE INFO 'unit_fact start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_unit_fact(errorJson_out, result_out);
    if not result_out then
    	return;
    end if;
    
    RAISE INFO 'unit_type_year_dim start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_unit_type_year_dim(fullRefresh_in, incrementalRefreshDate_in, errorJson_out, result_out);
    if not result_out then
    	return;
    end if;
    
    RAISE INFO 'rep_year_dim start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_rep_year_dim(errorJson_out, result_out);
    if not result_out then
    	return;
    end if;
    
    RAISE INFO 'owner_year_dim start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_owner_year_dim(fullRefresh_in, incrementalRefreshDate_in, errorJson_out, result_out);
    if not result_out then
    	return;
    end if;
    
    RAISE INFO 'control_year_dim start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_control_year_dim(fullRefresh_in, incrementalRefreshDate_in, errorJson_out, result_out);
    if not result_out then
    	return;
    end if;
    
    RAISE INFO 'fuel_year_dim start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_fuel_year_dim(fullRefresh_in, incrementalRefreshDate_in, errorJson_out, result_out);
    if not result_out then
    	return;
    end if;
    
    RAISE INFO 'rep_display_fact start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_rep_display_fact(fullRefresh_in, incrementalRefreshDate_in, errorJson_out, result_out);
    if not result_out then
    	return;
    end if;
    
    RAISE INFO 'owner_display_fact start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_owner_display_fact(fullRefresh_in, incrementalRefreshDate_in, errorJson_out, result_out);
    if not result_out then
    	return;
    end if;
    
    RAISE INFO 'update_details start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_unit_fact_update_details(fullRefresh_in, incrementalRefreshDate_in, errorJson_out, result_out);
    if not result_out then
    	return;
    end if;
    
    RAISE INFO 'monitor_fact start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_monitor_fact(fullRefresh_in, incrementalRefreshDate_in, errorJson_out, result_out);
    if not result_out then
    	return;
    end if;
    
    RAISE INFO 'stacks_pipes_update update start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_unit_fact_stacks_pipes_update(fullRefresh_in, incrementalRefreshDate_in, errorJson_out, result_out);
    if not result_out then
    	return;
    end if;      
    
    RAISE INFO 'unit data load complete: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss');
    
    -- Return Values
    errorJson_out := null;
    result_out := true;
    
exception when others then
    get stacked diagnostics 
        vErrorReturnedSqlstate      = RETURNED_SQLSTATE,
        vErrorMessageText           = MESSAGE_TEXT,
        vErrorPgExceptionDetail     = PG_EXCEPTION_DETAIL,
        vErrorPgExceptionHint       = PG_EXCEPTION_HINT,
        vErrorPgExceptionContext    = PG_EXCEPTION_CONTEXT,
        vErrorSchemaName            = SCHEMA_NAME,
        vErrorTableName             = TABLE_NAME,
        vErrorColumnName            = COLUMN_NAME,
        vErrorConstraintName        = CONSTRAINT_NAME;
    
    errorJson_out := jsonb_build_object
                     (
                        'routine_name',             cProcedureName,
                        'returned_sqlstate',        vErrorReturnedSqlstate,
                        'message_text',             vErrorMessageText,
                        'pg_exception_detail',      vErrorPgExceptionDetail,
                        'pg_exception_hint',        vErrorPgExceptionHint,
                        'pg_exception_context',     vErrorPgExceptionContext,
                        'schema_name',              vErrorSchemaName,
                        'table_name',               vErrorTableName,
                        'column_name',              vErrorColumnName,
                        'constraint_name',          vErrorConstraintName
                     );
    
    result_out := false;
end;
$$
language plpgsql;
