alter table camdnats.ttrantype
	add column TRANS_TYPE_CD VARCHAR(7);
	
COMMENT ON COLUMN camdnats.ttrantype.TRANS_TYPE_CD
    IS 'Mapping to TRANSACTION_TYPE_CODE';	

UPDATE camdnats.ttrantype
SET TRANS_TYPE_CD = CASE
						WHEN trantype_cd = 'RC' THEN 'ERLYRED'
						WHEN trantype_cd = 'TE' THEN 'EMISS'
						WHEN trantype_cd = 'EC' THEN 'ERRCORR'
						WHEN trantype_cd = 'ER' THEN 'ERRREV'
						WHEN trantype_cd = 'IA' THEN 'INITALL'
						WHEN trantype_cd = 'OI' THEN 'OPTALL'
						WHEN trantype_cd = 'PE' THEN 'OFFPEN'
						WHEN trantype_cd = 'TR' THEN 'PRIVATE'
						WHEN trantype_cd = 'SA' THEN 'STATE'
						WHEN trantype_cd = 'TB' THEN 'TAKEBCK'
						WHEN trantype_cd = 'TN' THEN 'TN'
						WHEN trantype_cd = 'TC' THEN 'TC'
						WHEN trantype_cd = 'NC' THEN 'NC'
						ELSE NULL
					END;