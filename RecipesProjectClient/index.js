const API = "http://127.0.0.1:8000";
let isAdmin = false; // משתנה גלובלי שעוקב אם אנחנו במצב מנהל

document.addEventListener("DOMContentLoaded", () => {
    loadCategories();
    loadRecipes();

    document.getElementById("categorySelect").addEventListener("change", loadRecipes);
    
    // הגדרות הצ'אט
    const chatWidget = document.getElementById("chat-widget");
    const chatHeader = document.getElementById("chat-header");
    const chatInput = document.getElementById("chat-text");
    
    chatHeader.addEventListener("click", () => {
        chatWidget.classList.toggle("expanded");
    });
    
    chatInput.addEventListener("keypress", (e) => {
        if (e.key === "Enter") {
            sendChat();
        }
    });
});

// --- פונקציות ניהול (חדש) ---
// פתיחת המודאל במקום ה-prompt
function loginAdmin() {
    document.getElementById("adminPassInput").value = "";
    document.getElementById("loginModal").style.display = "flex";
    document.getElementById("adminPassInput").focus();
}

// בדיקת הסיסמה
function checkAdminPassword() {
    const password = document.getElementById("adminPassInput").value;
    if (password === "1234") { 
        isAdmin = true;
        
        // עדכון ממשק
        document.getElementById("adminActions").style.display = "block";
        document.getElementById("adminLoginBtn").style.display = "none";
        document.getElementById("loginModal").style.display = "none";
        
        showToast(); // הצגת הודעה יפה
        loadRecipes(); 
    } else {
        alert("סיסמה שגויה"); // אפשר גם להחליף בהודעה אדומה בתוך המודאל
    }
}

// פונקציה להצגת הודעת הציפה
function showToast() {
    const toast = document.getElementById("toast");
    toast.style.display = "block";
    setTimeout(() => {
        toast.style.opacity = "0";
        toast.style.transition = "opacity 1s ease";
        setTimeout(() => {
            toast.style.display = "none";
            toast.style.opacity = "1";
        }, 1000);
    }, 3000); // ההודעה תיעלם אחרי 3 שניות
}
function logoutAdmin() {
    isAdmin = false;
    document.getElementById("adminActions").style.display = "none";
    document.getElementById("adminLoginBtn").style.display = "block";
    loadRecipes();
}

function openAddModal() {
    currentEditId = null; // חשוב מאוד! מאפס את מצב העריכה
    document.getElementById("editModalTitle").innerText = "הוספת מתכון חדש";
    clearForm();
    document.getElementById("editModal").style.display = "flex";
}

function closeEditModal() {
    document.getElementById("editModal").style.display = "none";
}

function addIngredientRow(id = "", amount = "", unit = "") {
    const container = document.getElementById("ingredientsList");
    const div = document.createElement("div");
    div.className = "ing-row"; // שימוש בקלאס החדש לעיצוב
    div.style.display = "flex";
    div.style.gap = "5px";
    div.style.marginBottom = "8px";
    div.innerHTML = `
        <input type="number" placeholder="ID" value="${id}" style="width: 60px;">
        <input type="number" placeholder="כמות" value="${amount}" style="width: 70px;">
        <input type="text" placeholder="יחידה" value="${unit}" style="width: 80px;">
        <button onclick="this.parentElement.remove()" style="color: #e74c3c; background:none; border:none; font-weight:bold; cursor:pointer;">✖</button>
    `;
    container.appendChild(div);
}

function clearForm() {
    document.getElementById("formName").value = "";
    document.getElementById("formCategoryId").value = "";
    document.getElementById("formDescription").value = "";
    document.getElementById("formPrepTime").value = "";
    document.getElementById("ingredientsList").innerHTML = "";
    addIngredientRow(); // שורה אחת ריקה להתחלה
}

async function saveRecipe() {
    const ingredients = [];
    document.querySelectorAll(".ing-row").forEach(row => {
        const inputs = row.querySelectorAll("input");
        if (inputs[0].value) {
            ingredients.push({
                ingredient_id: parseInt(inputs[0].value),
                amount: parseFloat(inputs[1].value),
                unit: inputs[2].value
            });
        }
    });

    const recipeData = {
        name: document.getElementById("formName").value,
        category_id: parseInt(document.getElementById("formCategoryId").value),
        description: document.getElementById("formDescription").value,
        prep_time: parseInt(document.getElementById("formPrepTime").value),
        ingredients: ingredients
    };

    try {
        const res = await fetch(`${API}/recipe`, {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify(recipeData)
        });

        if (res.ok) {
            alert("המתכון נשמר בהצלחה!");
            closeEditModal();
            loadRecipes();
        } else {
            alert("שגיאה בשמירת המתכון");
        }
    } catch (e) {
        console.error("Save Error:", e);
    }
}

async function deleteRecipe(event, id) {
    if (event) event.stopPropagation(); // מונע פתיחת פרטים
    if (!confirm("האם למחוק את המתכון לצמיתות?")) return;

    try {
        const res = await fetch(`${API}/recipe/${id}`, { method: 'DELETE' });
        if (res.ok) {
            alert("המתכון נמחק");
            document.getElementById('modal').style.display = 'none';
            loadRecipes();
        }
    } catch (e) {
        console.error("Delete Error:", e);
    }
}

// --- פונקציות תצוגה (מעודכנות עם מצב מנהל) ---

async function loadCategories() {
    try {
        const res = await fetch(`${API}/all_categories`);
        const categories = await res.json();
        const select = document.getElementById("categorySelect");
        select.innerHTML = '<option value="">כל הקטגוריות</option>';
        categories.forEach(c => {
            const opt = document.createElement("option");
            opt.value = c.category_id;
            opt.textContent = c.category_name;
            select.appendChild(opt);
        });
    } catch (e) { console.error("Load Categories Error:", e); }
}

async function loadRecipes() {
    const categoryId = document.getElementById("categorySelect").value;
    const url = categoryId ? `${API}/recipes_by_category/${categoryId}` : `${API}/all_recipe_not_items`;

    try {
        const res = await fetch(url);
        let recipes = await res.json();
        const container = document.getElementById("recipes");
        container.innerHTML = "";

        recipes.forEach(r => {
            const imageUrl = `https://loremflickr.com/400/300/cake,dessert/all?lock=${r.recipe_id}`;
            
            // כפתורי ניהול (מופיעים רק אם isAdmin = true)
            const adminHtml = isAdmin ? `
                <div class="admin-actions-on-card">
                    <button class="btn-admin-small btn-edit" onclick="openEditModal(event, ${r.recipe_id})">✏️</button>
                    <button class="btn-admin-small btn-delete" onclick="deleteRecipe(event, ${r.recipe_id})">🗑️</button>
                </div>
            ` : "";

            const card = document.createElement("div");
            card.className = "recipe-card";
            card.style.position = "relative";
            card.innerHTML = `
                ${adminHtml}
                <img src="${imageUrl}" class="recipe-img">
                <div class="recipe-content">
                    <h3>${r.name}</h3>
                    <p class="category-label">${r.category || 'מתכון'}</p>
                    <div class="recipe-info"><span>⏱ ${r.prep_time} דק'</span></div>
                </div>
            `;
            
            // פתיחת המודאל הרגיל בלחיצה על הכרטיס
            card.onclick = () => showDetails(r.recipe_id);
            container.appendChild(card);
        });
    } catch (e) {
        console.error("טעינת המתכונים נכשלה:", e);
    }
}
async function showDetails(id) {
    try {
        const res = await fetch(`${API}/recipe_by_id/${id}`);
        const data = await res.json();
        const r = data[0];
        
        const imageUrl = `https://loremflickr.com/600/400/cake,dessert/all?lock=${id}`;

        // כפתור מחיקה למנהל בתוך המודאל
        let adminButtons = isAdmin ? `
            <button onclick="deleteRecipe(event, ${id})" style="background: #e74c3c; color: white; border: none; padding: 10px; border-radius: 8px; cursor: pointer; margin-top: 10px; width: 100%;">מחק מתכון 🗑️</button>
        ` : "";

        const modalContent = document.getElementById("modalContent");
        modalContent.innerHTML = `
            <div class="modal-header-img" style="background-image: url('${imageUrl}')"></div>
            <div class="modal-body">
                <h2 style="color: #c2185b; margin-bottom: 10px;">${r.name}</h2>
                <p class="modal-desc" style="color: #555; line-height: 1.6;">${r.description}</p>
                <hr style="border: 0; border-top: 1px solid #eee; margin: 15px 0;">
                <h4 style="color: #c2185b;">📋 מה צריך?</h4>
                <ul class="ingredients-list">
                    ${r.ingredients.map(i => `<li><span>${i.name}</span> <b>${i.amount} ${i.unit}</b></li>`).join("")}
                </ul>
                ${adminButtons}
                <button class="close-btn" onclick="document.getElementById('modal').style.display='none'">סגור חלון</button>
            </div>
        `;
        
        document.getElementById("modal").style.display = "flex";
    } catch (e) {
        console.error("שגיאה בהצגת פרטים:", e);
    }
}

// --- שאר הפונקציות (חיפוש וצ'אט) ---

function filterRecipes() {
    const term = document.getElementById("searchInput").value.toLowerCase();
    const cards = document.querySelectorAll(".recipe-card");
    const noResults = document.getElementById("noResults");
    let hasResults = false;

    cards.forEach(card => {
        const title = card.querySelector("h3").textContent.toLowerCase();
        if (title.includes(term)) {
            card.style.display = "block";
            hasResults = true;
        } else {
            card.style.display = "none";
        }
    });
    noResults.style.display = hasResults ? "none" : "flex";
}

async function sendChat() {
    const input = document.getElementById("chat-text");
    const text = input.value.trim();
    if (!text || input.disabled) return;

    addChatMessage("את", text);
    input.value = "";
    input.disabled = true;
    input.placeholder = "חושב...";

    try {
        const res = await fetch(`${API}/chat?user_question=${encodeURIComponent(text)}`);
        const data = await res.json();
        addChatMessage("Gemini", data.answer || "לא התקבלה תשובה");
    } catch (e) {
        addChatMessage("מערכת", "שגיאת תקשורת");
    } finally {
        input.disabled = false;
        input.placeholder = "שאל אותי...";
    }
}

function addChatMessage(sender, text) {
    const box = document.getElementById("chat-messages");
    const div = document.createElement("div");
    const formattedText = text.replace(/\*\*(.*?)\*\*/g, '<b>$1</b>');
    div.innerHTML = `<b>${sender}:</b> ${formattedText}`;
    div.style.marginBottom = "8px";
    box.appendChild(div);
    box.scrollTop = box.scrollHeight;
}

function closeModal(e) {
    if (e.target.id === "modal") document.getElementById("modal").style.display = "none";
}
let currentEditId = null; // משתנה שישמור אם אנחנו בעריכה או בהוספה

// פונקציה לפתיחת מודאל לעריכה (חדש!)
async function openEditModal(event, id) {
    if (event) event.stopPropagation(); // מונע פתיחת מודאל פרטים
    currentEditId = id;
    
    // שליפת הנתונים מהשרת כדי למלא את הטופס
    const res = await fetch(`${API}/recipe_by_id/${id}`);
    const data = await res.json();
    const r = data[0];

    document.getElementById("editModalTitle").innerText = "עריכת מתכון: " + r.name;
    document.getElementById("formName").value = r.name;
    document.getElementById("formCategoryId").value = r.category_id || ""; // ודאי שהשדה קיים ב-DB
    document.getElementById("formDescription").value = r.description;
    document.getElementById("formPrepTime").value = r.prep_time;
    
    // מילוי רכיבים
    const list = document.getElementById("ingredientsList");
    list.innerHTML = "";
    r.ingredients.forEach(ing => {
        // הערה: בגלל שהשרת מחזיר שמות, נצטרך את ה-ID שלהם. 
        // אם אין לך ID ברשימה שחוזרת, תצטרכי להזין ידנית או לעדכן את ה-DB פונקציה
        addIngredientRow(ing.ingredient_id, ing.amount, ing.unit);
    });

    document.getElementById("editModal").style.display = "flex";
}

// עדכון פונקציית שמירה (תומכת גם ב-PUT)
async function saveRecipe() {
    const ingredients = [];
    document.querySelectorAll(".ing-row").forEach(row => {
        const inputs = row.querySelectorAll("input");
        if (inputs[0].value) {
            ingredients.push({
                ingredient_id: parseInt(inputs[0].value),
                amount: parseFloat(inputs[1].value),
                unit: inputs[2].value
            });
        }
    });

    const recipeData = {
        name: document.getElementById("formName").value,
        category_id: parseInt(document.getElementById("formCategoryId").value),
        description: document.getElementById("formDescription").value,
        prep_time: parseInt(document.getElementById("formPrepTime").value),
        ingredients: ingredients
    };

    const method = currentEditId ? "PUT" : "POST";
    const url = currentEditId ? `${API}/recipe/${currentEditId}` : `${API}/recipe`;

    try {
        const res = await fetch(url, {
            method: method,
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify(recipeData)
        });

        if (res.ok) {
            alert(currentEditId ? "המתכון עודכן!" : "המתכון נוסף!");
            closeEditModal();
            loadRecipes();
        }
    } catch (e) { alert("שגיאה בשמירה"); }
}

// עדכון פונקציית loadRecipes כדי להציג את כפתורי הניהול המעוצבים
async function loadRecipes() {
    const categoryId = document.getElementById("categorySelect").value;
    const url = categoryId ? `${API}/recipes_by_category/${categoryId}` : `${API}/all_recipe_not_items`;

    const res = await fetch(url);
    let recipes = await res.json();

    const container = document.getElementById("recipes");
    container.innerHTML = "";

    recipes.forEach(r => {
        const imageUrl = `https://loremflickr.com/400/300/cake,dessert/all?lock=${r.recipe_id}`;
        
        // כפתורי ניהול מעוצבים (עריכה ומחיקה)
        const adminHtml = isAdmin ? `
            <div class="admin-actions-on-card">
                <button class="btn-admin-small btn-edit" onclick="openEditModal(event, ${r.recipe_id})">✏️</button>
                <button class="btn-admin-small btn-delete" onclick="deleteRecipe(event, ${r.recipe_id})">🗑️</button>
            </div>
        ` : "";

        const card = document.createElement("div");
        card.className = "recipe-card";
        card.style.position = "relative";
        card.innerHTML = `
            ${adminHtml}
            <img src="${imageUrl}" class="recipe-img">
            <div class="recipe-content">
                <h3>${r.name}</h3>
                <p class="category-label">${r.category || 'מתכון'}</p>
                <span>⏱ ${r.prep_time} דקות</span>
            </div>
        `;
        card.onclick = () => showDetails(r.recipe_id);
        container.appendChild(card);
    });
}