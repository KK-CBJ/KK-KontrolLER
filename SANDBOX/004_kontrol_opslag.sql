/* DROP FUNCTION IF EXISTS sandbox.kontrol_opslag(
	_tabel_skema text
	,_tabel_navn text
	,_tabel_kolonne text
	,_tabel_filter text
	,_tabel_order text

	,_tabel_kolonne_extra_lst text[]

	,_attr_value text
) CASCADE;
--*/

CREATE OR REPLACE FUNCTION sandbox.kontrol_opslag(
	_tabel_skema text
	,_tabel_navn text
	,_tabel_kolonne text
	,_tabel_filter text
	,_tabel_order text

	,_tabel_kolonne_extra_lst text[]

	,_attr_value text
)
	RETURNS TEXT[]
	STABLE
	LANGUAGE plpgsql AS
$BODY$

DECLARE

	_attr_value_opslag text;

	_tabel_kolonne_arr text[];

BEGIN

	IF _tabel_skema IS NULL
		OR _tabel_navn IS NULL
		OR _tabel_kolonne IS NULL
	THEN

		RETURN ARRAY[
			ARRAY[
				'Valid:'
				,NULL::text
			]
			,ARRAY[
				'Value as text:'
				,_attr_value
			]
		];

	END IF;


	SELECT
		array_agg(
			-- FORMAT(
-- $$%1$I::text
			-- ,LOWER(%1$I::text)
			-- ,REPLACE(%1$I::text, ' ', '')
			-- ,REPLACE(LOWER(%1$I::text), ' ', '')$$
				-- ,u.tabel_kolonne
				-- ,u._order
			-- )
			FORMAT(
$$%1$I::text
			,LOWER(%1$I::text)
			,regexp_replace(%1$I::text, '[ \r\n\t]+', '', 'g')
			,regexp_replace(LOWER(%1$I::text), '[ \r\n\t]+', '', 'g')$$
				,u.tabel_kolonne
				,u._order
			)
			ORDER BY u._order
		)
	FROM UNNEST(
			ARRAY[
				_tabel_kolonne
			] || _tabel_kolonne_extra_lst
		) WITH ORDINALITY u(tabel_kolonne, _order)
	INTO _tabel_kolonne_arr;


/*
	EXECUTE FORMAT(
$$SELECT
	%3$I::text
FROM %1$I.%2$I
	,ler20.kontrol_other(%4$L) _attr_value_other
WHERE %5$s%6$s
LIMIT 1$$
			,_tabel_skema
			,_tabel_navn
			,_tabel_kolonne

			,_attr_value

			,'(' || NULLIF(TRIM(_tabel_filter), '') || E')\n\t AND '
			,FORMAT(
				$$(
	ARRAY[
		%1$I
		,LOWER(%1$I)
		,REPLACE(%1$I, ' ', '')
		,REPLACE(LOWER(%1$I), ' ', '')
	]::text[] && ARRAY[
		%2$L
		,LOWER(%2$L)
		,_attr_value_other[2][2]
		,LOWER(_attr_value_other[2][2])
		,REPLACE(%2$L, ' ', '')
		,REPLACE(LOWER(%2$L), ' ', '')
		,REPLACE(_attr_value_other[2][2], ' ', '')
		,REPLACE(LOWER(_attr_value_other[2][2]), ' ', '')
	]::text[]
)$$
				,_tabel_kolonne
				,_attr_value
			)
		)
		INTO _attr_value_opslag;
-- */


	EXECUTE FORMAT(
$$SELECT
	%3$I::text
FROM %1$I.%2$I
	,ler20.kontrol_other(%4$L) _attr_value_other
WHERE %5$s%6$s
ORDER BY %7$s
	,%8$s
LIMIT 1$$
			,_tabel_skema
			,_tabel_navn
			,_tabel_kolonne

			,_attr_value

			,'(' || NULLIF(TRIM(_tabel_filter), '') || E')\n\t AND '
			,FORMAT(
				$$(
		ARRAY[
			%1$L
			,LOWER(%1$L)
			,_attr_value_other[2][2]
			,LOWER(_attr_value_other[2][2])
			,regexp_replace(%1$L, '[ \r\n\t]+', '', 'g')
			,regexp_replace(LOWER(%1$L), '[ \r\n\t]+', '', 'g')
			,regexp_replace(_attr_value_other[2][2], '[ \r\n\t]+', '', 'g')
			,regexp_replace(LOWER(_attr_value_other[2][2]), '[ \r\n\t]+', '', 'g')
		]::text[] && ARRAY[
			%2$s
		]::text[]
)$$
				,_attr_value
				,array_to_string(
					_tabel_kolonne_arr
					,E'\n\t\t\t,'
				)
			)
			,FORMAT(
				$$(
		ARRAY[
			%1$L
			,LOWER(%1$L)
			,_attr_value_other[2][2]
			,LOWER(_attr_value_other[2][2])
			,REPLACE(%1$L, ' ', '')
			,REPLACE(LOWER(%1$L), ' ', '')
			,REPLACE(_attr_value_other[2][2], ' ', '')
			,REPLACE(LOWER(_attr_value_other[2][2]), ' ', '')
		]::text[] && ARRAY[
			%2$s
		]::text[]
)$$
				,_attr_value
				,_tabel_kolonne_arr[1]
			)
			,COALESCE(NULLIF(TRIM(_tabel_order), ''), QUOTE_IDENT(_tabel_kolonne))
		)
		INTO _attr_value_opslag;



	RETURN ARRAY[
		ARRAY[
			'Valid:'
			,CASE
				WHEN _attr_value IS NULL
				THEN NULL
				WHEN _attr_value_opslag IS NULL
				THEN FALSE
				ELSE TRUE
			END::text
		]
		,ARRAY[
			'Value as text:'
			,COALESCE(_attr_value_opslag, _attr_value)
		]
	];


-- EXCEPTION
	-- WHEN others THEN

		-- RETURN ARRAY[
			-- ARRAY[
				-- 'Valid:'
				-- ,FALSE::text
			-- ]
			-- ,ARRAY[
				-- 'Value as text:'
				-- ,_attr_value
			-- ]
			-- ,ARRAY[
				-- 'Error Msg:'
				-- ,SQLERRM
			-- ]
		-- ];

END $BODY$;