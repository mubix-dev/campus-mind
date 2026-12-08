from fastapi import APIRouter,Depends,status
from sqlalchemy.ext.asyncio import AsyncSession
from src.controllers import assessment
from src.dependencies.is_auth import is_authenticated
from src.models.user import UserModel
from src.schemas.assessment import AssessmentCreateSchema,AssessmentOutputSchema,AssessmentListItemSchema
from src.utils.db import get_db


assessment_router = APIRouter(prefix="/assessments")

@assessment_router.post("/predict",response_model=AssessmentOutputSchema,status_code=status.HTTP_201_CREATED)
async def create(body:AssessmentCreateSchema,
                 user:UserModel = Depends(is_authenticated),
                 db:AsyncSession = Depends(get_db)):
    return await assessment.create_assessment(body,user,db)


@assessment_router.get("/list", response_model=list[AssessmentListItemSchema])
async def list_all(user: UserModel = Depends(is_authenticated), db: AsyncSession = Depends(get_db)):
    return await assessment.list_assessments(user, db)

@assessment_router.get("/{assessment_id}", response_model=AssessmentOutputSchema)
async def get_one(assessment_id: int,
                  user: UserModel = Depends(is_authenticated),
                  db: AsyncSession = Depends(get_db)):
    return await assessment.get_assessment(assessment_id, user, db)

@assessment_router.post("/{assessment_id}/analyze",response_model=AssessmentOutputSchema,status_code=status.HTTP_200_OK)
async def analyze_assessment(assessment_id:int,
                             user:UserModel=Depends(is_authenticated),
                             db:AsyncSession=Depends(get_db)
                            ):
    return await assessment.analyze_assessment(assessment_id,user,db)