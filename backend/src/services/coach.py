from datetime import timedelta
from types import SimpleNamespace
from pydantic import BaseModel
from langchain_google_genai import ChatGoogleGenerativeAI
from src.services.predictor import predict_score
from src.utils.settings import settings


HABITS = {
    "social_hours":   ("avg_daily_usage_hours",   True),
    "unlocks":        ("daily_unlocks",           True),
    "sleep_hours":    ("sleep_hours_per_night",   False),
    "study_hours":    ("study_hours",             False),
    "activity_hours": ("physical_activity_hours", False),
}

MISSIONS = {
    "social_hours":   "Keep social media under {goal:g} h tomorrow.",
    "unlocks":        "Unlock your phone fewer than {goal:g} times tomorrow.",
    "sleep_hours":    "Sleep at least {goal:g} h tonight.",
    "study_hours":    "Study for {goal:g} h tomorrow.",
    "activity_hours": "Be active for {goal:g} h tomorrow. A walk counts.",
}

ALL_DONE = "You met all your goals today. Keep the same habits tomorrow."


class CoachText(BaseModel):
    mission: str
    message: str


llm = ChatGoogleGenerativeAI(
    model = settings.LLM_MODEL,
    api_key = settings.LLM_API_KEY,
    thinking_level = "low",
    timeout = 40,
    max_retries = 1,
).with_structured_output(CoachText)


def is_met(log, key: str, goal: float) -> bool:
    field, at_most = HABITS[key]
    value = getattr(log, field)
    return value <= goal if at_most else value >= goal


def choose_mission(log, goals: dict) -> str | None:
    best, best_gain = None, -0.05
    for key, (field, _) in HABITS.items():
        if is_met(log, key, goals[key]):
            continue
        changed = SimpleNamespace(**{f: getattr(log, f) for f, _ in HABITS.values()}, stress_level=log.stress_level)
        setattr(changed, field, goals[key])
        gain = predict_score(changed) - log.score
        if gain > best_gain:
            best, best_gain = key, gain
    return best


async def build_coach(log, recent: list, goals: dict) -> dict:
    key = choose_mission(log, goals)
    mission = MISSIONS[key].format(goal=goals[key]) if key else ALL_DONE

    yesterday = recent[0] if recent and recent[0].date == log.date - timedelta(days=1) else None
    done = None
    if yesterday and yesterday.coach and yesterday.coach.get("mission_key"):
        done = is_met(log, yesterday.coach["mission_key"], goals[yesterday.coach["mission_key"]])

    scores = [log.score] + [day.score for day in recent]
    average = round(sum(scores) / len(scores), 1)

    message = f"Your average over the last {len(scores)} days is {average} / 10."
    if len(scores) == 1:
        message = "This is your first day. Check in tomorrow to start your trend."
    if done is True:
        message = "You completed yesterday's mission, well done! " + message
    if done is False:
        message = "Yesterday's mission is still open, so give it another try. " + message
    if log.band == "at_risk":
        message += " If things feel heavy, talking to someone you trust can help."

    text = await write_text(log, scores, mission, done)
    return {
        "mission_key": key,
        "mission": text.mission if text else mission,
        "message": text.message if text else message,
        "previous_done": done,
        "ai": text is not None,
    }


async def write_text(log, scores: list, mission: str, done: bool | None) -> CoachText | None:
    prompt = f"""
You are a friendly wellbeing coach in a student app. Today the student scored {log.score}/10 ({log.band}).
Today: social media {log.avg_daily_usage_hours} h, {log.daily_unlocks} phone unlocks, sleep {log.sleep_hours_per_night} h,
study {log.study_hours} h, physical activity {log.physical_activity_hours} h, stress {log.stress_level}.
Scores of the last days, newest first: {scores}.
Yesterday's mission done: {"yes" if done else "no" if done is False else "there was no mission"}.
Tomorrow's mission, chosen by the app: "{mission}"

Write:
- mission: the same mission in a warm, simple way. One sentence, at most 20 words. Keep the same habit and number.
- message: two short sentences about how the last days are going. Mention yesterday's mission if there was one.

Rules:
- Never diagnose, name a disorder or suggest medication.
- Say habits are "linked with" the score, never that they cause it.
- Use only the facts above.
- If the band is at_risk, be gentle and suggest talking to someone they trust or the campus counselling service.
"""
    try:
        return await llm.ainvoke(prompt)
    except Exception as e:
        print("Coach failed:", e)
        return None
