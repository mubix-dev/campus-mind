from pydantic import BaseModel

class Insight(BaseModel):
    summary :str
    risk_factors:list[str]
    recommendations:list[str]
