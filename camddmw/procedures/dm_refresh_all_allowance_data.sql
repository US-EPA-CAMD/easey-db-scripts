create or replace procedure camddmw.dm_refresh_all_allowance_data
(
    in  fullRefresh_in              boolean,
    in  incrementalRefreshDate_in   date,
    out errorJson_out               json,
    out result_out                  boolean
)
as
$$
declare
    cProcedureName constant text := 'dm_refresh_all_allowance_data';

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
	RAISE INFO 'account_fact start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_account_fact(fullRefresh_in, incrementalRefreshDate_in, errorJson_out, result_out);
    if not result_out then
    	return;
    end if;    
    
	RAISE INFO 'account_owner_dim start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_account_owner_dim(errorJson_out, result_out);
    if not result_out then
    	return;
    end if;
    
	RAISE INFO 'account_rep_dim start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_account_rep_dim(errorJson_out, result_out);
    if not result_out then
    	return;
    end if;
    
	RAISE INFO 'allowance_holding_dim start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_allowance_holding_dim(errorJson_out, result_out);
    if not result_out then
    	return;
    end if;
    
	RAISE INFO 'transaction_fact start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_transaction_fact(fullRefresh_in, incrementalRefreshDate_in, errorJson_out, result_out);
    if not result_out then
    	return;
    end if;
    
	RAISE INFO 'transaction_block_dim start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_transaction_block_dim(fullRefresh_in, incrementalRefreshDate_in, errorJson_out, result_out);
    if not result_out then
    	return;
    end if;
    
	RAISE INFO 'transaction_owner_dim start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_transaction_owner_dim(fullRefresh_in, incrementalRefreshDate_in, errorJson_out, result_out);
    if not result_out then
    	return;
    end if;
        
	RAISE INFO 'bank_dim start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_bank_dim(errorJson_out, result_out);
    if not result_out then
    	return;
    end if;
        
	RAISE INFO 'state_allocation_fact start: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	call camddmw.dm_refresh_state_allocation_fact(errorJson_out, result_out);
    if not result_out then
    	return;
    end if;    
    
    RAISE INFO 'allowance data load complete: %', to_char(clock_timestamp(), 'mm/dd/yyyy hh24:mi:ss'); 
	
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
