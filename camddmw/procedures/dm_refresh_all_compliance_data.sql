create or replace procedure camddmw.dm_refresh_all_compliance_data
(
    in  fullRefresh_in              boolean,
    in  incrementalRefreshDate_in   date,
    out errorJson_out               json,
    out result_out                  boolean
)
as
$$
declare
    cProcedureName constant text := 'dm_refresh_all_compliance_data';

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
	RAISE INFO 'allowance_compliance_dim_ams start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_allowance_compliance_dim_ams(fullRefresh_in, incrementalRefreshDate_in, errorJson_out, result_out);
    if not result_out then
    	return;
    end if;
    
	RAISE INFO 'allowance_compliance_dim_nats start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_allowance_compliance_dim_nats(fullRefresh_in, incrementalRefreshDate_in, errorJson_out, result_out);
    if not result_out then
    	return;
    end if;
    
    RAISE INFO 'account_compliance_dim clean up start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	delete from camddmw.account_compliance_dim acd
    	where acd.data_source = 'AMS'
    		and not exists(select acb.account_comp_id 
    						from camdsnap.account_compliance_balance_ss acb
    							join camdsnap.account_compliance_ss ac
    								on acb.account_comp_id = ac.account_comp_id
    							join camdsnap.account_ss a
    								on ac.account_id = a.account_id 
    									and a.account_number = acd.account_number
    							join camdsnap.compliance_period_ss cp
    								on ac.comp_period_id = cp.comp_period_id
    							join camdsnap.program_vintage_ss pv
    								on cp.prg_vintage_id = pv.prg_vintage_id 
    									and pv.prg_cd = acd.prg_code
    									and pv.vintage_year = acd.op_year);
    
	RAISE INFO 'unit_compliance_dim start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_unit_compliance_dim(fullRefresh_in, incrementalRefreshDate_in, errorJson_out, result_out);
    if not result_out then
    	return;
    end if;   
        
    RAISE INFO 'compliance data load complete: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss');   
        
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
