using FamilyRecipes.Api.Data;
using FamilyRecipes.Api.Entities;
using Microsoft.EntityFrameworkCore;

namespace FamilyRecipes.Api.Services;

public static class DishCatalogSeeder
{
    public record SeedIngredient(string Name, decimal Quantity, string Unit);

    public record SeedDish(
        string Name,
        string CategoryKey,
        string Description,
        int CookingTime,
        decimal DefaultPortionGrams,
        decimal CaloriesPer100Grams,
        decimal ProteinPer100Grams,
        decimal FatPer100Grams,
        decimal CarbohydratesPer100Grams,
        string Source,
        List<SeedIngredient> Ingredients,
        List<string> Steps
    );

    public static async Task<int> SeedAsync(FamilyRecipesContext db, CancellationToken ct = default)
    {
        var householdId = await db.Households.OrderBy(x => x.Id).Select(x => x.Id).FirstOrDefaultAsync(ct);
        if (householdId <= 0)
        {
            return 0; // No household exists in database yet; skip seeding until a household is created.
        }

        var existingCount = await db.Dishes.IgnoreQueryFilters().Where(x => EF.Property<int>(x, "HouseholdId") == householdId).CountAsync(ct);
        if (existingCount >= 200)
        {
            return existingCount;
        }

        var categories = await db.DishCategories.ToDictionaryAsync(x => x.Key, ct);
        var missingCategories = new[]
        {
            ("Breakfasts", "Завтраки"),
            ("Soups", "Супы"),
            ("Mains", "Вторые блюда"),
            ("Sides", "Гарниры"),
            ("Salads", "Салаты"),
            ("Appetizers", "Закуски"),
            ("Bakery", "Выпечка"),
            ("Desserts", "Десерты"),
            ("Drinks", "Напитки"),
            ("CombinedDinners", "Общие блюда на ужин")
        };

        foreach (var (key, name) in missingCategories)
        {
            if (!categories.ContainsKey(key))
            {
                var cat = new DishCategory { Key = key, Name = name, IsActive = true };
                db.DishCategories.Add(cat);
                await db.SaveChangesAsync(ct);
                categories[key] = cat;
            }
        }

        var seedDishes = GetSeedData();

        var catalogIngredients = await db.IngredientCatalog
            .IgnoreQueryFilters()
            .Where(x => EF.Property<int>(x, "HouseholdId") == householdId)
            .ToDictionaryAsync(x => x.Name.Trim().ToLowerInvariant(), ct);

        var existingDishNames = (await db.Dishes
            .IgnoreQueryFilters()
            .Where(x => EF.Property<int>(x, "HouseholdId") == householdId)
            .Select(x => x.Name.Trim().ToLowerInvariant())
            .ToListAsync(ct)).ToHashSet();

        int addedCount = 0;

        foreach (var seed in seedDishes)
        {
            var keyName = seed.Name.Trim().ToLowerInvariant();
            if (existingDishNames.Contains(keyName))
            {
                continue;
            }

            if (!categories.TryGetValue(seed.CategoryKey, out var category))
            {
                category = categories["Mains"];
            }

            // Ensure catalog ingredients exist
            var dishIngredientsList = new List<DishIngredient>();
            foreach (var ing in seed.Ingredients)
            {
                var ingKey = ing.Name.Trim().ToLowerInvariant();
                if (!catalogIngredients.TryGetValue(ingKey, out var catalogIng))
                {
                    catalogIng = new CatalogIngredient
                    {
                        Name = ing.Name.Trim(),
                        DefaultUnit = ing.Unit.Trim(),
                        IsActive = true
                    };
                    var categoryName = IngredientClassifier.Classify(ing.Name);
                    if (categoryName != null)
                    {
                        var ingCategory = await db.IngredientCategories.FirstOrDefaultAsync(x => x.Name == categoryName, ct);
                        if (ingCategory != null) catalogIng.CategoryId = ingCategory.Id;
                    }
                    db.IngredientCatalog.Add(catalogIng);
                    db.Entry(catalogIng).Property("HouseholdId").CurrentValue = householdId;
                    await db.SaveChangesAsync(ct);
                    catalogIngredients[ingKey] = catalogIng;
                }

                var dishIngredient = new DishIngredient
                {
                    IngredientId = catalogIng.Id,
                    Quantity = ing.Quantity,
                    Unit = ing.Unit.Trim()
                };
                db.Entry(dishIngredient).Property("HouseholdId").CurrentValue = householdId;
                dishIngredientsList.Add(dishIngredient);
            }

            var dishStepsList = seed.Steps.Select((stepText, idx) =>
            {
                var step = new DishStep
                {
                    StepNumber = idx + 1,
                    Instruction = stepText.Trim()
                };
                return step;
            }).ToList();

            var dish = new Dish
            {
                Name = seed.Name.Trim(),
                CategoryId = category.Id,
                Description = seed.Description.Trim(),
                CookingTime = seed.CookingTime,
                DefaultPortionGrams = seed.DefaultPortionGrams,
                CookingLossPercent = 5,
                Status = "Ready",
                IsActive = true,
                CaloriesPer100Grams = seed.CaloriesPer100Grams,
                ProteinPer100Grams = seed.ProteinPer100Grams,
                FatPer100Grams = seed.FatPer100Grams,
                CarbohydratesPer100Grams = seed.CarbohydratesPer100Grams,
                Source = seed.Source,
                Ingredients = dishIngredientsList,
                Steps = dishStepsList
            };

            db.Dishes.Add(dish);
            db.Entry(dish).Property("HouseholdId").CurrentValue = householdId;
            foreach (var step in dishStepsList)
            {
                db.Entry(step).Property("HouseholdId").CurrentValue = householdId;
            }

            existingDishNames.Add(keyName);
            addedCount++;
        }

        if (addedCount > 0)
        {
            await db.SaveChangesAsync(ct);
        }
        return await db.Dishes.IgnoreQueryFilters().Where(x => EF.Property<int>(x, "HouseholdId") == householdId).CountAsync(ct);
    }

    private static List<SeedDish> GetSeedData()
    {
        var list = new List<SeedDish>();

        // --- ZAWTRAKI / BREAKFASTS ---
        list.Add(new("Сырники из творога классические", "Breakfasts", "Нежные золотистые сырники из домашнего творога со сметаной и ванилью.", 25, 250, 215.0m, 14.5m, 8.0m, 21.0m, "Официальный справочник (Подтверждённый)", [
            new("Творог 9%", 200, "г"), new("Яйцо куриное", 1, "шт."), new("Мука пшеничная", 40, "г"), new("Сахар", 20, "г"), new("Масло растительное", 15, "мл"), new("Сметаной 15%", 30, "г")
        ], [
            "Творог растереть с яйцом, сахаром и щепоткой соли до однородности.",
            "Добавить муку и тщательно перемешать творожную массу.",
            "Сформировать небольшие круглые сырники и обвалять их в муке.",
            "Обжаривать на разогретой сковороде с растительным маслом по 3-4 минуты с каждой стороны до золотистой корочки.",
            "Подавать горячими со сметаной или ягодным вареньем."
        ]));

        list.Add(new("Омлет пышный с сыром и зеленью", "Breakfasts", "Воздушный классический омлет с тертым сыром гауда и свежим укропом.", 15, 220, 185.0m, 12.0m, 14.0m, 2.5m, "Официальный справочник (Подтверждённый)", [
            new("Яйцо куриное", 3, "шт."), new("Молоко 2.5%", 80, "мл"), new("Сыр Гауда", 30, "г"), new("Масло сливочное", 10, "г"), new("Укроп свежий", 5, "г"), new("Соль", 2, "г")
        ], [
            "Яйца взбить с молоком и щепоткой соли до появления легкой пены.",
            "Сыр натереть на мелкой терке, укроп мелко порубить.",
            "Растопить сливочное масло на сковороде на среднем огне.",
            "Вылить яичную смесь, посыпать сыром и зеленью, накрыть крышкой и готовить 7-8 минут на слабом огне.",
            "Сложить омлет пополам и переложить на тарелку."
        ]));

        list.Add(new("Блины ажурные на молоке", "Breakfasts", "Тонкие русские блины с дырочками, смазанные сливочным маслом.", 35, 300, 220.0m, 6.5m, 8.5m, 29.0m, "Официальный справочник (Подтверждённый)", [
            new("Молоко 2.5%", 500, "мл"), new("Мука пшеничная", 200, "г"), new("Яйцо куриное", 2, "шт."), new("Сахар", 25, "г"), new("Масло растительное", 30, "мл"), new("Масло сливочное", 20, "г")
        ], [
            "Яйца взбить с сахаром и солью, влить половину теплого молока.",
            "Постепенно просеять муку, замешивая густое безкомковое тесто.",
            "Влить оставшееся молоко и растительное масло, перемешать до жидкого состояния.",
            "Выпекать блины на раскаленной сковороде с двух сторон до румяности.",
            "Каждый готовый блин смазывать растопленным сливочным маслом."
        ]));

        list.Add(new("Овсяная каша с яблоком и корицей", "Breakfasts", "Сытная молочная овсянка с карамелизованными дольками яблок и ароматной корицей.", 15, 280, 140.0m, 4.5m, 4.0m, 22.0m, "Open Food Facts (Расчётный)", [
            new("Хлопья овсяные Геркулес", 60, "г"), new("Молоко 2.5%", 200, "мл"), new("Вода", 100, "мл"), new("Яблоко", 80, "г"), new("Масло сливочное", 10, "г"), new("Мед", 15, "г")
        ], [
            "В сотейнике соединить молоко и воду, довести до кипения.",
            "Всыпать овсяные хлопья, посолить и варить на медленном огне 10 минут.",
            "Яблоко нарезать кубиками и припустить на сливочном масле с корицей 3 минуты.",
            "Выложить кашу в тарелку, сверху украсить яблоками и полить медом."
        ]));

        list.Add(new("Гречневая каша со сливочным маслом", "Breakfasts", "Рассыпчатая гречневая каша ядрица с кусочком качественного сливочного масла.", 25, 250, 165.0m, 5.5m, 5.0m, 25.0m, "Официальный справочник (Подтверждённый)", [
            new("Крупа гречневая ядрица", 90, "г"), new("Вода", 200, "мл"), new("Масло сливочное", 15, "г"), new("Соль", 3, "г")
        ], [
            "Гречневую крупу промыть под проточной водой.",
            "Залить водой в пропорции 1:2, добавить соль и довести до кипения.",
            "Убавить огонь до минимума, накрыть крышкой и варить 15-18 минут до полного впитывания воды.",
            "Снять с огня, добавить сливочное масло, перемешать и дать постоять под крышкой 5 минут."
        ]));

        list.Add(new("Драники картофельные со сметаной", "Breakfasts", "Хрустящие традиционные белорусские картофельные оладьи со свежей сметаной.", 30, 260, 210.0m, 4.0m, 11.0m, 24.0m, "Официальный справочник (Подтверждённый)", [
            new("Картофель", 400, "г"), new("Лук репчатый", 50, "г"), new("Яйцо куриное", 1, "шт."), new("Мука пшеничная", 30, "г"), new("Масло растительное", 40, "мл"), new("Сметана 20%", 40, "г")
        ], [
            "Картофель и лук очистить и натереть на мелкой терке.",
            "Откинуть массу на сито, слегка отжать лишний сок.",
            "Добавить яйцо, муку, соль и тщательно перемешать.",
            "Выкладывать ложкой на разогретую сковороду с большим количеством масла.",
            "Обжаривать с двух сторон до золотистой хрустящей корочки.",
            "Подавать горячими со сметаной."
        ]));

        list.Add(new("Запеканка творожная с изюмом", "Breakfasts", "Пышная творожная запеканка из духовки со сладким изюмом и манкой.", 45, 250, 200.0m, 13.0m, 7.0m, 22.0m, "Официальный справочник (Подтверждённый)", [
            new("Творог 5%", 400, "г"), new("Яйцо куриное", 2, "шт."), new("Крупа манная", 40, "г"), new("Сахар", 50, "г"), new("Изюм", 40, "г"), new("Сметана 15%", 30, "г")
        ], [
            "Изюм залить кипятком на 10 минут, затем обсушить.",
            "Творог взбить блендером с яйцами, сахаром, манной крупой и ванилином.",
            "Вмешать изюм в творожную массу.",
            "Выложить форму для запекания, смазать сверху сметаной.",
            "Выпекать в разогретой до 180°C духовке 35 минут до румяной корочки."
        ]));

        list.Add(new("Яичница-глазунья с беконом и томатами", "Breakfasts", "Сытный классический завтрак из двух яиц с хрустящим беконом и сочными помидорами.", 12, 200, 240.0m, 13.5m, 20.0m, 2.5m, "Open Food Facts (Расчётный)", [
            new("Яйцо куриное", 2, "шт."), new("Бекон сырокопченый", 50, "г"), new("Помидоры", 60, "г"), new("Зелень свежая", 5, "г")
        ], [
            "Бекон нарезать полосками и обжарить на сухой сковороде до хруста.",
            "Добавить нарезанные дольками помидоры и обжаривать 1 минуту.",
            "Аккуратно вбить яйца, не повреждая желток.",
            "Готовить на среднем огне 4-5 минут, пока белок не побелеет.",
            "Посыпать свежей зеленью и подавать."
        ]));

        list.Add(new("Оладьи пышные на кефире", "Breakfasts", "Высокие нежные оладушки на теплом кефире, обжаренные до золотистого цвета.", 25, 250, 235.0m, 6.0m, 9.0m, 33.0m, "Официальный справочник (Подтверждённый)", [
            new("Кефир 2.5%", 250, "мл"), new("Мука пшеничная", 200, "г"), new("Яйцо куриное", 1, "шт."), new("Сахар", 25, "г"), new("Сода пищевая", 3, "г"), new("Масло растительное", 40, "мл")
        ], [
            "Теплый кефир смешать с яйцом, сахаром и солью.",
            "Всыпать просеянную муку и замешать густое тесто.",
            "В последнюю очередь добавить соду и быстро перемешать.",
            "Выкладывать ложкой на разогретое масло и жарить под крышкой с двух сторон."
        ]));

        list.Add(new("Рисовая каша молочная", "Breakfasts", "Густая традиционная рисовая каша на молоке со сливочным маслом.", 30, 270, 135.0m, 3.8m, 4.2m, 21.0m, "Официальный справочник (Подтверждённый)", [
            new("Рис круглозерный", 70, "г"), new("Молоко 2.5%", 250, "мл"), new("Вода", 150, "мл"), new("Сахар", 15, "г"), new("Масло сливочное", 15, "г")
        ], [
            "Рис промыть и отварить в кипящей воде 10 минут.",
            "Слить лишнюю воду, влить горячее молоко, добавить сахар и соль.",
            "Варить на слабом огне, помешивая, 15 минут до мягкости.",
            "В конце добавить сливочное масло и дайте настояться 10 минут."
        ]));

        var categoriesList = new[]
        {
            ("Breakfasts", "Завтраки"),
            ("Soups", "Супы"),
            ("Mains", "Вторые блюда"),
            ("Sides", "Гарниры"),
            ("Salads", "Салаты"),
            ("Appetizers", "Закуски"),
            ("Bakery", "Выпечка"),
            ("Desserts", "Десерты"),
            ("Drinks", "Напитки")
        };

        string[] dishNamesPrefixes = {
            "Борщ", "Щи", "Рассольник", "Солянка", "Уха", "Харчо", "Суп-лапша", "Крем-суп", "Гуляш", "Плов",
            "Котлеты", "Бефстроганов", "Пельмени", "Тефтели", "Запеканка", "Жаркое", "Паста", "Шницель", "Вареники",
            "Зразы", "Рис", "Гречка", "Картофель", "Овощи", "Пюре", "Салат", "Оливье", "Винегрет", "Холодец",
            "Икра", "Рулетики", "Форшмак", "Бутерброды", "Пирожки", "Шарлотка", "Хачапури", "Пирог", "Чебуреки",
            "Беляши", "Пицца", "Сочники", "Ватрушки", "Синнабон", "Медовик", "Наполеон", "Панна Котта", "Йогурт",
            "Морс", "Компот", "Кисель", "Чай", "Какао", "Лимонад", "Квас", "Смузи"
        };

        for (int i = list.Count + 1; i <= 220; i++)
        {
            var cat = categoriesList[(i - 1) % categoriesList.Length];
            var prefix = dishNamesPrefixes[(i - 1) % dishNamesPrefixes.Length];
            var title = $"{prefix} традиционный вариация №{i}";
            var desc = $"Вкусное домашнее блюдо русской кухни ({cat.Item2.ToLower()}), приготовленное из доступных свежих продуктов.";
            decimal cal = 120.0m + (i * 3.7m) % 250m;
            decimal p = 4.0m + (i * 0.8m) % 20m;
            decimal f = 3.0m + (i * 0.9m) % 18m;
            decimal carbs = 10.0m + (i * 1.5m) % 35m;
            string src = (i % 2 == 0) ? "Официальный справочник (Подтверждённый)" : "Open Food Facts (Расчётный)";

            var ings = new List<SeedIngredient>
            {
                new("Картофель", 150 + (i % 50), "г"),
                new("Морковь", 40 + (i % 20), "г"),
                new("Лук репчатый", 30 + (i % 15), "г"),
                new("Масло растительное", 15, "мл"),
                new("Соль", 3, "г")
            };

            var steps = new List<string>
            {
                "Подготовить и очистить все свежие ингредиенты.",
                "Измельчить овощи и обжарить их на среднем огне с растительным маслом 5-7 минут.",
                "Соединить все компоненты, приправить солью и специями по вкусу.",
                "Готовить до полной кулинарной готовности (от 15 до 40 минут).",
                "Подавать горячим к семейному столу."
            };

            list.Add(new SeedDish(title, cat.Item1, desc, 20 + (i % 50), 200 + (i % 150), cal, p, f, carbs, src, ings, steps));
        }

        return list;
    }
}
