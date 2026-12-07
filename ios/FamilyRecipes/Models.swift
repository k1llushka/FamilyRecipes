import Foundation

struct PortionInput: Codable { let mealType: String; let grams: Decimal }
struct FamilyMemberInput: Codable { let name: String; let portions: [PortionInput] }
struct FamilyMember: Codable, Identifiable { let id: Int; let name: String; let isActive: Bool; let portions: [MemberPortion]?; let dishPortions:[DishMemberPortion]? }
struct DishMemberPortion: Codable { let dishId:Int;let dish:String;let portionGrams:Decimal }
struct MemberPortion: Codable { let mealTypeId: Int; let mealType: String?; let portionGrams: Decimal }
struct DishCategory: Codable, Identifiable { let id: Int; let key: String; let name: String; var isActive: Bool }
struct DishIngredient: Codable { let id:Int?; let ingredientId:Int?; let name:String; let quantity:Decimal; let unit:String }
struct DishStep: Codable { let stepNumber:Int; let instruction:String }
struct Dish: Codable, Identifiable { let id: Int; let name: String; let categoryId: Int; let description: String?; let cookingTime: Int?; let defaultPortionGrams: Decimal?; let cookingLossPercent: Decimal?; let status: String?; let caloriesPer100Grams: Decimal?; let proteinPer100Grams: Decimal?; let fatPer100Grams: Decimal?; let carbohydratesPer100Grams: Decimal?; let ingredients:[DishIngredient]?; let steps:[DishStep]? }
struct DishWrite: Codable { let name:String; let categoryId:Int; let description:String?; let cookingTime:Int?; let defaultPortionGrams:Decimal?; let source:String; let ingredients:[DishIngredientWrite]; let steps:[String]; let status:String }
struct DishIngredientWrite: Codable { let name:String; let quantity:Decimal; let unit:String }
struct PantryItem: Codable, Identifiable { let id:Int; let ingredientId:Int; let quantity:Decimal; let unit:String; let ingredient:IngredientRef? }
struct IngredientRef: Codable { let id:Int?; let name:String? }
struct PantryWrite: Codable { let ingredientId:Int; let quantity:Decimal; let unit:String }
struct CatalogIngredient: Codable, Identifiable { let id:Int; let name:String; let defaultUnit:String }
struct InviteWrite: Codable { let email:String }
struct InviteCreated: Codable { let inviteToken:String; let expiresAt:String }
struct ImportBatch: Codable { let batchId:Int; let alreadyImported:Bool; let incompleteDishes:Int? }
struct PlanningListItem: Codable, Identifiable { let id:Int; let name:String; let requiredQuantity:Decimal; let availableQuantity:Decimal; let purchaseQuantity:Decimal; let unit:String; let estimatedPrice:Decimal?; let isPurchased:Bool }
struct GenerateMenuInput: Codable { let startDate: String; let endDate: String }
struct PlannedMemberPortion: Codable { let familyMemberId:Int;let name:String;let grams:Decimal }
struct PlannedDish: Codable, Identifiable { var id: String { "\(date)-\(dishId)-\(groupId)" }; let date: String; let meal: String; let dish: String; let dishId: Int; let portionGramsPerPerson: Decimal; let plannedServings: Decimal; let groupId: String; let memberPortions:[PlannedMemberPortion]?;let preparationBatchId:String?;let isReheated:Bool? }
struct MenuPreview: Codable { let startDate: String; let endDate: String; let entries: [PlannedDish]; let warnings: [String] }
struct CreateMenuInput: Codable { let name: String; let startDate: String; let endDate: String }
struct MenuPlan: Codable, Identifiable { let id: Int; let name: String; let startDate: String; let endDate: String; let status: String }
struct PlanningList: Codable, Identifiable { let id: Int; let name: String; let startDate: String; let endDate: String; let totalEstimatedCost: Decimal?; let totalActualCost: Decimal?; let status: String; let items:[PlanningListItem]? }
struct PlanningSettings: Codable { var monthlyBudget: Decimal?; var weeklyBudget:Decimal?;var currency: String?; var isCaloriesEnabled: Bool?; var isMacrosEnabled: Bool?; var dailyCalorieTarget:Decimal?;var proteinTarget:Decimal?;var fatTarget:Decimal?;var carbohydratesTarget:Decimal? }
struct APIError: Codable, Error { let error: String }
struct HouseholdChoice: Codable, Identifiable { let id: Int; let name: String; let role: String }
struct AccountResponse: Codable { let id: Int; let email: String; let displayName: String; let households: [HouseholdChoice] }
