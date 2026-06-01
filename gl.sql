SELECT
    gl.name AS ledger_name,
    gjh.period_name,
    gjh.je_header_id,
    gjh.name AS journal_name,
    gjh.je_source AS journal_source,
    gjh.je_category AS journal_category,
    gjh.status AS journal_status,
    gjh.posted_date,
    gjl.je_line_num,
    gjl.effective_date,
    gcc.segment1 AS company,
    gcc.segment2 AS cost_center,
    gcc.segment3 AS account,
    gcc.segment4 AS product,
    gcc.segment5 AS future_use,
    (gcc.segment1 || '.' || gcc.segment2 || '.' || gcc.segment3 || '.' || gcc.segment4) AS account_concat,
    gjl.entered_dr,
    gjl.entered_cr,
    gjl.accounted_dr,
    gjl.accounted_cr,
    gjl.description AS line_description,
    ROUND(wd
        SUM(NVL(gjl.accounted_dr, 0) - NVL(gjl.accounted_cr, 0))
        OVER (PARTITION BY gcc.segment1, gcc.segment2, gcc.segment3 ORDER BY gjl.effective_date, gjh.je_header_id, gjl.je_line_num),
    2) AS running_balance
FROM
    gl_je_headers gjh
JOIN
    gl_je_lines gjl ON gjh.je_header_id = gjl.je_header_id
JOIN
    gl_code_combinations gcc ON gjl.code_combination_id = gcc.code_combination_id
JOIN
    gl_ledgers gl ON gjh.ledger_id = gl.ledger_id
WHERE
    gl.name = :p_ledger_name
    AND gjh.period_name BETWEEN :p_period_start AND :p_period_end
    AND gjh.status = 'P'  -- Somente lançamentos postados

	