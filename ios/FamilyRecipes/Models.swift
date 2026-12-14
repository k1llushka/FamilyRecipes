import Foundation

// MARK: - Auth & account

struct SessionCredentials: Codable {
    let accessToken: String
    let refreshToken: String
    let expiresAt: String
    let householdId: Int
    let role: String
}

struct AuthInput: Codable { let email: String; let password: String }
struct RegisterInput: Codable {
    let email: String
    let password: String
    let displayName: String
    let householdName: String
}
struct RefreshInput: Codable { let refreshToken: String; let householdId: Int? }
struct UpdateProfileInput: Codable { let displayName: String }

struct HouseholdChoice: Codable, Identifiable, Hashable {
    let id: Int
    let name: String
    let role: String
}

struct AccountResponse: Codable {
    let id: Int
    let email: String
    let displayName: String
    let households: [HouseholdChoice]
}

struct HouseholdMember: Codable, Identifiable {
    var id: Int { userId }
    let userId: Int
    let email: String
    let displayName: String
    let role: String
    let joinedAt: String?
}

struct InviteCreated: Codable { let inviteToken: String; let expiresAt: String }

// MARK: - Family

struct MemberPortion: Codable, Identifiable {
    var id: Int { mealTypeId }
    let mealTypeId: Int
    /// Meal key coming from the server: "Breakfast" / "Lunch" / "Dinner".
    let mealType: String?
    let portionGrams: Decimal
}

struct DishMemberPortion: Codable, Identifiable {
    var id: Int { dishId }
    let dishId: Int
    let dish: String
    let portionGrams: Decimal
}

struct FamilyMember: Codable, Identifiable {
    let id: Int
    let name: String
    let isActive: Bool
    let portions: [MemberPortion]?
    let dishPortions: [DishMemberPortion]?

    func grams(for mealKey: String) -> Decimal? {
        portions?.first { ($0.mealType ?? "").caseInsensitiveCompare(mealKey) == .orderedSame }?.portionGrams
    }
}

struct PortionInput: Codable { let mealType: String; let grams: Decimal }
struct FamilyMemberInput: Codable { let name: String; let portions: [PortionInput] }

// MARK: - Dishes

struct DishCategory: Codable, Identifiable, Hashable {
    let id: Int
    let key: String?
    let name: String
    let isActive: Bool?
}

struct DishIngredient: Codable, Identifiable {
    /// Stable identity: ingredient id when known, otherwise the name+unit pair.
    /// `hashValue` is intentionally avoided because it is not stable between launches.
    var id: String { ingredientId.map { "id-\($0)" } ?? "name-\(name)-\(unit)" }
    let ingredientId: Int?
    let name: String
    let quantity: Decimal
    let unit: String
    let category: String?
}

struct DishStep: Codable, Identifiable {
    var id: Int { stepNumber }
    let stepNumber: Int
    let instruction: String
}

struct Dish: Codable, Identifiable {
    let id: Int
    let name: String
    let categoryId: Int
    let category: String?
    let description: String?
    let cookingTime: Int?
    let defaultPortionGrams: Decimal?
    let cookingLossPercent: Decimal?
    let status: String?
    let caloriesPer100Grams: Decimal?
    let proteinPer100Grams: Decimal?
    let fatPer100Grams: Decimal?
    let carbohydratesPer100Grams: Decimal?
    let isActive: Bool?
    let source: String?
    let ingredients: [DishIngredient]?
    let steps: [DishStep]?

    var isReady: Bool { status == "Ready" }
    var ingredientCount: Int { ingredients?.count ?? 0 }
    var stepCount: Int { steps?.count ?? 0 }
}

struct DishIngredientWrite: Codable {
    let name: String
    let quantity: Decimal
    let unit: String
}

struct DishWrite: Codable {
    let name: String
    let categoryId: Int
    let description: String?
    let cookingTime: Int?
    let defaultPortionGrams: Decimal?
    let source: String?
    let ingredients: [DishIngredientWrite]
    let steps: [String]
    let status: String
    let caloriesPer100Grams: Decimal?
    let proteinPer100Grams: Decimal?
    let fatPer100Grams: Decimal?
    let carbohydratesPer100Grams: Decimal?
}

// MARK: - Ingredients & pantry

struct CatalogIngredient: Codable, Identifiable, Hashable {
    let id: Int
    let name: String
    let defaultUnit: String
    let averagePrice: Decimal?
    let priceUnit: String?
    let isActive: Bool?
    let categoryId: Int?
    let category: String?
}

struct IngredientCategory: Codable, Identifiable, Hashable {
    let id: Int
    let name: String
    let sortOrder: Int?
}

struct IngredientRef: Codable {
    let id: Int?
    let name: String?
    let category: String?
}

struct PantryItem: Codable, Identifiable {
    let id: Int
    let ingredientId: Int
    let quantity: Decimal
    let unit: String
    let ingredient: IngredientRef?
    let expirationDate: String?

    var name: String { ingredient?.name ?? "Продукт \(ingredientId)" }
    var category: String? { ingredient?.category }
}

struct PantryWrite: Codable {
    let ingredientId: Int
    let quantity: Decimal
    let unit: String
    let expirationDate: String?
}

// MARK: - Menu

struct GenerateMenuInput: Codable { let startDate: String; let endDate: String }
struct CreateMenuInput: Codable { let name: String; let startDate: String; let endDate: String }

struct PlannedMemberPortion: Codable, Identifiable {
    var id: Int { familyMemberId }
    let familyMemberId: Int
    let name: String
    let grams: Decimal
}

struct PlannedDish: Codable, Identifiable {
    /// Saved entries have a database id; preview entries fall back to the natural key.
    var id: String { entryId.map { "entry-\($0)" } ?? "\(date)-\(dishId)-\(groupId ?? "")" }
    let entryId: Int?
    let date: String
    let meal: String
    let dish: String
    let dishId: Int
    let portionGramsPerPerson: Decimal
    let plannedServings: Decimal
    let groupId: String?
    let memberPortions: [PlannedMemberPortion]?
    let preparationBatchId: String?
    let isReheated: Bool?
    let isLocked: Bool?
    let category: String?
    let cookingTime: Int?
    let caloriesPer100Grams: Decimal?
    let proteinPer100Grams: Decimal?
    let fatPer100Grams: Decimal?
    let carbohydratesPer100Grams: Decimal?
    let ingredients: [DishIngredient]?
    let steps: [DishStep]?

    enum CodingKeys: String, CodingKey {
        case entryId = "id"
        case date, meal, dish, dishId, portionGramsPerPerson, plannedServings, groupId
        case memberPortions, preparationBatchId, isReheated, isLocked, category, cookingTime
        case caloriesPer100Grams, proteinPer100Grams, fatPer100Grams, carbohydratesPer100Grams
        case ingredients, steps
    }
}

struct MenuPreview: Codable {
    let startDate: String
    let endDate: String
    let entries: [PlannedDish]
    let warnings: [String]?
}

struct MenuPlanSummary: Codable, Identifiable {
    let id: Int
    let name: String
    let startDate: String
    let endDate: String
    let status: String
    let createdAt: String?
    let entryCount: Int?
    let entries: [PlannedDish]?
}

struct MenuPlanDetail: Codable, Identifiable {
    let id: Int
    let name: String
    let startDate: String
    let endDate: String
    let status: String
    let entryCount: Int?
    let entries: [PlannedDish]
}

struct MenuRule: Codable, Identifiable {
    var id: Int { mealTypeId }
    let mealTypeId: Int
    let key: String
    let name: String
    let preparationDurationDays: Int
    let maxMonthlyOccurrences: Int
    let isActive: Bool
    let isHouseholdOverride: Bool
}

struct MenuRuleInput: Codable {
    let preparationDurationDays: Int
    let maxMonthlyOccurrences: Int
    let isActive: Bool
}

// MARK: - Shopping

struct PlanningListItem: Codable, Identifiable {
    let id: Int
    let ingredientId: Int?
    let name: String
    let category: String?
    let requiredQuantity: Decimal
    let availableQuantity: Decimal
    let purchaseQuantity: Decimal
    let unit: String
    let estimatedPrice: Decimal?
    let actualPrice: Decimal?
    let isAvailable: Bool
    let isPurchased: Bool
    let isManual: Bool?
    let note: String?
}

struct PlanningList: Codable, Identifiable {
    let id: Int
    let name: String
    let startDate: String
    let endDate: String
    let totalEstimatedCost: Decimal?
    let totalActualCost: Decimal?
    let status: String
    let menuPlanId: Int?
    let items: [PlanningListItem]?

    var itemsToBuy: Int { items?.filter { $0.purchaseQuantity > 0 && !$0.isPurchased }.count ?? 0 }
    var purchasedCount: Int { items?.filter(\.isPurchased).count ?? 0 }
}

struct ReplaceDishInput: Codable {
    let dishId: Int
}

struct BulkDeleteDishesInput: Codable {
    let dishIds: [Int]
}

struct BulkDeleteResponse: Codable {
    let deletedCount: Int
    let archivedCount: Int
    let total: Int
}

struct ShoppingListCreate: Codable {
    let name: String
    let startDate: String
    let endDate: String
    let menuPlanId: Int?
}

struct ManualShoppingItemInput: Codable {
    let name: String
    let quantity: Decimal
    let unit: String
    let unitPrice: Decimal?
}

struct ManualShoppingItemUpdate: Codable {
    let name: String
    let quantity: Decimal
    let unit: String
    let unitPrice: Decimal?
    let isPurchased: Bool
}

struct PlanningItemUpdate: Codable {
    let availableQuantity: Decimal
    let isAvailable: Bool
    let isPurchased: Bool
    let actualPrice: Decimal?
    let note: String?
}

struct ShoppingPreview: Codable {
    let menuPlanId: Int
    let startDate: String
    let endDate: String
    let items: [ShoppingPreviewItem]
}

struct ShoppingPreviewItem: Codable, Identifiable {
    /// One ingredient may need several units (e.g. "г" and "шт"), so the pair is the real key.
    var id: String { "\(ingredientId)-\(unit)" }
    let ingredientId: Int
    let name: String
    let category: String?
    let requiredQuantity: Decimal
    let availableQuantity: Decimal
    let purchaseQuantity: Decimal
    let unit: String
    let estimatedPrice: Decimal?
    let isAvailable: Bool
}

// MARK: - Settings & budget

struct PlanningSettings: Codable {
    var monthlyBudget: Decimal?
    var weeklyBudget: Decimal?
    var currency: String?
    var isCaloriesEnabled: Bool?
    var isMacrosEnabled: Bool?
    var dailyCalorieTarget: Decimal?
    var proteinTarget: Decimal?
    var fatTarget: Decimal?
    var carbohydratesTarget: Decimal?
}

struct BudgetWrite: Codable {
    let monthlyBudget: Decimal?
    let currency: String
    let weeklyBudget: Decimal?
}

struct NutritionWrite: Codable {
    let isCaloriesEnabled: Bool
    let isMacrosEnabled: Bool
    let dailyCalorieTarget: Decimal?
    let proteinTarget: Decimal?
    let fatTarget: Decimal?
    let carbohydratesTarget: Decimal?
}

struct BudgetCategoryRow: Codable, Identifiable {
    var id: String { category }
    let category: String
    let estimatedCost: Decimal
    let actualCost: Decimal
    let unknownPriceItems: Int
}

struct BudgetSummary: Codable {
    let from: String
    let to: String
    let currency: String
    let monthlyBudget: Decimal?
    let estimatedCost: Decimal?
    let knownEstimatedSubtotal: Decimal
    let actualCost: Decimal
    let remainingBudget: Decimal?
    let forecastCost: Decimal?
    let unknownPriceItems: Int
    let isOverBudget: Bool
    let categories: [BudgetCategoryRow]
}

// MARK: - Nutrition

struct NutritionValue: Codable {
    let calories: Decimal?
    let protein: Decimal?
    let fat: Decimal?
    let carbohydrates: Decimal?
    let caloriesComplete: Bool
    let proteinComplete: Bool
    let fatComplete: Bool
    let carbohydratesComplete: Bool
}

struct NutritionMeal: Codable, Identifiable {
    var id: String { "\(meal)-\(dish)" }
    let meal: String
    let dish: String
    let perPerson: NutritionValue
}

struct NutritionDay: Codable, Identifiable {
    var id: String { date }
    let date: String
    let total: NutritionValue
    let meals: [NutritionMeal]
}

struct NutritionSummary: Codable {
    let from: String
    let to: String
    let total: NutritionValue
    let days: [NutritionDay]
}

// MARK: - Imports

struct ImportBatch: Codable {
    let batchId: Int
    let alreadyImported: Bool
    let scheduleRows: Int
    let compositionRows: Int
    let shoppingRows: Int
    let weeklyRows: Int
    let importedDishesCount: Int
    let readyDishesCount: Int
    let draftDishesCount: Int

    var id: Int { batchId }
}

struct ImportHistoryItem: Codable, Identifiable {
    let id: Int
    let sourceFile: String
    let sourceHash: String?
    let importedAt: String?
    let notes: String?
}

// MARK: - Open Food Facts

struct OpenFoodFactsProduct: Identifiable, Codable, Hashable {
    var id: String { code }
    let code: String
    let productName: String?
    let brands: String?
    let imageUrl: String?
    let categories: String?
    let ingredientsText: String?
    let nutriments: OpenFoodFactsNutriments?

    enum CodingKeys: String, CodingKey {
        case code
        case productName = "product_name"
        case brands
        case imageUrl = "image_front_url"
        case categories
        case ingredientsText = "ingredients_text"
        case nutriments
    }

    var displayName: String {
        let name = productName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !name.isEmpty { return name }
        return brands ?? "Без названия"
    }
}

struct OpenFoodFactsNutriments: Codable, Hashable {
    let energyKcal: Double?
    let proteins: Double?
    let fat: Double?
    let carbohydrates: Double?

    enum CodingKeys: String, CodingKey {
        case energyKcal = "energy-kcal_100g"
        case proteins = "proteins_100g"
        case fat = "fat_100g"
        case carbohydrates = "carbohydrates_100g"
    }
}

struct OpenFoodFactsSearchResponse: Codable {
    let products: [OpenFoodFactsProduct]?
}

// MARK: - Errors

struct APIError: Decodable, Error {
    let error: String?
    let title: String?
    let detail: String?
    var message: String? { error ?? detail ?? title }
}
struct EmptyResponse: Decodable {}

// MARK: - Helpers

extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}

extension Date {
    /// yyyy-MM-dd in UTC, matching the server's DateOnly JSON format.
    var apiDate: String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: self)
    }

    static func fromApi(_ iso: String) -> Date? {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: iso)
    }
}

extension Array where Element == PlannedDish {
    /// Groups entries by date while keeping chronological order.
    var byDate: [(date: String, entries: [PlannedDish])] {
        Dictionary(grouping: self, by: \.date)
            .map { (date: $0.key, entries: $0.value) }
            .sorted { $0.date < $1.date }
    }
}
