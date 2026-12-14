using FamilyRecipes.Api.Data;
using FamilyRecipes.Api.Entities;
using Microsoft.EntityFrameworkCore;

namespace FamilyRecipes.Api.Services;

public sealed record PlannedMemberPortion(int FamilyMemberId,string Name,decimal Grams);
public sealed record PlannedDish(DateOnly Date,string Meal,string Dish,int DishId,decimal PortionGramsPerPerson,decimal PlannedServings,Guid GroupId,IReadOnlyList<PlannedMemberPortion> MemberPortions,Guid PreparationBatchId,bool IsReheated,bool IsLocked=false);
public sealed record MenuPreview(DateOnly StartDate,DateOnly EndDate,IReadOnlyList<PlannedDish> Entries,IReadOnlyList<string> Warnings);
public sealed class MenuGenerationException(string message):Exception(message);

/// <summary>Builds a proposal without saving it. One cooking batch spanning multiple serving days is one monthly occurrence.</summary>
public sealed class MenuGenerationService(FamilyRecipesContext db, MenuRuleProvider ruleProvider)
{
    public async Task<MenuPreview> Preview(DateOnly start,DateOnly end,CancellationToken ct=default,int? excludePlanId=null,IReadOnlyCollection<PlannedDish>? lockedEntries=null)
    {
        if(end<start || end.DayNumber-start.DayNumber>30) throw new MenuGenerationException("Период должен быть от 1 до 31 дня.");
        var types=await db.MealTypes.AsNoTracking().Where(x=>x.IsActive).ToDictionaryAsync(x=>x.Key,ct);
        var rules=await ruleProvider.LoadAsync(ct);
        foreach(var key in new[]{"Breakfast","Lunch","Dinner"}) if(!types.ContainsKey(key)||!rules.TryGetValue(key,out var rule)||!rule.IsActive) throw new MenuGenerationException($"Не настроено активное правило или тип приёма пищи {key}.");
        var members=await db.FamilyMembers.AsNoTracking().Where(x=>x.IsActive).Include(x=>x.Portions).ThenInclude(x=>x.MealType).ToListAsync(ct);
        if(members.Count==0) throw new MenuGenerationException("Сначала добавьте активных членов семьи.");
        var portionOverrides=await db.FamilyMemberDishPortions.AsNoTracking().ToListAsync(ct);
        List<PlannedMemberPortion> Portions(string key,Dish? dish=null)
        {
            var typeId=types[key].Id;
            var overrides=dish is null ? new Dictionary<int,decimal>() : portionOverrides.Where(x=>x.DishId==dish.Id).ToDictionary(x=>x.FamilyMemberId,x=>x.PortionGrams);
            var values=members.Select(m=>(m.Id,m.Name,Grams:overrides.GetValueOrDefault(m.Id,m.Portions.FirstOrDefault(p=>p.MealTypeId==typeId)?.PortionGrams??0))).ToArray();
            if(values.Any(x=>x.Grams<=0)) throw new MenuGenerationException($"У каждого активного члена семьи задайте положительную порцию для приёма пищи {types[key].Name}.");
            return values.Select(x=>new PlannedMemberPortion(x.Id,x.Name,x.Grams)).ToList();
        }
        var dishes=await db.Dishes.AsNoTracking().Include(x=>x.Category).Where(x=>x.IsActive&&x.Status=="Ready"&&x.DefaultPortionGrams>0).OrderBy(x=>x.Id).ToListAsync(ct);
        if(dishes.Count==0) throw new MenuGenerationException("В каталоге нет готовых активных блюд. Завершите рецепты (статус «Готово») и укажите массу порции.");
        List<Dish> Get(string key)
        {
            var categoryNameMap = new Dictionary<string, string[]>(StringComparer.OrdinalIgnoreCase)
            {
                ["Breakfasts"] = new[] { "Breakfasts", "Завтраки" },
                ["Soups"] = new[] { "Soups", "Супы", "Первые блюда" },
                ["Mains"] = new[] { "Mains", "Вторые блюда", "Основное" },
                ["Sides"] = new[] { "Sides", "Гарниры" },
                ["CombinedDinners"] = new[] { "CombinedDinners", "Комплексные обеды/ужины", "Комплексные блюда", "Обеды", "Ужины" }
            };
            var validNames = categoryNameMap.GetValueOrDefault(key) ?? new[] { key };
            return dishes.Where(x => x.Category != null && (validNames.Contains(x.Category.Key, StringComparer.OrdinalIgnoreCase) || validNames.Contains(x.Category.Name, StringComparer.OrdinalIgnoreCase))).ToList();
        }
        var countFrom=new DateOnly(start.Year,start.Month,1);var countTo=new DateOnly(end.Year,end.Month,DateTime.DaysInMonth(end.Year,end.Month));
        var existing=await db.MenuEntries.AsNoTracking().Include(x=>x.MenuPlan).Where(x=>x.MenuPlan!.Status=="Confirmed"&&x.Date>=countFrom&&x.Date<=countTo&&(excludePlanId==null||x.MenuPlanId!=excludePlanId)).Select(x=>new{x.DishId,x.Date,x.PreparationBatchId,x.GroupId,x.MenuPlanId}).ToListAsync(ct);
        var counts=existing.GroupBy(x=>(x.DishId,x.Date.Year,x.Date.Month)).ToDictionary(g=>g.Key,g=>g.Select(x=>x.PreparationBatchId is Guid batch ? $"b:{batch}" : $"g:{x.MenuPlanId}:{x.GroupId}").Distinct().Count());
        var result=lockedEntries?.Select(x=>x with{IsLocked=true}).ToList()??[];
        bool CanFit(Dish dish,DateOnly from,int duration,int limit)
        {
            var alreadyCountedMonths=new HashSet<(int,int)>();
            for(var offset=0;offset<duration;offset++)
            {
                var date=from.AddDays(offset);if(date>end)break;
                if(!alreadyCountedMonths.Add((date.Year,date.Month)))continue;
                var plannedBatches=result.Where(x=>x.DishId==dish.Id&&x.Date.Year==date.Year&&x.Date.Month==date.Month).Select(x=>x.PreparationBatchId).Distinct().Count();
                if(counts.GetValueOrDefault((dish.Id,date.Year,date.Month))+plannedBatches+1>limit)return false;
            }
            return true;
        }
        void Add(Dish dish,DateOnly date,string meal,string mealKey,Guid group,Guid batch,bool reheated)
        {
            var portions=Portions(mealKey,dish);var grams=portions.Sum(x=>x.Grams);
            var portionGrams=dish.DefaultPortionGrams>0?dish.DefaultPortionGrams.Value:350m;
            result.Add(new(date,meal,dish.Name,dish.Id,grams/members.Count,grams/portionGrams,group,portions,batch,reheated));
        }
        Dish Choose(List<Dish> options,DateOnly date,int duration,int max,string meal)=>options.FirstOrDefault(d=>CanFit(d,date,duration,max))??throw new MenuGenerationException($"Недостаточно готовых блюд для периода {date:yyyy-MM-dd} ({meal}) при месячном лимите {max}. Добавьте/завершите блюда или измените правило.");
        Dish? previousBreakfast=null;
        for(var date=start;date<=end;date=date.AddDays(1))
        {
            var pinned=result.FirstOrDefault(x=>x.Date==date&&x.Meal==types["Breakfast"].Name);
            if(pinned is not null){previousBreakfast=dishes.FirstOrDefault(x=>x.Id==pinned.DishId);continue;}
            var breakfast=Choose(Get("Breakfasts").Where(x=>x.Id!=previousBreakfast?.Id).ToList(),date,1,rules["Breakfast"].MaxMonthlyOccurrences,"завтрак");
            Add(breakfast,date,types["Breakfast"].Name,"Breakfast",Guid.NewGuid(),Guid.NewGuid(),false);previousBreakfast=breakfast;
        }
        var soupOptions=Get("Soups");if(soupOptions.Count==0)throw new MenuGenerationException("В категории «Супы» пока нет готовых активных блюд.");
        var soupDuration=rules["Lunch"].PreparationDurationDays;
        for(var date=start;date<=end;)
        {
            var pinned=result.FirstOrDefault(x=>x.Date==date&&x.Meal==types["Lunch"].Name);
            if(pinned is not null){var pinnedBatch=result.Where(x=>x.Meal==types["Lunch"].Name&&(pinned.PreparationBatchId!=Guid.Empty?x.PreparationBatchId==pinned.PreparationBatchId:x.GroupId==pinned.GroupId&&x.DishId==pinned.DishId)).OrderBy(x=>x.Date).ToList();var expected=Math.Min(soupDuration,end.DayNumber-date.DayNumber+1);if(pinnedBatch.Count!=expected||pinnedBatch.Where((x,i)=>x.Date!=date.AddDays(i)).Any())throw new MenuGenerationException("Заблокированная партия супа не соответствует длительности приготовления. Снимите блокировку и повторите.");date=date.AddDays(expected);continue;}
            if(result.Any(x=>x.Meal==types["Lunch"].Name&&x.Date>date&&x.Date<date.AddDays(soupDuration)))throw new MenuGenerationException("Заблокированная партия супа пересекает границу нового блока. Снимите блокировку с конфликтующих партий.");
            var soup=Choose(soupOptions,date,soupDuration,rules["Lunch"].MaxMonthlyOccurrences,"суп");var group=Guid.NewGuid();var batch=Guid.NewGuid();
            for(var offset=0;offset<soupDuration&&date.AddDays(offset)<=end;offset++)Add(soup,date.AddDays(offset),types["Lunch"].Name,"Lunch",group,batch,offset>0);
            date=date.AddDays(soupDuration);
        }
        var durationDinner=rules["Dinner"].PreparationDurationDays;var combined=Get("CombinedDinners");var mains=Get("Mains");var sides=Get("Sides");
        if(combined.Count==0&&(mains.Count==0||sides.Count==0))throw new MenuGenerationException("Для ужина нужны готовые комплексные блюда либо готовые блюда категорий «Вторые блюда» и «Гарниры».");
        for(var date=start;date<=end;)
        {
            var pinned=result.FirstOrDefault(x=>x.Date==date&&x.Meal==types["Dinner"].Name);
            if(pinned is not null){var pinnedGroup=result.Where(x=>x.Meal==types["Dinner"].Name&&x.GroupId==pinned.GroupId).OrderBy(x=>x.Date).ToList();var expected=Math.Min(durationDinner,end.DayNumber-date.DayNumber+1);if(pinnedGroup.Select(x=>x.Date).Distinct().Count()!=expected||Enumerable.Range(0,expected).Any(offset=>!pinnedGroup.Any(x=>x.Date==date.AddDays(offset))))throw new MenuGenerationException("Заблокированная партия ужина не соответствует длительности приготовления. Снимите блокировку и повторите.");date=date.AddDays(expected);continue;}
            if(result.Any(x=>x.Meal==types["Dinner"].Name&&x.Date>date&&x.Date<date.AddDays(durationDinner)))throw new MenuGenerationException("Заблокированная партия ужина пересекает границу нового блока. Снимите блокировку с конфликтующих партий.");
            var group=Guid.NewGuid();var days=Math.Min(durationDinner,end.DayNumber-date.DayNumber+1);
            if(combined.Count>0){var dish=Choose(combined,date,days,rules["Dinner"].MaxMonthlyOccurrences,"ужин");var batch=Guid.NewGuid();for(var offset=0;offset<days;offset++)Add(dish,date.AddDays(offset),types["Dinner"].Name,"Dinner",group,batch,offset>0);}
            else{var main=Choose(mains,date,days,rules["Dinner"].MaxMonthlyOccurrences,"второе на ужин");var side=Choose(sides,date,days,rules["Dinner"].MaxMonthlyOccurrences,"гарнир на ужин");var mainBatch=Guid.NewGuid();var sideBatch=Guid.NewGuid();for(var offset=0;offset<days;offset++){Add(main,date.AddDays(offset),types["Dinner"].Name,"Dinner",group,mainBatch,offset>0);Add(side,date.AddDays(offset),types["Dinner"].Name,"Dinner",group,sideBatch,offset>0);}}
            date=date.AddDays(days);
        }
        return new(start,end,result.OrderBy(x=>x.Date).ThenBy(x=>x.Meal).ToList(),[]);
    }
}
