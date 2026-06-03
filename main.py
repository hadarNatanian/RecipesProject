from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
import uvicorn
import db
from classes import RecipeCreate
from google import genai  # הגרסה המעודכנת ביותר
import config

app = FastAPI()
# הגדרת CORS - חיוני כדי שהדפדפן לא יחסום את הבקשות
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# אתחול הלקוח של Gemini - הגדרה אחת גלובלית
client = genai.Client(api_key=config.GEMINI_API_KEY)

# ===========================
# נקודת קצה לשיחה עם Gemini
# ===========================
@app.get("/chat")
def chat(user_question: str = Query(...)):
    try:
        # שליפת מתכונים לצורך הקשר
        all_recipes = db.get_all_recipes()
        recipe_context = "המתכונים באתר: " + ", ".join([r.get('Title', 'מתכון') for r in all_recipes])

        response = client.models.generate_content(
            model="gemini-2.5-flash",
            contents=(
                f"ענה בעברית כעוזר אפייה מקצועי.\n"
                f"{recipe_context}\n"
                f"שאלה: {user_question}"
            )
        )

        if response.text:
            return {"answer": response.text}
        return {"answer": "לא הצלחתי לגבש תשובה."}

    except Exception as e:
        print(f"ERROR: {e}")
        return {"answer": f"שגיאה טכנית: {str(e)}"}

@app.get("/all_recipes")
def all_recipes():
    try:
        data = db.get_all_recipes()
        return data
    except Exception as e:
        print(f"Error: {e}")
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/all_ingredients")
def all_ingredients():
    try:
        data = db.get_all_ingredients()
        return data
    except Exception as e:
        print(f"Error: {e}")
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/all_categories")
def all_categories():
    try:
        data = db.get_all_categories()
        return data
    except Exception as e:
        print(f"Error: {e}")
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/all_recipe_items")
def all_recipe_all_items():
    try:
        data=db.get_all_recipe_all_items()
        return data
    except Exception as e:
        print(f"Error: {e}")
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/all_recipe_not_items")
def all_recipe_not_items():
    try:
        data=db.get_all_recipe_not_items()
        return data
    except Exception as e:
        print(f"Error: {e}")
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/recipe_by_id/{recipe_id}")
def recipe_by_id(recipe_id:int):
        data = db.get_recipe_by_id(recipe_id)
        if not data:
              raise HTTPException(status_code=404, detail="recipe not found")
        return data
@app.get("/recipes_by_category/{category_id}")
def recipes_by_category(category_id:int):
      data = db.get_recipes_by_category(category_id)
      if not data:
        raise HTTPException(status_code=404, detail="category not found")
      return data

@app.post("/recipe")
def create_recipe(recipe: RecipeCreate):
    try:
        recipe_id = db.add_recipe(recipe.dict())
        return {"message": "Recipe created", "recipe_id": recipe_id}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
@app.delete("/recipe/{recipe_id}")
def delete_recipe(recipe_id: int):
    try:
        db.remove_recipe(recipe_id)
        return {"message": "Recipe deleted"}
    except ValueError:
        raise HTTPException(status_code=404, detail="Recipe not found")
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
@app.put("/recipe/{recipe_id}")
def update_recipe(recipe_id: int, recipe: RecipeCreate):
    try:
        db.update_recipe(recipe_id, recipe.dict())
        return {"message": "Recipe updated"}
    except ValueError:
        raise HTTPException(status_code=404, detail="Recipe not found")

if __name__ == '__main__':
    uvicorn.run(app,host='127.0.0.1', port=8000)