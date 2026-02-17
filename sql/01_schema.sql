DROP TABLE IF EXISTS patients;

CREATE TABLE patients (
    patient_id INTEGER PRIMARY KEY AUTOINCREMENT,
    age_group TEXT,
    sex TEXT,
    work_status TEXT,
    hx_mi TEXT,
    angina_exertional TEXT,
    chf TEXT,
    hypertension TEXT,
    renal_failure TEXT,
    stroke_tia TEXT,
    coronary_stenosis_cag TEXT,
    prior_pci_cabg TEXT,
    atrial_fibrillation TEXT,
    smoking_status TEXT,
    alcohol_last_month TEXT,
    diabetes TEXT,
    copd_asthma TEXT,
    sbp_adm REAL,
    dbp_adm REAL,
    hr_adm REAL,
    spo2_adm REAL,
    symptom_chest_pain TEXT,
    symptom_dyspnea TEXT,
    symptom_weakness TEXT,
    killip_class TEXT,
    acs_type TEXT,
    bmi REAL,
    creatinine_umol_l REAL,
    egfr_ml_min_1_73 REAL,
    total_chol_mmol_l REAL,
    fasting_glucose_mmol_l REAL,
    hemoglobin_g_l REAL,
    hematocrit_pct REAL,
    leukocytes_10e9_l REAL,
    platelets_10e9_l REAL,
    inr REAL,
    lvef_pct REAL
);

CREATE INDEX idx_patients_killip ON patients(killip_class);
CREATE INDEX idx_patients_age_sex ON patients(age_group, sex);
CREATE INDEX idx_patients_acs_type ON patients(acs_type);
