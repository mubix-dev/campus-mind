from collections import defaultdict
from datetime import date, datetime, timedelta
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from src.models.daily_log import DailyLogModel
from src.models.user import UserModel
from src.services.predictor import MODEL_VERSION

MIN_USERS = 5
HABIT_FIELDS = {
    "social_hours":   "avg_daily_usage_hours",
    "unlocks":        "daily_unlocks",
    "sleep_hours":    "sleep_hours_per_night",
    "study_hours":    "study_hours",
    "activity_hours": "physical_activity_hours",
}


def average(values):
    return round(sum(values) / len(values), 1) if values else None


def percent(part, whole):
    return round(100 * part / whole) if whole else None


def age_group(age):
    if age is None:
        return "Not set"
    if age <= 18:
        return "16-18"
    if age <= 21:
        return "19-21"
    if age <= 24:
        return "22-24"
    return "25-30"


async def get_stats(db: AsyncSession):
    today = date.today()
    week_ago = datetime.now() - timedelta(days=7)

    users = (await db.execute(select(UserModel).where(UserModel.role == "student").where(UserModel.is_verified))).scalars().all()
    student_ids = {user.id for user in users}
    logs = (await db.execute(
        select(DailyLogModel).where(DailyLogModel.date > today - timedelta(days=30))
    )).scalars().all()
    logs = [log for log in logs if log.user_id in student_ids]

    active_week = {log.user_id for log in logs if log.date > today - timedelta(days=7)}
    older_users = [user for user in users if user.created_at and user.created_at <= week_ago]
    last_14_days = [today - timedelta(days=i) for i in range(13, -1, -1)]

    return {
        "users": {
            "total": len(users),
            "new_this_week": sum(1 for user in users if user.created_at and user.created_at > week_ago),
            "active_today": len({log.user_id for log in logs if log.date == today}),
            "active_week": len(active_week),
        },
        "use": {
            "checkins_per_day": [
                {"date": day.isoformat(), "count": sum(1 for log in logs if log.date == day)} for day in last_14_days
            ],
            "estimated_percent": percent(sum(1 for log in logs if log.estimated), len(logs)),
            "still_active_percent": percent(sum(1 for user in older_users if user.id in active_week), len(older_users)),
        },
        "health": health_stats(logs, last_14_days),
        "groups": {
            "age": group_stats(users, logs, lambda user: age_group(user.age)),
            "gender": group_stats(users, logs, lambda user: user.gender or "Not set"),
            "country": group_stats(users, logs, lambda user: user.country or "Not set"),
        },
        "system": {
            "ai_texts": sum(1 for log in logs if log.coach and log.coach.get("ai")),
            "ready_texts": sum(1 for log in logs if log.coach and not log.coach.get("ai")),
            "model_version": MODEL_VERSION,
        },
    }


def health_stats(logs, days):
    if len({log.user_id for log in logs}) < MIN_USERS:
        return None

    score_per_day = []
    for day in days:
        day_logs = [log for log in logs if log.date == day]
        if len({log.user_id for log in day_logs}) >= MIN_USERS:
            score_per_day.append({"date": day.isoformat(), "average": average([log.score for log in day_logs])})

    return {
        "average_score": average([log.score for log in logs]),
        "score_per_day": score_per_day,
        "bands": {band: percent(sum(1 for log in logs if log.band == band), len(logs))
                  for band in ["good", "moderate", "at_risk"]},
        "habits": {name: average([getattr(log, field) for log in logs]) for name, field in HABIT_FIELDS.items()},
    }


def group_stats(users, logs, group_of):
    members = defaultdict(set)
    for user in users:
        members[group_of(user)].add(user.id)

    groups = []
    for name, ids in sorted(members.items()):
        group_logs = [log for log in logs if log.user_id in ids]
        enough = len(ids) >= MIN_USERS
        enough_data = len({log.user_id for log in group_logs}) >= MIN_USERS
        groups.append({
            "name": name,
            "users": len(ids) if enough else None,
            "average_score": average([log.score for log in group_logs]) if enough_data else None,
        })
    return groups
