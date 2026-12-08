from fastapi import status,HTTPException
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from src.models.assessment import AssessmentModel
from src.models.user import UserModel
from src.schemas.assessment import AssessmentCreateSchema
from src.services.predictor import predict_score,get_band
from src.services.insight import generate_insight,fallback_insight

async def create_assessment(body:AssessmentCreateSchema,user:UserModel,db:AsyncSession):
    score = predict_score(body)
    row = AssessmentModel(
        user_id=user.id,
        age=body.age,
        gender=body.gender,
        country=body.country,
        academic_level=body.academic_level,
        most_used_platform=body.most_used_platform,
        purpose_of_use=body.purpose_of_use,
        avg_daily_usage_hours=body.avg_daily_usage_hours,
        daily_unlocks=body.daily_unlocks,
        study_hours=body.study_hours,
        physical_activity_hours=body.physical_activity_hours,
        sleep_hours_per_night=body.sleep_hours_per_night,
        stress_level=body.stress_level,
        score=score,
        band=get_band(score,body),
    )

    db.add(row)
    await db.commit()
    await db.refresh(row)
    return row

async def list_assessments(user:UserModel,db:AsyncSession):
    result = await db.execute(
        select(AssessmentModel)
        .where(AssessmentModel.user_id == user.id)
        .order_by(AssessmentModel.created_at.desc())
    )

    return result.scalars().all()

async def get_assessment(assessment_id:int,user:UserModel,db:AsyncSession):
    row = await db.get(AssessmentModel,assessment_id)
    if not row or row.user_id != user.id:
        raise HTTPException(status.HTTP_404_NOT_FOUND,"Assessment not found!")
    return row


async def analyze_assessment(assessment_id:int,user:UserModel,db:AsyncSession):
    result = await db.execute(
        select(AssessmentModel)
        .where(AssessmentModel.user_id == user.id)
        .where(AssessmentModel.id == assessment_id)
    )

    assessment = result.scalar_one_or_none()

    if not assessment:
        raise HTTPException(status_code=404, detail="Assessment not found")

    if assessment.insight:
        return assessment

    # End the read transaction so the DB connection isn't held open while we
    # wait for the LLM (Neon closes idle connections → "connection is closed").
    await db.commit()

    insight = await generate_insight(assessment)

    if insight is None:
        assessment.insight = fallback_insight(assessment)   # returned, but not committed → not saved
        return assessment

    assessment.insight = insight
    await db.commit()
    await db.refresh(assessment)

    return assessment
