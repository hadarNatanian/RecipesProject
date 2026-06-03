import pyodbc
import config

# מחרוזת החיבור לSQL
conn_str = f'DRIVER={{ODBC Driver 17 for SQL Server}};SERVER={config.DB_SERVER};DATABASE={config.DB_NAME};Trusted_Connection=yes;'
#מחבר את זה בפועל
def get_connection():
    return pyodbc.connect(conn_str)

#הרצת שאילתות
def rows_to_dict(cursor):
    columns = [column[0] for column in cursor.description]
    return [dict(zip(columns, row)) for row in cursor.fetchall()]
#קבלת כל המתכונים
def get_all_recipes():
    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT * FROM Recipes")
    rows = rows_to_dict(cursor)
    conn.close()
    return rows
#קבלת כל החומרים
def get_all_ingredients():
    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute("select * from Ingredients")
    rows=rows_to_dict(cursor)
    conn.close()
    return rows
#קבלת כל הקטגוריות
def get_all_categories():
    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT * FROM Categories")
    rows=rows_to_dict(cursor)
    conn.close()
    return rows
#קישור המתכון למוצרים
def get_all_recipe_ingredients():
    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute("select * from RecipeIngredients")
    rows=rows_to_dict(cursor)
    conn.close()
    return rows
#החזרת כל המתכון עם כל הפרטים שלו
def get_all_recipe_all_items():
    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute("""
        SELECT r.recipe_id, r.name AS RecipeName, c.category_name AS Category,
               r.description, r.prep_time,
               i.ingredient_name, ri.amount, ri.unit
        FROM Recipes r
        LEFT JOIN Categories c ON r.category_id = c.category_id
        LEFT JOIN RecipeIngredients ri ON r.recipe_id = ri.recipe_id
        LEFT JOIN Ingredients i ON i.ingredient_id = ri.ingredient_id
        ORDER BY r.recipe_id
    """)
    recipes = {}
    for row in cursor.fetchall():
        recipe_id, name, category_name, description, prep_time, ingredient_name, amount, unit = row
        if recipe_id not in recipes:
            recipes[recipe_id] = {
                "recipe_id": recipe_id,
                "name": name,
                "category": category_name,
                "description": description,
                "prep_time": prep_time,
                "ingredients": []
            }
        if ingredient_name:
            recipes[recipe_id]["ingredients"].append({
                "name": ingredient_name,
                "amount": float(amount),
                "unit": unit
            })
    conn.close()
    return list(recipes.values())
#החזרת המתכון בלי המוצרים שלו
def get_all_recipe_not_items():
    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute("""
        SELECT r.recipe_id, r.name AS RecipeName, c.category_name AS Category,
        r.description, r.prep_time
        FROM Recipes r
        LEFT JOIN Categories c ON r.category_id = c.category_id
        ORDER BY r.recipe_id;
        """)
    recipes = {}
    for row in cursor.fetchall():
        recipe_id, name, category_name, description, prep_time= row
        if recipe_id not in recipes:
            recipes[recipe_id] = {
                "recipe_id": recipe_id,
                "name": name,
                "category": category_name,
                "description": description,
                "prep_time": prep_time,
            }
    conn.close()
    return list(recipes.values())
#החזרת מתכון לפי ID
def get_recipe_by_id(recipe_id:int):
    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute("""
       SELECT r.recipe_id, r.name AS RecipeName, c.category_name AS Category,
       r.description, r.prep_time,
       i.ingredient_name, ri.amount, ri.unit
       FROM Recipes r
       LEFT JOIN Categories c ON r.category_id = c.category_id
       LEFT JOIN RecipeIngredients ri ON r.recipe_id = ri.recipe_id
       LEFT JOIN Ingredients i ON i.ingredient_id = ri.ingredient_id
       WHERE r.recipe_id = ?
        """,recipe_id)
    recipes = {}
    for row in cursor.fetchall():
        recipe_id, name, category_name, description, prep_time, ingredient_name, amount, unit = row
        if recipe_id not in recipes:
            recipes[recipe_id] = {
                "recipe_id": recipe_id,
                "name": name,
                "category": category_name,
                "description": description,
                "prep_time": prep_time,
                "ingredients": []
            }
        if ingredient_name:
            recipes[recipe_id]["ingredients"].append({
                "name": ingredient_name,
                "amount": float(amount),
                "unit": unit
            })
    conn.close()
    return list(recipes.values())
#החזרת מתכונים לפי קטגוריה
def get_recipes_by_category(category_id:int):
    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute("""
    SELECT r.recipe_id, r.name AS RecipeName, c.category_name AS Category, r.prep_time
    FROM Recipes r
    JOIN Categories c ON r.category_id = c.category_id
    WHERE c.category_id =?;
    """,category_id)
    recipes = {}
    for row in cursor.fetchall():
        recipe_id, name, category_name, prep_time = row
        if recipe_id not in recipes:
            recipes[recipe_id] = {
                "recipe_id": recipe_id,
                "name": name,
                "category": category_name,
                "prep_time": prep_time,
            }
    conn.close()
    return list(recipes.values())
#החזרת מתכונים לפי קטגוריה כולל מוצרים
def get_recipes_by_category_and_items(category_id:int):
    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute("""SELECT r.recipe_id, r.name AS RecipeName, c.category_name AS Category,
       r.description, r.prep_time,
       i.ingredient_name, ri.amount, ri.unit
       FROM Recipes r
       JOIN Categories c ON r.category_id = c.category_id
       LEFT JOIN RecipeIngredients ri ON r.recipe_id = ri.recipe_id
       LEFT JOIN Ingredients i ON i.ingredient_id = ri.ingredient_id
       WHERE c.category_id =?
       ORDER BY r.recipe_id;""",category_id)
    recipes = {}
    for row in cursor.fetchall():
        recipe_id, name, category_name, description, prep_time, ingredient_name, amount, unit = row
        if recipe_id not in recipes:
            recipes[recipe_id] = {
                "recipe_id": recipe_id,
                "name": name,
                "category": category_name,
                "description": description,
                "prep_time": prep_time,
                "ingredients": []
            }
        if ingredient_name:
            recipes[recipe_id]["ingredients"].append({
                "name": ingredient_name,
                "amount": float(amount),
                "unit": unit
            })
    conn.close()
    return list(recipes.values())
#הוספת מתכון כולל כל הפרטים שלו
def add_recipe(recipe:dict):
    conn = get_connection()
    cursor = conn.cursor()
    try:
        # הוספת מתכון
        cursor.execute("""
               INSERT INTO Recipes (name, category_id, description, prep_time)
               OUTPUT INSERTED.recipe_id
               VALUES (?, ?, ?, ?)
           """, (
            recipe["name"],
            recipe["category_id"],
            recipe["description"],
            recipe["prep_time"]
        ))

        recipe_id = cursor.fetchone()[0]

        # הוספת חומרים
        for ing in recipe["ingredients"]:
            cursor.execute("""
                   INSERT INTO RecipeIngredients (recipe_id, ingredient_id, amount, unit)
                   VALUES (?, ?, ?, ?)
               """, (
                recipe_id,
                ing["ingredient_id"],
                ing["amount"],
                ing["unit"]
            ))

        conn.commit()
        return recipe_id

    except Exception as e:
        conn.rollback()
        raise e
    finally:
        conn.close()

def update_recipe(recipe_id: int, recipe: dict):
    conn = get_connection()
    cursor = conn.cursor()

    try:
        # עדכון פרטי המתכון
        cursor.execute("""
            UPDATE Recipes
            SET 
                name = ?,
                description = ?,
                prep_time = ?,
                category_id = ?
            WHERE recipe_id = ?
        """, (
            recipe["name"],
            recipe["description"],
            recipe["prep_time"],
            recipe["category_id"],
            recipe_id
        ))

        if cursor.rowcount == 0:
            raise ValueError("Recipe not found")

        # מחיקת חומרים קיימים
        cursor.execute("""
            DELETE FROM RecipeIngredients
            WHERE recipe_id = ?
        """, (recipe_id,))

        # הוספת חומרים חדשים
        for ing in recipe["ingredients"]:
            cursor.execute("""
                INSERT INTO RecipeIngredients
                    (recipe_id, ingredient_id, amount, unit)
                VALUES (?, ?, ?, ?)
            """, (
                recipe_id,
                ing["ingredient_id"],
                ing["amount"],
                ing["unit"]
            ))

        conn.commit()
        return True

    except Exception as e:
        conn.rollback()
        raise e

    finally:
        conn.close()

#מחיקת מתכון
def remove_recipe(recipe_id: int):
    conn = get_connection()
    cursor = conn.cursor()
    try:
        # מחיקת חומרים של המתכון
        cursor.execute(
            "DELETE FROM RecipeIngredients WHERE recipe_id = ?",
            (recipe_id,)
        )
        # מחיקת המתכון
        cursor.execute(
            "DELETE FROM Recipes WHERE recipe_id = ?",
            (recipe_id,)
        )
        if cursor.rowcount == 0:
            raise ValueError("Recipe not found")
        conn.commit()
        return True
    except Exception as e:
        conn.rollback()
        raise e
    finally:
        conn.close()

