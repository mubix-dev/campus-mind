from src.utils.settings import settings
from langchain_google_genai import ChatGoogleGenerativeAI
from src.schemas.insight import Insight


llm = ChatGoogleGenerativeAI(
    model = settings.LLM_MODEL,
    api_key = settings.LLM_API_KEY,
    thinking_level = "low",   # default thinking made replies take 30 s+
    timeout = 40,             # seconds; replies often take 25-45 s. Keep it below the app's 90 s limit
    max_retries = 1,          # default was 6 retries, which looked like a hang
)

structured_llm = llm.with_structured_output(Insight)

async def generate_insight(a) -> dict | None:
    prompt = f"""
You are a supportive student wellbeing assistant. A university student scored
{a.score}/10 ({a.band}) on a mental wellbeing check-in. Their answers:

- Age {a.age}, {a.gender}, {a.academic_level}
- Social media: {a.avg_daily_usage_hours} h/day, mostly {a.most_used_platform} for {a.purpose_of_use}
- Phone unlocks: {a.daily_unlocks}/day
- Study: {a.study_hours} h/day
- Physical activity: {a.physical_activity_hours} h/day
- Sleep: {a.sleep_hours_per_night} h/night
- Stress level: {a.stress_level}

Write:
- summary: 2 short sentences explaining what is driving the score
- risk_factors: the 2-3 biggest factors, each a short phrase
- recommendations: exactly 3 small, specific actions for this week

Be kind, simple and practical.
Rules:
- Never diagnose, name a disorder or suggest medication.
- Only use the answers above; do not invent facts.
- The score is calculated only from social media hours, phone unlocks, study, physical activity, sleep and stress. Never say that age, gender, academic level, platform or purpose caused the score.
- If the band is at_risk, the first recommendation must be to contact the campus counselling service or a helpline.
"""
    try:
        result = await structured_llm.ainvoke(prompt)
        return result.model_dump()
    except Exception as e:
        print("Insight failed:", e)
        return None


def fallback_insight(a) -> dict:
    recs = [
        "Aim for 7-8 hours of sleep each night this week.",
        "Take a short walk or break away from your phone every day.",
        "Talk to a friend or family member about how you're feeling.",
    ]
    if a.band == "at_risk":
        recs[0] = "Please contact your campus counselling service or a helpline this week."
    return {
        "summary": f"Your score is {a.score}/10 ({a.band}). A personalised insight isn't available right now, please try again later.",
        "risk_factors": [],
        "recommendations": recs,
    }