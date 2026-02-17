from __future__ import annotations

import sqlite3
from pathlib import Path

import pandas as pd

BASE_DIR = Path(__file__).resolve().parents[1]
XLSX_PATH = Path('/Users/android/PycharmProjects/MedML/clustering-analysis/Очищенная таблица.xlsx')
DB_PATH = BASE_DIR / 'acs_sql_project.db'
SCHEMA_PATH = BASE_DIR / 'sql' / '01_schema.sql'

COLUMN_MAP = {
    'Возраст(групп)': 'age_group',
    'Пол': 'sex',
    'Трудоспособность': 'work_status',
    'Инфаркт миокарда (ИМ)': 'hx_mi',
    'Стенокардия напряжения': 'angina_exertional',
    'Хрон. Сердечная недостаточность (ХСН)': 'chf',
    'Арт.гипертензия (АГ)': 'hypertension',
    'Почечная недостаточность': 'renal_failure',
    'Инсульт/Транзиторная ишемическая атака': 'stroke_tia',
    'Коронарные стенозы при коронарографии': 'coronary_stenosis_cag',
    'Чрескожные коронарные вмеш-ва (ЧКВ)/Шунтирование': 'prior_pci_cabg',
    'Фибрилляция предсердий': 'atrial_fibrillation',
    'Курение': 'smoking_status',
    'Употребление алкоголя в последний месяц': 'alcohol_last_month',
    'Сахарный диабет': 'diabetes',
    'ХОБЛ/Бр.астма': 'copd_asthma',
    'Систолическое АД (в мм рт.ст.) при поступлении': 'sbp_adm',
    'Диастолическое АД (в мм рт.ст.) при поступлении': 'dbp_adm',
    'ЧСС в минуту при поступлении': 'hr_adm',
    'SpO2 в % при поступлении': 'spo2_adm',
    'боль, дискомфорт в груди': 'symptom_chest_pain',
    'одышка, удушье': 'symptom_dyspnea',
    'слабость': 'symptom_weakness',
    'Класс Killip при первом медицинском контакте или при поступлении': 'killip_class',
    'Тип ОКС': 'acs_type',
    'ИМТ': 'bmi',
    'Креатинин, мкмоль/л': 'creatinine_umol_l',
    'СКФ, mL/min/1.73m2': 'egfr_ml_min_1_73',
    'Общий холестерин, ммоль/л': 'total_chol_mmol_l',
    'Глюкоза, ммоль/л натощак': 'fasting_glucose_mmol_l',
    'Гемоглобин, г/л': 'hemoglobin_g_l',
    'Гематокрит, %': 'hematocrit_pct',
    'Лейкоциты, тыс/мкл': 'leukocytes_10e9_l',
    'Тромбоциты, тыс/мкл': 'platelets_10e9_l',
    'МНО': 'inr',
    'Фракция выброса ЛЖ, %': 'lvef_pct',
}


def main() -> None:
    df = pd.read_excel(XLSX_PATH, sheet_name='Пациенты')
    df = df.rename(columns=COLUMN_MAP)

    for col in df.select_dtypes(include='object').columns:
        df[col] = df[col].astype('string').str.strip()

    df = df[[*COLUMN_MAP.values()]]

    conn = sqlite3.connect(DB_PATH)
    with conn:
        conn.executescript(SCHEMA_PATH.read_text(encoding='utf-8'))
        df.to_sql('patients', conn, if_exists='append', index=False)
    conn.close()

    print(f'Built SQLite DB: {DB_PATH}')
    print(f'Rows loaded: {len(df)}')


if __name__ == '__main__':
    main()
