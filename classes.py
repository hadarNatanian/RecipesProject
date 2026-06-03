from pydantic import BaseModel
from typing import List

class IngredientInput(BaseModel):
    ingredient_id: int
    amount: float
    unit: str

class RecipeCreate(BaseModel):
    name: str
    category_id: int
    description: str
    prep_time: int
    ingredients: List[IngredientInput]
