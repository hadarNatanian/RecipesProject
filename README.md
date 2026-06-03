# 🍰 Recipes API — RecipesProject

פרויקט Python המממש שרת REST API מלא לניהול מתכונים, עם חיבור למסד נתונים SQL Server ואינטגרציה עם Gemini AI.

---

## 🎯 מטרת הפרויקט

הפרויקט נבנה כדי להתעמק בבניית שרת מצד ה-Backend:
- עיצוב ומימוש REST API מלא עם FastAPI
- עבודה עם SQL Server דרך Python (pyodbc)
- חיבור ל-AI חיצוני (Gemini API)
- ניהול מודלים עם Pydantic
- עקרונות CRUD מלאים

הקליינט (HTML/CSS/JS) נוסף לצורכי תצוגה בלבד ואינו הליבה של הפרויקט.

---

## 🛠️ טכנולוגיות

| שכבה | טכנולוגיה |
|------|-----------|
| שרת | FastAPI + Uvicorn |
| מסד נתונים | SQL Server (pyodbc) |
| מודלים | Pydantic |
| AI | Google Gemini API (`google-genai`) |
| קליינט | HTML / CSS / Vanilla JS |

---

## 📁 מבנה הפרויקט

```
RecipesProject/
├── main.py                # השרת — כל ה-endpoints
├── db.py                  # שכבת הגישה למסד הנתונים
├── classes.py             # מודלי Pydantic לקלט
├── SQLQuery1.sql          # סכמת הטבלאות ונתוני דוגמה
├── RecipesProjectClient/  # קליינט לתצוגה בלבד
│   ├── index.html
│   ├── index.css
│   └── index.js
├── .env                   
└── .gitignore
```

---

## 🔌 ה-API — Endpoints

### מתכונים
| Method | Endpoint | תיאור |
|--------|----------|-------|
| GET | `/all_recipes` | כל המתכונים (ללא מצרכים) |
| GET | `/all_recipe_not_items` | כל המתכונים ללא מצרכים + קטגוריה |
| GET | `/all_recipe_items` | כל המתכונים כולל מצרכים |
| GET | `/recipe_by_id/{id}` | מתכון בודד לפי ID |
| GET | `/recipes_by_category/{id}` | מתכונים לפי קטגוריה |
| POST | `/recipe` | הוספת מתכון חדש |
| PUT | `/recipe/{id}` | עדכון מתכון קיים |
| DELETE | `/recipe/{id}` | מחיקת מתכון |

### כללי
| Method | Endpoint | תיאור |
|--------|----------|-------|
| GET | `/all_categories` | כל הקטגוריות |
| GET | `/all_ingredients` | כל המצרכים |
| GET | `/chat?user_question=...` | שיחה עם Gemini AI בנושא אפייה |

---

## 🗄️ מסד הנתונים

מסד הנתונים כולל 4 טבלאות:

- **Categories** — קטגוריות מתכונים
- **Recipes** — המתכונים עם שם, תיאור, זמן הכנה וקטגוריה
- **Ingredients** — רשימת מצרכים אפשריים
- **RecipeIngredients** — טבלת קשר רבים-לרבים בין מתכונים למצרכים, עם כמות ויחידת מידה

הסכמה המלאה + נתוני דוגמה נמצאים בקובץ `SQLQuery1.sql`.

---

