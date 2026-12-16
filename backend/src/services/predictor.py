from pathlib import Path
import joblib
import pandas as pd
from src.schemas.assessment import AssessmentCreateSchema

MODEL_PATH = Path(__file__).resolve().parents[2]/"ml"/"Mental_Health_Model.pkl"
MODEL_VERSION = "1.1.0"


model = None

def load_model():
    print("Model is Loading...")
    global model
    if not MODEL_PATH.exists():
        raise RuntimeError(f"Model file not found:{MODEL_PATH}")
    model = joblib.load(MODEL_PATH)
    print("Model Loaded Successfully!")

def predict_score(data:AssessmentCreateSchema) -> float:
    # The model uses only the student's 6 habits (see the end of training/training.ipynb)
    row = pd.DataFrame([{
        "Avg_Daily_Usage_Hours":   data.avg_daily_usage_hours,
        "Daily_Unlocks":           data.daily_unlocks,
        "Study_Hours":             data.study_hours,
        "Physical_Activity_Hours": data.physical_activity_hours,
        "Sleep_Hours_Per_Night":   data.sleep_hours_per_night,
        "Stress_Level":            data.stress_level,
    }])

    score = float(model.predict(row)[0])
    score = max(1.0, min(10.0, score))
    return round(score, 1)

def get_band(score: float, data: AssessmentCreateSchema) -> str:
    red_flag = (
        data.stress_level == "Very High"
        and (data.sleep_hours_per_night < 5 or data.avg_daily_usage_hours >= 8)
    )
    if score < 5.0 or red_flag:
        return "at_risk"
    if score >= 7.0:
        return "good"
    return "moderate"