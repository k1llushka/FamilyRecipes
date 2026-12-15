"""Patch Create in PlanningShoppingController so its response matches the GET projection.

The iOS client decodes the POST response into PlanningList/PlanningListItem, where
`name` is required. The old projection omitted name/category/isManual, so creating
a shopping list from a menu plan failed to decode on the device.
"""
import io

PATH = "FamilyRecipes.Api/Controllers/PlanningShoppingController.cs"

OLD = (
    "        db.PlanningShoppingLists.Add(list);await db.SaveChangesAsync(ct);\n"
    "        return CreatedAtAction(nameof(Get),new{id=list.Id},new{id=list.Id,name=list.Name,startDate=list.StartDate,endDate=list.EndDate,totalEstimatedCost=list.TotalEstimatedCost,status=list.Status,items=list.Items.Select(i=>new{id=i.Id,ingredientId=i.IngredientId,requiredQuantity=i.RequiredQuantity,availableQuantity=i.AvailableQuantity,purchaseQuantity=i.PurchaseQuantity,unit=i.Unit,estimatedPrice=i.EstimatedPrice,isAvailable=i.IsAvailable,isPurchased=i.IsPurchased,note=i.Note})});\n"
)

NEW = (
    "        db.PlanningShoppingLists.Add(list);await db.SaveChangesAsync(ct);\n"
    "        // Mirror the GET projection: the client decodes this payload into the same DTO, and\n"
    "        // `name`/`category` are required there, so the created list must carry them too.\n"
    "        var savedItems=await db.PlanningShoppingListItems.AsNoTracking().Include(x=>x.Ingredient).ThenInclude(x=>x!.Category).Where(x=>x.ShoppingListId==list.Id).OrderBy(x=>x.Ingredient!.Name).ToListAsync(ct);\n"
    "        return CreatedAtAction(nameof(Get),new{id=list.Id},new{id=list.Id,name=list.Name,startDate=list.StartDate,endDate=list.EndDate,totalEstimatedCost=list.TotalEstimatedCost,totalActualCost=list.TotalActualCost,status=list.Status,menuPlanId=list.MenuPlanId,items=savedItems.Select(i=>new{id=i.Id,ingredientId=i.IngredientId,name=i.Ingredient!.Name,category=i.Ingredient.Category==null?null:i.Ingredient.Category.Name,requiredQuantity=i.RequiredQuantity,availableQuantity=i.AvailableQuantity,purchaseQuantity=i.PurchaseQuantity,unit=i.Unit,estimatedPrice=i.EstimatedPrice,actualPrice=i.ActualPrice,isAvailable=i.IsAvailable,isPurchased=i.IsPurchased,isManual=i.IsManual,note=i.Note})});\n"
)

with io.open(PATH, encoding="utf-8", newline="") as handle:
    source = handle.read()

if OLD not in source:
    raise SystemExit("target snippet not found - aborting")

with io.open(PATH, "w", encoding="utf-8", newline="") as handle:
    handle.write(source.replace(OLD, NEW, 1))

print("patched", PATH)
