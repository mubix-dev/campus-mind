from pathlib import Path
import joblib
import pandas as pd
from src.schemas.assessment import AssessmentCreateSchema

MODEL_PATH = Path(__file__).resolve().parents[3]/"training"/"Mental_Health_Model.pkl"
MODEL_VERSION = "1.0.0"   


TOP_COUNTRIES = {
    "Other", "India", "USA", "Canada", "Australia", "UK", "Germany", "Mexico", "Turkey",
    "France", "Spain", "Ireland", "Japan", "Denmark", "Switzerland", "Nepal", "Italy",
    "Russia", "Sri Lanka", "Maldives", "Bangladesh", "Pakistan", "Poland", "South Korea", "China",
}

model = None

def load_model():
    print("Model is Loading...")
    global model
    if not MODEL_PATH.exists():
        raise RuntimeError(f"Model file not found:{MODEL_PATH}")
    model = joblib.load(MODEL_PATH)
    print("Model Loaded Successfully!")

def predict_score(data:AssessmentCreateSchema) -> float:
    country = None 
    if data.country in TOP_COUNTRIES:
        country = data.country
    else:
        country = "Other"

    row = pd.DataFrame([{
        "Age":                     data.age,
        "Gender":                  data.gender,
        "Grouped_Countries":       country,
        "Academic_Level":          data.academic_level,
        "Most_Used_Platform":      data.most_used_platform,
        "Purpose_Of_Use":          data.purpose_of_use,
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