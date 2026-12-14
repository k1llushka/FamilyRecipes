package ru.familyrecipes.app.data

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

// Auth
@Serializable data class LoginInput(val email: String, val password: String)
@Serializable data class RegisterInput(val email: String, val password: String, val displayName: String, val householdName: String)
@Serializable data class RefreshInput(val refreshToken: String, val householdId: Int? = null)
@Serializable data class UpdateProfileInput(val displayName: String)
@Serializable data class AuthSessionDto(val accessToken: String, val refreshToken: String, val expiresAt: String, val householdId: Int, val role: String)
@Serializable data class HouseholdChoiceDto(val id: Int, val name: String, val role: String)
@Serializable data class AccountDto(val id: Int = 0, val email: String = "", val displayName: String = "", val households: List<HouseholdChoiceDto> = emptyList())
@Serializable data class HouseholdMemberDto(val userId: Int, val email: String = "", val displayName: String = "", val role: String = "", val joinedAt: String? = null)
@Serializable data class InviteInput(val email: String)
@Serializable data class InviteCreatedDto(val inviteToken: String = "", val expiresAt: String = "")

// Family
@Serializable data class PortionInputDto(val mealType: String, val grams: Double)
@Serializable data class FamilyMemberPortionDto(val mealTypeId: Int = 0, val mealType: String? = null, val portionGrams: Double = 0.0)
@Serializable data class MemberDishPortionDto(val dishId: Int = 0, val dish: String = "", val portionGrams: Double = 0.0)
@Serializable data class FamilyMemberDto(
    val id: Int,
    val name: String,
    val isActive: Boolean = true,
    val portions: List<FamilyMemberPortionDto> = emptyList(),
    val dishPortions: List<MemberDishPortionDto> = emptyList()
)
@Serializable data class FamilyMemberWriteDto(val name: String, val portions: List<PortionInputDto>)

// Catalog / dishes
@Serializable data class DishCategoryDto(val id: Int, val key: String? = null, val name: String, val isActive: Boolean? = true)
@Serializable data class IngredientCategoryDto(val id: Int, val name: String, val sortOrder: Int = 0)
@Serializable data class CatalogIngredientDto(
    val id: Int,
    val name: String,
    val defaultUnit: String = "",
    val averagePrice: Double? = null,
    val priceUnit: String? = null,
    val isActive: Boolean? = true,
    val categoryId: Int? = null,
    val category: String? = null
)
@Serializable data class DishIngredientDto(val ingredientId: Int? = null, val name: String = "", val quantity: Double = 0.0, val unit: String = "", val category: String? = null)
@Serializable data class DishStepDto(val stepNumber: Int = 0, val instruction: String = "")
@Serializable data class DishDto(
    val id: Int,
    val name: String,
    val categoryId: Int = 0,
    val category: String? = null,
    val description: String? = null,
    val cookingTime: Int? = null,
    val defaultPortionGrams: Double? = null,
    val cookingLossPercent: Double? = null,
    val status: String? = null,
    val caloriesPer100Grams: Double? = null,
    val proteinPer100Grams: Double? = null,
    val fatPer100Grams: Double? = null,
    val carbohydratesPer100Grams: Double? = null,
    val isActive: Boolean? = true,
    val source: String? = null,
    val ingredients: List<DishIngredientDto> = emptyList(),
    val steps: List<DishStepDto> = emptyList()
) {
    val isReady: Boolean get() = status == "Ready"
}
@Serializable data class DishIngredientWriteDto(val name: String, val quantity: Double, val unit: String)
@Serializable data class DishWriteDto(
    val name: String,
    val categoryId: Int,
    val description: String? = null,
    val cookingTime: Int? = null,
    val defaultPortionGrams: Double? = null,
    val caloriesPer100Grams: Double? = null,
    val proteinPer100Grams: Double? = null,
    val fatPer100Grams: Double? = null,
    val carbohydratesPer100Grams: Double? = null,
    val source: String? = "Android",
    val ingredients: List<DishIngredientWriteDto> = emptyList(),
    val steps: List<String> = emptyList(),
    val cookingLossPercent: Double? = null,
    val status: String = "NeedsCompletion"
)

// Menu
@Serializable data class PlannedMemberPortionDto(val familyMemberId: Int = 0, val name: String = "", val grams: Double = 0.0)
@Serializable data class PlannedDishDto(
    @SerialName("id") val entryId: Int? = null,
    val date: String = "",
    val mealTypeId: Int = 0,
    val meal: String = "",
    val dishId: Int = 0,
    val dish: String = "",
    val portionGramsPerPerson: Double = 0.0,
    val plannedServings: Double = 0.0,
    val groupId: String? = null,
    val preparationBatchId: String? = null,
    val isReheated: Boolean = false,
    val isLocked: Boolean = false,
    val category: String? = null,
    val cookingTime: Int? = null,
    val caloriesPer100Grams: Double? = null,
    val proteinPer100Grams: Double? = null,
    val fatPer100Grams: Double? = null,
    val carbohydratesPer100Grams: Double? = null,
    val ingredients: List<DishIngredientDto>? = null,
    val steps: List<DishStepDto>? = null,
    val memberPortions: List<PlannedMemberPortionDto> = emptyList()
)
@Serializable data class MenuPreviewDto(val startDate: String = "", val endDate: String = "", val entries: List<PlannedDishDto> = emptyList(), val warnings: List<String> = emptyList())
@Serializable data class MenuPlanSummaryDto(val id: Int, val name: String, val startDate: String = "", val endDate: String = "", val status: String = "", val createdAt: String? = null, val entryCount: Int? = null, val entries: List<PlannedDishDto>? = null)
@Serializable data class MenuPlanDetailDto(val id: Int, val name: String, val startDate: String = "", val endDate: String = "", val status: String = "", val createdAt: String? = null, val entryCount: Int? = null, val entries: List<PlannedDishDto> = emptyList())
@Serializable data class GenerateMenuInputDto(val startDate: String, val endDate: String)
@Serializable data class CreateMenuInputDto(val name: String, val startDate: String, val endDate: String)
@Serializable data class ReplaceDishInputDto(val dishId: Int)
@Serializable data class MenuRuleDto(val mealTypeId: Int, val key: String = "", val name: String = "", val preparationDurationDays: Int = 1, val maxMonthlyOccurrences: Int = 1, val isActive: Boolean = true, val isHouseholdOverride: Boolean = false)
@Serializable data class MenuRuleUpdateDto(val preparationDurationDays: Int, val maxMonthlyOccurrences: Int, val isActive: Boolean)

// Shopping
@Serializable data class PlanningListItemDto(
    val id: Int,
    val ingredientId: Int? = null,
    val name: String = "",
    val category: String? = null,
    val requiredQuantity: Double = 0.0,
    val availableQuantity: Double = 0.0,
    val purchaseQuantity: Double = 0.0,
    val unit: String = "",
    val estimatedPrice: Double? = null,
    val actualPrice: Double? = null,
    val isAvailable: Boolean = false,
    val isPurchased: Boolean = false,
    val isManual: Boolean = false,
    val note: String? = null
)
@Serializable data class PlanningListDto(
    val id: Int,
    val name: String,
    val startDate: String = "",
    val endDate: String = "",
    val totalEstimatedCost: Double? = null,
    val totalActualCost: Double? = null,
    val status: String = "",
    val menuPlanId: Int? = null,
    val items: List<PlanningListItemDto> = emptyList()
)
@Serializable data class ShoppingListCreateDto(val name: String, val startDate: String, val endDate: String, val menuPlanId: Int? = null)
@Serializable data class PlanningItemUpdateDto(val availableQuantity: Double, val isAvailable: Boolean, val isPurchased: Boolean, val actualPrice: Double? = null, val note: String? = null)
@Serializable data class ManualShoppingItemInputDto(val name: String, val quantity: Double, val unit: String, val unitPrice: Double? = null)
@Serializable data class ManualShoppingItemUpdateDto(val name: String, val quantity: Double, val unit: String, val unitPrice: Double? = null, val isPurchased: Boolean)

// Pantry
@Serializable data class IngredientRefDto(val id: Int? = null, val name: String? = null, val category: String? = null)
@Serializable data class PantryDto(
    val id: Int,
    val ingredientId: Int = 0,
    val quantity: Double = 0.0,
    val unit: String = "",
    val ingredient: IngredientRefDto? = null,
    val expirationDate: String? = null
) {
    val displayName: String get() = ingredient?.name ?: "Продукт $ingredientId"
    val category: String? get() = ingredient?.category
}
@Serializable data class PantryWriteDto(val ingredientId: Int, val quantity: Double, val unit: String, val expirationDate: String? = null)

// Settings / budget
@Serializable data class BudgetDto(val id: Int = 0, val monthlyBudget: Double? = null, val weeklyBudget: Double? = null, val currency: String = "RUB")
@Serializable data class BudgetWriteDto(val monthlyBudget: Double? = null, val weeklyBudget: Double? = null, val currency: String = "RUB")
@Serializable data class NutritionDto(
    val id: Int = 0,
    val isCaloriesEnabled: Boolean = false,
    val isMacrosEnabled: Boolean = false,
    val dailyCalorieTarget: Double? = null,
    val proteinTarget: Double? = null,
    val fatTarget: Double? = null,
    val carbohydratesTarget: Double? = null
)
@Serializable data class NutritionWriteDto(
    val isCaloriesEnabled: Boolean,
    val isMacrosEnabled: Boolean,
    val dailyCalorieTarget: Double? = null,
    val proteinTarget: Double? = null,
    val fatTarget: Double? = null,
    val carbohydratesTarget: Double? = null
)
@Serializable data class BudgetCategoryDto(val category: String = "", val estimatedCost: Double = 0.0, val actualCost: Double = 0.0, val unknownPriceItems: Int = 0)
@Serializable data class BudgetSummaryDto(
    val from: String = "",
    val to: String = "",
    val currency: String = "RUB",
    val monthlyBudget: Double? = null,
    val estimatedCost: Double? = null,
    val knownEstimatedSubtotal: Double = 0.0,
    val actualCost: Double = 0.0,
    val remainingBudget: Double? = null,
    val forecastCost: Double? = null,
    val unknownPriceItems: Int = 0,
    val isOverBudget: Boolean = false,
    val categories: List<BudgetCategoryDto> = emptyList()
)

// Nutrition summary (menu)
@Serializable data class NutritionValueDto(
    val calories: Double? = null,
    val protein: Double? = null,
    val fat: Double? = null,
    val carbohydrates: Double? = null,
    val caloriesComplete: Boolean = false,
    val proteinComplete: Boolean = false,
    val fatComplete: Boolean = false,
    val carbohydratesComplete: Boolean = false
)
@Serializable data class NutritionMealDto(val meal: String = "", val dish: String = "", val perPerson: NutritionValueDto = NutritionValueDto())
@Serializable data class NutritionDayDto(val date: String = "", val total: NutritionValueDto = NutritionValueDto(), val meals: List<NutritionMealDto> = emptyList())
@Serializable data class MenuNutritionDto(val from: String = "", val to: String = "", val total: NutritionValueDto = NutritionValueDto(), val days: List<NutritionDayDto> = emptyList())

// Import
@Serializable data class ImportBatchDto(
    val batchId: Int = 0,
    val alreadyImported: Boolean = false,
    val scheduleRows: Int = 0,
    val compositionRows: Int = 0,
    val shoppingRows: Int = 0,
    val weeklyRows: Int = 0,
    val importedDishesCount: Int = 0,
    val readyDishesCount: Int = 0,
    val draftDishesCount: Int = 0,
    val incompleteDishes: Int = 0
)
@Serializable data class ImportHistoryItemDto(val id: Int, val sourceFile: String = "", val sourceHash: String? = null, val importedAt: String? = null, val notes: String? = null)

@Serializable data class ApiErrorDto(val error: String? = null, val title: String? = null, val detail: String? = null) {
    val message: String? get() = error ?: detail ?: title
}
