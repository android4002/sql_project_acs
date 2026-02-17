-- Q1. Размер когорты и доля тяжелых классов Killip (III-IV)
SELECT
    COUNT(*) AS n_patients,
    ROUND(100.0 * AVG(CASE WHEN killip_class IN ('III', 'IV') THEN 1 ELSE 0 END), 2) AS severe_killip_pct
FROM patients;

-- Q2. Доля тяжелых случаев по возрастным группам
SELECT
    age_group,
    COUNT(*) AS n,
    ROUND(100.0 * AVG(CASE WHEN killip_class IN ('III', 'IV') THEN 1 ELSE 0 END), 2) AS severe_killip_pct
FROM patients
GROUP BY age_group
ORDER BY severe_killip_pct DESC;

-- Q3. Доля тяжелых случаев по полу
SELECT
    sex,
    COUNT(*) AS n,
    ROUND(100.0 * AVG(CASE WHEN killip_class IN ('III', 'IV') THEN 1 ELSE 0 END), 2) AS severe_killip_pct
FROM patients
GROUP BY sex
ORDER BY severe_killip_pct DESC;

-- Q4. Матрица риска: возраст x пол
SELECT
    age_group,
    sex,
    COUNT(*) AS n,
    ROUND(100.0 * AVG(CASE WHEN killip_class IN ('III', 'IV') THEN 1 ELSE 0 END), 2) AS severe_killip_pct
FROM patients
GROUP BY age_group, sex
HAVING COUNT(*) >= 20
ORDER BY severe_killip_pct DESC, n DESC;

-- Q5. Признаки, связанные с тяжелым Killip
SELECT
    ROUND(AVG(CASE WHEN killip_class IN ('III','IV') THEN hr_adm END), 2) AS hr_severe,
    ROUND(AVG(CASE WHEN killip_class IN ('I','II') THEN hr_adm END), 2) AS hr_non_severe,
    ROUND(AVG(CASE WHEN killip_class IN ('III','IV') THEN spo2_adm END), 2) AS spo2_severe,
    ROUND(AVG(CASE WHEN killip_class IN ('I','II') THEN spo2_adm END), 2) AS spo2_non_severe,
    ROUND(AVG(CASE WHEN killip_class IN ('III','IV') THEN lvef_pct END), 2) AS lvef_severe,
    ROUND(AVG(CASE WHEN killip_class IN ('I','II') THEN lvef_pct END), 2) AS lvef_non_severe
FROM patients;

-- Q6. Коморбидность и тяжелый Killip, Обьединение нескольких селектов без удаления дублей
SELECT
    'diabetes' AS factor,
    ROUND(100.0 * AVG(CASE WHEN diabetes = 'Да' AND killip_class IN ('III','IV') THEN 1 ELSE 0 END), 2) AS severe_with_factor_pct,
    ROUND(100.0 * AVG(CASE WHEN diabetes = 'Да' THEN 1 ELSE 0 END), 2) AS factor_prevalence_pct
FROM patients
UNION ALL
SELECT
    'renal_failure',
    ROUND(100.0 * AVG(CASE WHEN renal_failure = 'Да' AND killip_class IN ('III','IV') THEN 1 ELSE 0 END), 2),
    ROUND(100.0 * AVG(CASE WHEN renal_failure = 'Да' THEN 1 ELSE 0 END), 2)
FROM patients
UNION ALL
SELECT
    'atrial_fibrillation',
    ROUND(100.0 * AVG(CASE WHEN atrial_fibrillation = 'Да' AND killip_class IN ('III','IV') THEN 1 ELSE 0 END), 2),
    ROUND(100.0 * AVG(CASE WHEN atrial_fibrillation = 'Да' THEN 1 ELSE 0 END), 2)
FROM patients;

-- Q7. Топ-10 пациентов по простому rule-based risk score
WITH scored AS (
    SELECT
        patient_id,
        age_group,
        sex,
        acs_type,
        killip_class,
        (
            CASE WHEN age_group = 'Больше 75' THEN 2 WHEN age_group = '61-75' THEN 1 ELSE 0 END +
            CASE WHEN hr_adm >= 100 THEN 1 ELSE 0 END +
            CASE WHEN spo2_adm < 94 THEN 1 ELSE 0 END +
            CASE WHEN lvef_pct < 40 THEN 2 ELSE 0 END +
            CASE WHEN renal_failure = 'Да' THEN 1 ELSE 0 END +
            CASE WHEN diabetes = 'Да' THEN 1 ELSE 0 END
        ) AS risk_score
    FROM patients
)
SELECT *
FROM scored
ORDER BY risk_score DESC, patient_id
LIMIT 10;

-- Q8. Квартильный ranking по креатинину (оконная функция)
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
ORDER BY creatinine_quartile;

-- Q9. Пропуски по ключевым лабораторным признакам
SELECT
    ROUND(100.0 * AVG(CASE WHEN lvef_pct IS NULL THEN 1 ELSE 0 END), 2) AS lvef_missing_pct,
    ROUND(100.0 * AVG(CASE WHEN inr IS NULL THEN 1 ELSE 0 END), 2) AS inr_missing_pct,
    ROUND(100.0 * AVG(CASE WHEN fasting_glucose_mmol_l IS NULL THEN 1 ELSE 0 END), 2) AS glucose_missing_pct,
    ROUND(100.0 * AVG(CASE WHEN total_chol_mmol_l IS NULL THEN 1 ELSE 0 END), 2) AS chol_missing_pct
FROM patients;

-- Q10. Вьюха для BI/дашборда: cohort_risk_snapshot
DROP VIEW IF EXISTS cohort_risk_snapshot;
CREATE VIEW cohort_risk_snapshot AS
SELECT
    patient_id,
    age_group,
    sex,
    acs_type,
    killip_class,
    sbp_adm,
    dbp_adm,
    hr_adm,
    spo2_adm,
    bmi,
    creatinine_umol_l,
    egfr_ml_min_1_73,
    fasting_glucose_mmol_l,
    lvef_pct,
    CASE WHEN killip_class IN ('III','IV') THEN 1 ELSE 0 END AS severe_killip_flag
FROM patients;

-- Q11. Срез по типу ОКС и severe-killip
SELECT
    acs_type,
    COUNT(*) AS n,
    ROUND(100.0 * AVG(CASE WHEN killip_class IN ('III','IV') THEN 1 ELSE 0 END), 2) AS severe_killip_pct
FROM patients
GROUP BY acs_type
ORDER BY severe_killip_pct DESC;

-- Q12. Категориальный профиль top-risk группы
WITH scored AS (
    SELECT
        *,
        (
            CASE WHEN age_group = 'Больше 75' THEN 2 WHEN age_group = '61-75' THEN 1 ELSE 0 END +
            CASE WHEN hr_adm >= 100 THEN 1 ELSE 0 END +
            CASE WHEN spo2_adm < 94 THEN 1 ELSE 0 END +
            CASE WHEN lvef_pct < 40 THEN 2 ELSE 0 END +
            CASE WHEN renal_failure = 'Да' THEN 1 ELSE 0 END +
            CASE WHEN diabetes = 'Да' THEN 1 ELSE 0 END
        ) AS risk_score
    FROM patients
), top_risk AS (
    SELECT *
    FROM scored
    WHERE risk_score >= 4
)
SELECT
    COUNT(*) AS n_top_risk,
    ROUND(100.0 * AVG(CASE WHEN killip_class IN ('III','IV') THEN 1 ELSE 0 END), 2) AS severe_killip_pct,
    ROUND(AVG(hr_adm), 2) AS avg_hr,
    ROUND(AVG(spo2_adm), 2) AS avg_spo2,
    ROUND(AVG(lvef_pct), 2) AS avg_lvef
FROM top_risk;
