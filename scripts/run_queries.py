from __future__ import annotations

import sqlite3
from pathlib import Path

import pandas as pd

BASE_DIR = Path(__file__).resolve().parents[1]
DB_PATH = BASE_DIR / 'acs_sql_project.db'
OUT_PATH = BASE_DIR / 'output' / 'query_results.md'

QUERIES = {
    'Q1 Cohort + Severe Killip %': """
SELECT
    COUNT(*) AS n_patients,
    ROUND(100.0 * AVG(CASE WHEN killip_class IN ('III', 'IV') THEN 1 ELSE 0 END), 2) AS severe_killip_pct
FROM patients
""",
    'Q2 Severe by Age Group': """
SELECT
    age_group,
    COUNT(*) AS n,
    ROUND(100.0 * AVG(CASE WHEN killip_class IN ('III', 'IV') THEN 1 ELSE 0 END), 2) AS severe_killip_pct
FROM patients
GROUP BY age_group
ORDER BY severe_killip_pct DESC
""",
    'Q3 Severe by Sex': """
SELECT
    sex,
    COUNT(*) AS n,
    ROUND(100.0 * AVG(CASE WHEN killip_class IN ('III', 'IV') THEN 1 ELSE 0 END), 2) AS severe_killip_pct
FROM patients
GROUP BY sex
ORDER BY severe_killip_pct DESC
""",
    'Q8 Severe by Creatinine Quartile (Window)': """
WITH ranked AS (
    SELECT
        patient_id,
        creatinine_umol_l,
        NTILE(4) OVER (ORDER BY creatinine_umol_l) AS creatinine_quartile,
        killip_class
    FROM patients
    WHERE creatinine_umol_l IS NOT NULL
)
SELECT
    creatinine_quartile,
    COUNT(*) AS n,
    ROUND(100.0 * AVG(CASE WHEN killip_class IN ('III','IV') THEN 1 ELSE 0 END), 2) AS severe_killip_pct
FROM ranked
GROUP BY creatinine_quartile
ORDER BY creatinine_quartile
""",
    'Q11 Severe by ACS Type': """
SELECT
    acs_type,
    COUNT(*) AS n,
    ROUND(100.0 * AVG(CASE WHEN killip_class IN ('III','IV') THEN 1 ELSE 0 END), 2) AS severe_killip_pct
FROM patients
GROUP BY acs_type
ORDER BY severe_killip_pct DESC
""",
}


def main() -> None:
    conn = sqlite3.connect(DB_PATH)

    sections = ['# SQL Query Results', '']
    for title, query in QUERIES.items():
        df = pd.read_sql_query(query, conn)
        sections.append(f'## {title}')
        sections.append(df.to_markdown(index=False))
        sections.append('')

    conn.close()
    OUT_PATH.write_text('\n'.join(sections), encoding='utf-8')
    print(f'Wrote: {OUT_PATH}')


if __name__ == '__main__':
    main()
