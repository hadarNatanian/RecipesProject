CREATE DATABASE HadarRecipes

--יצירת טבלת קטגוריות
CREATE TABLE Categories (
    category_id INT PRIMARY KEY IDENTITY(1,1),
    category_name NVARCHAR(50) NOT NULL
);

--יצירת טבלת מתכונים
CREATE TABLE Recipes (
    recipe_id INT PRIMARY KEY IDENTITY(1,1),
    name NVARCHAR(100) NOT NULL,
	category_id INT,
    CONSTRAINT FK_Recipe_Category FOREIGN KEY (category_id) REFERENCES Categories(category_id),
    description NVARCHAR(MAX),
    prep_time INT -- זמן הכנה בדקות   
);

--יצירת טבלת חומרי גלם (רשימה של כל המצרכים האפשריים)
CREATE TABLE Ingredients (
    ingredient_id INT PRIMARY KEY IDENTITY(1,1),
    ingredient_name NVARCHAR(100) NOT NULL UNIQUE
);

--טבלת קשר: מחברת בין מתכון למצרכים שלו ומוסיפה כמות ויחידת מידה
CREATE TABLE RecipeIngredients (
    recipe_id INT,
    ingredient_id INT,
    amount DECIMAL(10, 2), -- כמות (למשל 1.5)
    unit NVARCHAR(50),      -- יחידת מידה (כף, כוס, גרם)
    PRIMARY KEY (recipe_id, ingredient_id),
    CONSTRAINT FK_RI_Recipe FOREIGN KEY (recipe_id) REFERENCES Recipes(recipe_id),
    CONSTRAINT FK_RI_Ingredient FOREIGN KEY (ingredient_id) REFERENCES Ingredients(ingredient_id)
);


-- 3. הכנסת קטגוריות (יווצרו IDs: 1, 2, 3)
INSERT INTO Categories (category_name) VALUES (N'עוגות');      -- 1
INSERT INTO Categories (category_name) VALUES (N'פטיפורים');   -- 2
INSERT INTO Categories (category_name) VALUES (N'קינוחים');    -- 3

-- 4. הכנסת חומרי גלם (יווצרו IDs: 1-7)
INSERT INTO Ingredients (ingredient_name) VALUES (N'קמח');            -- 1
INSERT INTO Ingredients (ingredient_name) VALUES (N'סוכר');           -- 2
INSERT INTO Ingredients (ingredient_name) VALUES (N'שוקולד מריר');     -- 3
INSERT INTO Ingredients (ingredient_name) VALUES (N'שמנת מתוקה');       -- 4
INSERT INTO Ingredients (ingredient_name) VALUES (N'חמאה');           -- 5
INSERT INTO Ingredients (ingredient_name) VALUES (N'ביצים');          -- 6
INSERT INTO Ingredients (ingredient_name) VALUES (N'מחית נוגט');       -- 7

-- 5. הכנסת מתכונים (יווצרו IDs: 1, 2, 3)
INSERT INTO Recipes (name, category_id, description, prep_time) 
VALUES (N'עוגת שוקולד חמה', 1, N'עוגה עשירה ושוקולדית', 45); -- מקבל ID 1

INSERT INTO Recipes (name, category_id, description, prep_time) 
VALUES (N'פטיפור שוקולד נוגט', 2, N'פטיפורים יוקרתיים', 90); -- מקבל ID 2

INSERT INTO Recipes (name, category_id, description, prep_time) 
VALUES (N'מוס שוקולד אוורירי', 3, N'קינוח בכוסות אישיות', 30); -- מקבל ID 3

-- 6. עכשיו החיבור (כאן הייתה השגיאה - עכשיו ה-IDs קיימים בוודאות)

-- לעוגה (ID 1)
INSERT INTO RecipeIngredients (recipe_id, ingredient_id, amount, unit) VALUES (1, 1, 1, N'כוס');
INSERT INTO RecipeIngredients (recipe_id, ingredient_id, amount, unit) VALUES (1, 3, 200, N'גרם');

-- לפטיפור (ID 2)
INSERT INTO RecipeIngredients (recipe_id, ingredient_id, amount, unit) VALUES (2, 7, 100, N'גרם');
INSERT INTO RecipeIngredients (recipe_id, ingredient_id, amount, unit) VALUES (2, 5, 50, N'גרם');

-- למוס (ID 3)
INSERT INTO RecipeIngredients (recipe_id, ingredient_id, amount, unit) VALUES (3, 4, 250, N'מ"ל');
INSERT INTO RecipeIngredients (recipe_id, ingredient_id, amount, unit) VALUES (3, 3, 100, N'גרם');

select * from Ingredients
select * from Categories
select * from RecipeIngredients
select * from Recipes

--החזרת כל המתכון עם כל הפרטים שלו
SELECT r.recipe_id, r.name AS RecipeName, c.category_name AS Category,
       r.description, r.prep_time,
       i.ingredient_name, ri.amount, ri.unit
FROM Recipes r
LEFT JOIN Categories c ON r.category_id = c.category_id
LEFT JOIN RecipeIngredients ri ON r.recipe_id = ri.recipe_id
LEFT JOIN Ingredients i ON i.ingredient_id = ri.ingredient_id
ORDER BY r.recipe_id;


--החזרת המתכון בלי המוצרים שלו
SELECT r.recipe_id, r.name AS RecipeName, c.category_name AS Category,
       r.description, r.prep_time
FROM Recipes r
LEFT JOIN Categories c ON r.category_id = c.category_id
ORDER BY r.recipe_id;

--החזרת מתכון לפי ID
SELECT r.recipe_id, r.name AS RecipeName, c.category_name AS Category,
       r.description, r.prep_time,
       i.ingredient_name, ri.amount, ri.unit
FROM Recipes r
LEFT JOIN Categories c ON r.category_id = c.category_id
LEFT JOIN RecipeIngredients ri ON r.recipe_id = ri.recipe_id
LEFT JOIN Ingredients i ON i.ingredient_id = ri.ingredient_id
WHERE r.recipe_id = 1;

-- החזרת מתכונים לפי קטגוריה 
SELECT r.recipe_id, r.name AS RecipeName, c.category_name AS Category, r.prep_time
FROM Recipes r
JOIN Categories c ON r.category_id = c.category_id
WHERE c.category_id = 1;

--החזרת מתכונים לפי קטגוריה כולל מוצרים  
SELECT r.recipe_id, r.name AS RecipeName, c.category_name AS Category,
       r.description, r.prep_time,
       i.ingredient_name, ri.amount, ri.unit
FROM Recipes r
JOIN Categories c ON r.category_id = c.category_id
LEFT JOIN RecipeIngredients ri ON r.recipe_id = ri.recipe_id
LEFT JOIN Ingredients i ON i.ingredient_id = ri.ingredient_id
WHERE c.category_id = 1
ORDER BY r.recipe_id;

--עדכון מתכון
BEGIN TRANSACTION;

UPDATE Recipes
SET 
    name = N'עוגת שוקולד משודרגת',
    description = N'עוגה שוקולדית עשירה עם מרקם רך במיוחד',
    prep_time = 55,
    category_id = 1
WHERE recipe_id = 1;

DELETE FROM RecipeIngredients
WHERE recipe_id = 1;

INSERT INTO RecipeIngredients (recipe_id, ingredient_id, amount, unit)
VALUES 
    (1, 1, 1.5, N'כוס'),
    (1, 2, 1, N'כוס'),
    (1, 3, 250, N'גרם'),
    (1, 6, 3, N'ביצים');

COMMIT;


-- 1. ניקוי טבלאות ואיפוס מונים
DELETE FROM RecipeIngredients;
DELETE FROM Recipes;
DELETE FROM Categories;
DELETE FROM Ingredients;

DBCC CHECKIDENT ('Recipes', RESEED, 0);
DBCC CHECKIDENT ('Categories', RESEED, 0);
DBCC CHECKIDENT ('Ingredients', RESEED, 0);

-- 2. הכנסת קטגוריות
INSERT INTO Categories (category_name) VALUES 
('עוגות'), ('פטיפורים'), ('קינוחי כוסות'), ('עוגיות'), ('מאפי שמרים'), ('מלוחים');

-- 3. הכנסת מצרכים (רשימה מורחבת)
INSERT INTO Ingredients (ingredient_name) VALUES 
('קמח'), ('סוכר'), ('שוקולד מריר'), ('שמנת מתוקה'), ('חמאה'), ('ביצים'), 
('מחית נוגט'), ('אבקת אפייה'), ('תמצית וניל'), ('מלח'), ('שוקולד לבן'), 
('חלב'), ('קקאו'), ('אגוזי לוז'), ('גבינת שמנת'), ('ביסקוויטים'), 
('ריבת חלב'), ('שמרים יבשים'), ('שוקולד צ''יפס'), ('פיסטוק'), ('פרי חתוך'), 
('שקדים טחונים'), ('קינמון'), ('דבש');

-- 4. הכנסת 21 מתכונים מגוונים
INSERT INTO Recipes (name, category_id, description, prep_time) VALUES 
-- עוגות (קטגוריה 1)
('עוגת שוקולד קלאסית', 1, 'עוגת יום הולדת נימוחה עם ציפוי גנאש', 50),
('עוגת גבינה פירורים', 1, 'עוגת גבינה קרה עם שכבת פירורי חמאה', 60),
('עוגת בננה ושוקולד', 1, 'עוגה בחושה עסיסית ומהירה להכנה', 40),
('עוגת תפוחים חמה', 1, 'עוגת תפוחים ביתית עם קינמון ושקדים', 55),

-- פטיפורים (קטגוריה 2)
('פטיפור נוגט ושוקולד', 2, 'שכבות של נוגט פריך ושוקולד מריר', 120),
('כדורי טראפלס וניל', 2, 'כדורי שוקולד לבן ווניל בציפוי קוקוס', 80),
('מיני טארטלט פירות', 2, 'בצק פריך עם קרם פטיסייר ופירות טריים', 100),
('פטיפור פיסטוק', 2, 'קוביות פיסטוק עשירות בציפוי שוקולד לבן', 90),

-- קינוחי כוסות (קטגוריה 3)
('מוס שוקולד אוורירי', 3, 'קינוח אישי במרקם קטיפתי', 30),
('טרייפל ריבת חלב', 3, 'שכבות של קצפת, ביסקוויטים וריבת חלב', 45),
('מלבי שמנת חגיגי', 3, 'מלבי עשיר עם מי ורדים ובוטנים', 20),
('פנאקוטה וניל', 3, 'קינוח איטלקי קלאסי עם רוטב פירות יער', 150),

-- עוגיות (קטגוריה 4)
('עוגיות שוקולד צ''יפס', 4, 'העוגיות האהובות עם נטיפי שוקולד', 25),
('עוגיות אלפחורס', 4, 'עוגיות נימוחות במילוי ריבת חלב וקוקוס', 70),
('עוגיות חמאה נמסות', 4, 'עוגיות חמאה פשוטות ומעולות לקפה', 35),
('מקרון צרפתי', 4, 'עוגיות שקדים יוקרתיות במילוי גנאש', 180),

-- מאפי שמרים (קטגוריה 5)
('קראנץ שוקולד', 5, 'שמרים במילוי שוקולד עשיר בצורת צמה', 210),
('שבלולי קינמון', 5, 'מאפה שמרים רך עם סוכר חום וקינמון', 150),
('בריוש חמאה', 5, 'לחם שמרים עשיר בחמאה בסגנון צרפתי', 240),

-- מלוחים (קטגוריה 6)
('בורקס גבינה ביתי', 6, 'מאפה פריך במילוי גבינות', 60),
('קרקרים זרעים', 6, 'חטיף מלוח ובריא ללא קמח לבן', 40);

-- 5. קישור חלקי של מצרכים (לדוגמה עבור 5 המתכונים הראשונים)
-- הערה: בגלל הכמות, קישרתי את הראשונים, תוכל להמשיך להוסיף לטבלת Recipe_Ingredients כרצונך
INSERT INTO RecipeIngredients (recipe_id, ingredient_id, amount, unit) VALUES 
-- 1. עוגת שוקולד קלאסית
(1, 1, 2, 'כוסות'), (1, 2, 1.5, 'כוסות'), (1, 3, 200, 'גרם'), (1, 5, 200, 'גרם'), (1, 6, 4, 'יחידות'), (1, 13, 0.5, 'כוס'), (1, 8, 1, 'שקית'),

-- 2. עוגת גבינה פירורים
(2, 15, 500, 'גרם'), (2, 16, 250, 'גרם'), (2, 5, 150, 'גרם'), (2, 4, 500, 'מ"ל'), (2, 2, 1, 'כוס'), (2, 9, 1, 'כפית'), (2, 11, 100, 'גרם'),

-- 3. עוגת בננה ושוקולד
(3, 1, 1.5, 'כוסות'), (3, 6, 3, 'יחידות'), (3, 5, 100, 'גרם'), (3, 19, 150, 'גרם'), (3, 8, 1, 'כפית'), (3, 10, 0.25, 'כפית'),

-- 4. עוגת תפוחים חמה
(4, 1, 2, 'כוסות'), (4, 2, 1, 'כוס'), (4, 6, 3, 'יחידות'), (4, 23, 1, 'כף'), (4, 22, 50, 'גרם'), (4, 5, 100, 'גרם'),

-- 5. פטיפור נוגט ושוקולד
(5, 7, 200, 'גרם'), (5, 3, 300, 'גרם'), (5, 14, 100, 'גרם'), (5, 5, 50, 'גרם'), (5, 4, 100, 'מ"ל'), (5, 11, 50, 'גרם'),

-- 6. כדורי טראפלס וניל
(6, 11, 300, 'גרם'), (6, 4, 150, 'מ"ל'), (6, 9, 2, 'כפיות'), (6, 5, 30, 'גרם'), (6, 22, 100, 'גרם'), (6, 10, 1, 'קורט'),

-- 7. מיני טארטלט פירות
(7, 1, 250, 'גרם'), (7, 5, 150, 'גרם'), (7, 2, 100, 'גרם'), (7, 21, 200, 'גרם'), (7, 12, 1, 'כוס'), (7, 6, 1, 'יחידה'),

-- 8. פטיפור פיסטוק
(8, 20, 150, 'גרם'), (8, 11, 200, 'גרם'), (8, 4, 100, 'מ"ל'), (8, 22, 50, 'גרם'), (8, 5, 50, 'גרם'), (8, 10, 1, 'קורט'),

-- 9. מוס שוקולד אוורירי
(9, 3, 200, 'גרם'), (9, 4, 500, 'מ"ל'), (9, 6, 4, 'חלבונים'), (9, 2, 2, 'כפות'), (9, 9, 1, 'כפית'), (9, 10, 1, 'קורט'),

-- 10. טרייפל ריבת חלב
(10, 17, 250, 'גרם'), (10, 16, 200, 'גרם'), (10, 4, 250, 'מ"ל'), (10, 12, 0.5, 'כוס'), (10, 11, 50, 'גרם'), (10, 14, 30, 'גרם'),

-- 11. מלבי שמנת חגיגי
(11, 4, 500, 'מ"ל'), (11, 12, 250, 'מ"ל'), (11, 2, 0.5, 'כוס'), (11, 20, 50, 'גרם'), (11, 24, 2, 'כפות'), (11, 10, 1, 'קורט'),

-- 12. פנאקוטה וניל
(12, 4, 500, 'מ"ל'), (12, 2, 0.5, 'כוס'), (12, 9, 1, 'מקל'), (12, 21, 100, 'גרם'), (12, 24, 1, 'כף'), (12, 5, 20, 'גרם'),

-- 13. עוגיות שוקולד צ'יפס
(13, 1, 2.5, 'כוסות'), (13, 19, 250, 'גרם'), (13, 5, 200, 'גרם'), (13, 2, 1, 'כוס'), (13, 6, 2, 'יחידות'), (13, 8, 1, 'כפית'), (13, 10, 0.5, 'כפית'),

-- 14. עוגיות אלפחורס
(14, 1, 2, 'כוסות'), (14, 5, 200, 'גרם'), (14, 2, 150, 'גרם'), (14, 17, 300, 'גרם'), (14, 6, 3, 'חלמונים'), (14, 9, 1, 'כפית'),

-- 15. עוגיות חמאה נמסות
(15, 1, 2, 'כוסות'), (15, 5, 200, 'גרם'), (15, 2, 0.5, 'כוס'), (15, 9, 1, 'כפית'), (15, 10, 1, 'קורט'), (15, 22, 50, 'גרם'),

-- 16. מקרון צרפתי
(16, 22, 200, 'גרם'), (16, 2, 200, 'גרם'), (16, 6, 3, 'חלבונים'), (16, 11, 100, 'גרם'), (16, 20, 30, 'גרם'), (16, 10, 1, 'קורט'),

-- 17. קראנץ שוקולד
(17, 1, 500, 'גרם'), (17, 18, 1, 'כף'), (17, 5, 150, 'גרם'), (17, 12, 1, 'כוס'), (17, 3, 200, 'גרם'), (17, 13, 2, 'כפות'), (17, 6, 1, 'יחידה'),

-- 18. שבלולי קינמון
(18, 1, 500, 'גרם'), (18, 18, 1, 'כף'), (18, 2, 0.5, 'כוס'), (18, 23, 2, 'כפות'), (18, 5, 100, 'גרם'), (18, 12, 1, 'כוס'),

-- 19. בריוש חמאה
(19, 1, 500, 'גרם'), (19, 5, 250, 'גרם'), (19, 6, 5, 'יחידות'), (19, 18, 1, 'כף'), (19, 2, 3, 'כפות'), (19, 12, 0.25, 'כוס'), (19, 10, 1, 'כפית'),

-- 20. בורקס גבינה ביתי
(20, 1, 3, 'כוסות'), (20, 15, 250, 'גרם'), (20, 5, 100, 'גרם'), (20, 10, 1, 'כפית'), (20, 6, 2, 'יחידות'), (20, 12, 0.5, 'כוס'),

-- 21. קרקרים זרעים
(21, 20, 100, 'גרם'), (21, 14, 100, 'גרם'), (21, 10, 1.5, 'כפית'), (21, 1, 1, 'כוס'), (21, 5, 50, 'גרם'), (21, 24, 1, 'כף');