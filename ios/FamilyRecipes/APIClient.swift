import Foundation
import Combine
import Security
import SwiftUI

// MARK: - HTTP plumbing

private struct AnyEncodable: Encodable {
    let encodeBody: (Encoder) throws -> Void
    init<T: Encodable>(_ value: T) { encodeBody = value.encode }
    func encode(to encoder: Encoder) throws { try encodeBody(encoder) }
}

struct HTTPFailure: LocalizedError {
    let status: Int
    let message: String
    var errorDescription: String? { message }
}

// MARK: - Keychain

private enum SessionKeychain {
    private static let service = Bundle.main.bundleIdentifier ?? "ru.familyrecipes.ios"
    private static let account = "familyrecipes.session"

    static func load() -> SessionCredentials? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return try? JSONDecoder().decode(SessionCredentials.self, from: data)
    }

    static func save(_ session: SessionCredentials) {
        guard let data = try? JSONEncoder().encode(session) else { return }
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
        var item = query
        item[kSecValueData as String] = data
        item[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        SecItemAdd(item as CFDictionary, nil)
    }

    static func clear() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
    }
}

// MARK: - Server configuration

/// The API address is a build-time setting, not a user-facing field: a family member should
/// never have to type a URL to see their menu. It lives in Info.plist under `APIBaseURL`
/// (set per build configuration) and can be overridden in DEBUG only.
enum ServerConfig {
    static var baseURL: URL {
        #if DEBUG
        if let override = UserDefaults.standard.string(forKey: "familyRecipes.debugAPIBaseURL"),
           let url = URL(string: override) {
            return url
        }
        #endif
        if let value = Bundle.main.object(forInfoDictionaryKey: "APIBaseURL") as? String,
           let url = URL(string: value), !value.isEmpty {
            return url
        }
        #if targetEnvironment(simulator)
        return URL(string: "http://127.0.0.1:5050/")!
        #else
        return URL(string: "http://192.168.0.6:5050/")!
        #endif
    }

    static func url(for path: String) -> URL {
        let cleanPath = path.hasPrefix("/") ? String(path.dropFirst()) : path
        if let url = URL(string: cleanPath, relativeTo: baseURL)?.absoluteURL {
            return url
        }
        return baseURL.appendingPathComponent(cleanPath)
    }
}

// MARK: - App model

@MainActor
final class AppModel: ObservableObject {

    // Data
    @Published var members: [FamilyMember] = []
    @Published var categories: [DishCategory] = []
    @Published var dishes: [Dish] = []
    @Published var plans: [MenuPlanSummary] = []
    @Published var lists: [PlanningList] = []
    @Published var pantry: [PantryItem] = []
    @Published var catalog: [CatalogIngredient] = []
    @Published var ingredientCategories: [IngredientCategory] = []
    @Published var rules: [MenuRule] = []

    // Menu flow
    @Published var preview: MenuPreview?
    @Published var selectedPlan: MenuPlanDetail?
    @Published var regeneratePreview: MenuPreview?

    // Settings
    @Published var budget: PlanningSettings?
    @Published var nutrition: PlanningSettings?
    @Published var budgetSummary: BudgetSummary?

    // Imports / invites
    @Published var importHistory: [ImportHistoryItem] = []
    @Published var lastImport: ImportBatch?
    @Published var lastInviteToken: String?

    // Account
    @Published var households: [HouseholdChoice] = []
    @Published var householdMembers: [HouseholdMember] = []
    @Published var displayName = ""
    @Published var email = ""
    @Published private(set) var selectedHouseholdId: Int?
    @Published private(set) var role = ""

    // UI state
    @Published var error: String?
    @Published var toast: String?
    @Published var isLoading = false
    @Published var busyMessage: String?
    @Published private(set) var isAuthenticated = false

    /// Appearance preference persisted between launches: "system" / "light" / "dark".
    /// Declared as a published property (not @AppStorage) so the root view reacts immediately
    /// when the user switches the theme in Settings.
    @Published var appearance: String {
        didSet { UserDefaults.standard.set(appearance, forKey: "familyRecipes.appearance") }
    }

    private var session: SessionCredentials?
    private var refreshTask: Task<SessionCredentials?, Never>?
    private let decoder = JSONDecoder()
    private let encoder = JSONEncoder()

    init() {
        session = SessionKeychain.load()
        isAuthenticated = session != nil
        selectedHouseholdId = session?.householdId
        role = session?.role ?? ""
        appearance = UserDefaults.standard.string(forKey: "familyRecipes.appearance") ?? "system"
    }

    var isOwner: Bool { role == "Owner" }
    var readyDishes: [Dish] { dishes.filter(\.isReady) }
    var activeMembers: [FamilyMember] { members.filter(\.isActive) }

    var preferredScheme: ColorScheme? {
        switch appearance {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }

    // MARK: Auth

    func bootstrap() async {
        guard session != nil else { return }
        do {
            try await loadAccount()
            await loadAll()
            await loadSettings()
        } catch {
            clearSession()
            self.error = "Сессия истекла — войдите снова."
        }
    }

    func login(email: String, password: String) async {
        let email = email.trimmed
        guard email.contains("@"), password.count >= 8 else {
            error = "Введите email и пароль не короче 8 символов."
            return
        }
        await run("Вход…") {
            let credentials: SessionCredentials = try await self.send(
                "api/auth/login", method: "POST",
                body: AuthInput(email: email, password: password), token: nil
            )
            self.store(credentials)
            try await self.loadAccount()
            await self.loadAll()
            await self.loadSettings()
        }
    }

    func register(email: String, password: String, displayName: String, householdName: String) async {
        guard email.contains("@"), password.count >= 8,
              !displayName.trimmed.isEmpty, !householdName.trimmed.isEmpty else {
            error = "Заполните email, пароль (8+ символов), имя и название семьи."
            return
        }
        await run("Создание аккаунта…") {
            let input = RegisterInput(
                email: email.trimmed, password: password,
                displayName: displayName.trimmed, householdName: householdName.trimmed
            )
            let credentials: SessionCredentials = try await self.send(
                "api/auth/register", method: "POST", body: input, token: nil
            )
            self.store(credentials)
            try await self.loadAccount()
            await self.loadAll()
            await self.loadSettings()
        }
    }

    func logout() async {
        if let current = session {
            let _: EmptyResponse? = try? await send(
                "api/auth/logout", method: "POST",
                body: RefreshInput(refreshToken: current.refreshToken, householdId: current.householdId),
                token: current.accessToken
            )
        }
        clearSession()
        members = []; categories = []; dishes = []; plans = []; lists = []
        pantry = []; catalog = []; ingredientCategories = []; rules = []
        preview = nil; selectedPlan = nil; regeneratePreview = nil
        budget = nil; nutrition = nil; budgetSummary = nil
        importHistory = []; lastImport = nil; lastInviteToken = nil
        households = []; householdMembers = []; displayName = ""; email = ""; role = ""
    }

    func switchHousehold(to householdId: Int) async {
        guard let current = session, current.householdId != householdId else { return }
        await run(nil) {
            let next: SessionCredentials = try await self.send(
                "api/auth/refresh", method: "POST",
                body: RefreshInput(refreshToken: current.refreshToken, householdId: householdId),
                token: nil
            )
            self.store(next)
            try await self.loadAccount()
            await self.loadAll()
            await self.loadSettings()
        }
    }

    func updateProfile(displayName: String) async {
        guard !displayName.trimmed.isEmpty else { error = "Имя не может быть пустым."; return }
        await run(nil) {
            let _: EmptyResponse = try await self.request(
                "api/auth/me", method: "PUT", body: UpdateProfileInput(displayName: displayName.trimmed)
            )
            try await self.loadAccount()
            self.flash("Имя обновлено")
        }
    }

    private func loadAccount() async throws {
        let account: AccountResponse = try await request("api/auth/me")
        displayName = account.displayName
        email = account.email
        households = account.households
        if let id = selectedHouseholdId {
            role = account.households.first { $0.id == id }?.role ?? role
        }
    }

    func loadHouseholdMembers() async {
        guard let householdId = selectedHouseholdId else { return }
        do {
            householdMembers = try await request("api/households/\(householdId)/members")
        } catch { self.error = error.localizedDescription }
    }

    // MARK: Bulk load

    func loadAll() async {
        isLoading = true
        defer { isLoading = false }
        do {
            async let m: [FamilyMember] = request("api/family-members")
            async let c: [DishCategory] = request("api/dishes/categories")
            async let d: [Dish] = request("api/dishes")
            async let p: [MenuPlanSummary] = request("api/menu-plans")
            async let l: [PlanningList] = request("api/planning/shopping-lists")
            async let pantryItems: [PantryItem] = request("api/planning/pantry")
            async let ingredients: [CatalogIngredient] = request("api/planning/ingredients")
            async let ingredientCats: [IngredientCategory] = request("api/planning/ingredients/categories")
            async let menuRules: [MenuRule] = request("api/menu/rules")

            members = try await m
            categories = try await c
            dishes = try await d
            plans = try await p
            lists = try await l
            pantry = try await pantryItems
            catalog = try await ingredients
            ingredientCategories = try await ingredientCats
            rules = try await menuRules
        } catch {
            self.error = error.localizedDescription
        }
    }

    // MARK: Menu

    func generate(from: Date, to: Date) async {
        await run("Составляем меню…") {
            self.preview = try await self.request(
                "api/menu/generate", method: "POST",
                body: GenerateMenuInput(startDate: from.apiDate, endDate: to.apiDate)
            )
        }
    }

    func savePreview(name: String) async {
        guard let preview else { return }
        await run("Сохраняем план…") {
            let plan: MenuPlanSummary = try await self.request(
                "api/menu-plans", method: "POST",
                body: CreateMenuInput(
                    name: name.trimmed.isEmpty ? "Меню семьи" : name.trimmed,
                    startDate: preview.startDate, endDate: preview.endDate
                )
            )
            self.preview = nil
            await self.loadAll()
            self.flash("План «\(plan.name)» сохранён")
        }
    }

    func loadPlan(_ id: Int) async {
        await run(nil) {
            self.selectedPlan = try await self.request("api/menu-plans/\(id)")
        }
    }

    func regeneratePreview(planId: Int) async {
        await run("Готовим новый вариант…") {
            self.regeneratePreview = try await self.request(
                "api/menu-plans/\(planId)/regenerate-preview", method: "POST"
            )
        }
    }

    func confirmRegeneration(planId: Int) async {
        await run("Пересобираем план…") {
            let _: EmptyResponse = try await self.request(
                "api/menu-plans/\(planId)/regenerate", method: "POST"
            )
            self.regeneratePreview = nil
            await self.loadAll()
            await self.loadPlan(planId)
            self.flash("Меню пересобрано")
        }
    }

    func deletePlan(_ id: Int) async {
        await run(nil) {
            let _: EmptyResponse = try await self.request("api/menu-plans/\(id)", method: "DELETE")
            if self.selectedPlan?.id == id { self.selectedPlan = nil }
            await self.loadAll()
            self.flash("План удалён")
        }
    }

    func setEntryLocked(planId: Int, entryId: Int, locked: Bool) async {
        await run(nil) {
            let _: EmptyResponse = try await self.request(
                "api/menu-plans/\(planId)/entries/\(entryId)/lock", method: "PATCH", body: locked
            )
            await self.loadPlan(planId)
        }
    }

    func nutrition(planId: Int) async -> NutritionSummary? {
        do {
            return try await request("api/menu-plans/\(planId)/nutrition")
        } catch {
            self.error = error.localizedDescription
            return nil
        }
    }

    // MARK: Family

    func addMember(name: String, breakfast: Decimal, lunch: Decimal, dinner: Decimal) async {
        guard !name.trimmed.isEmpty else { error = "Введите имя."; return }
        await run(nil) {
            let _: EmptyResponse = try await self.request(
                "api/family-members", method: "POST",
                body: FamilyMemberInput(name: name.trimmed, portions: [
                    PortionInput(mealType: "Breakfast", grams: breakfast),
                    PortionInput(mealType: "Lunch", grams: lunch),
                    PortionInput(mealType: "Dinner", grams: dinner)
                ])
            )
            await self.loadAll()
            self.flash("Участник добавлен")
        }
    }

    func updateMember(id: Int, name: String, breakfast: Decimal, lunch: Decimal, dinner: Decimal) async {
        guard !name.trimmed.isEmpty else { error = "Введите имя."; return }
        await run(nil) {
            let _: EmptyResponse = try await self.request(
                "api/family-members/\(id)", method: "PUT",
                body: FamilyMemberInput(name: name.trimmed, portions: [
                    PortionInput(mealType: "Breakfast", grams: breakfast),
                    PortionInput(mealType: "Lunch", grams: lunch),
                    PortionInput(mealType: "Dinner", grams: dinner)
                ])
            )
            await self.loadAll()
            self.flash("Данные обновлены")
        }
    }

    func setMemberActive(_ id: Int, active: Bool) async {
        await run(nil) {
            let _: EmptyResponse = try await self.request(
                "api/family-members/\(id)/active", method: "PATCH", body: active
            )
            await self.loadAll()
        }
    }

    func deleteMember(_ id: Int) async {
        await run(nil) {
            let _: EmptyResponse = try await self.request("api/family-members/\(id)", method: "DELETE")
            await self.loadAll()
            self.flash("Участник удалён")
        }
    }

    // MARK: Dishes

    func saveDish(_ input: DishWrite, id: Int?) async {
        await run("Сохраняем блюдо…") {
            if let id {
                let _: EmptyResponse = try await self.request("api/dishes/\(id)/recipe", method: "PUT", body: input)
            } else {
                let _: EmptyResponse = try await self.request("api/dishes", method: "POST", body: input)
            }
            await self.loadAll()
            self.flash("Блюдо сохранено")
        }
    }

    func setDishStatus(_ id: Int, status: String) async {
        await run(nil) {
            let _: EmptyResponse = try await self.request("api/dishes/\(id)/status", method: "PUT", body: status)
            await self.loadAll()
        }
    }

    func deleteDish(_ id: Int) async {
        await run(nil) {
            let _: EmptyResponse = try await self.request("api/dishes/\(id)", method: "DELETE")
            await self.loadAll()
            self.flash("Блюдо удалено")
        }
    }

    func bulkDeleteDishes(ids: [Int]) async {
        guard !ids.isEmpty else { return }
        await run("Удаляем выбранные блюда…") {
            let res: BulkDeleteResponse = try await self.request(
                "api/dishes/bulk-delete", method: "POST",
                body: BulkDeleteDishesInput(dishIds: ids)
            )
            await self.loadAll()
            self.flash("Удалено: \(res.deletedCount), в архиве: \(res.archivedCount)")
        }
    }

    func clearAllDishes() async {
        await run("Очищаем каталог блюд…") {
            let res: BulkDeleteResponse = try await self.request(
                "api/dishes/clear-all", method: "POST"
            )
            await self.loadAll()
            self.flash("Каталог очищен. Удалено: \(res.deletedCount), в архиве: \(res.archivedCount)")
        }
    }

    // MARK: Shopping

    func replaceEntryDish(planId: Int, entryId: Int, dishId: Int) async {
        await run("Заменяем блюдо…") {
            let _: EmptyResponse = try await self.request(
                "api/menu-plans/\(planId)/entries/\(entryId)/replace", method: "POST",
                body: ReplaceDishInput(dishId: dishId)
            )
            await self.loadPlan(planId)
            self.flash("Блюдо заменено")
        }
    }

    func createShoppingList(name: String, startDate: Date, endDate: Date, menuPlanId: Int?) async {
        await run("Готовим список покупок…") {
            let defaultName = menuPlanId != nil
                ? "Покупки на \(Fmt.shortRange(startDate.apiDate, endDate.apiDate))"
                : "Мой список покупок"
            let finalName = name.trimmed.isEmpty ? defaultName : name.trimmed
            let list: PlanningList = try await self.request(
                "api/planning/shopping-lists", method: "POST",
                body: ShoppingListCreate(
                    name: finalName,
                    startDate: startDate.apiDate,
                    endDate: endDate.apiDate,
                    menuPlanId: menuPlanId
                )
            )
            await self.loadAll()
            self.flash("Список «\(list.name)» готов")
        }
    }

    func createShoppingList(name: String, plan: MenuPlanSummary) async {
        let start = Date.fromApi(plan.startDate) ?? Date()
        let end = Date.fromApi(plan.endDate) ?? Date()
        await createShoppingList(name: name, startDate: start, endDate: end, menuPlanId: plan.id)
    }

    func previewShopping(planId: Int, from: String, to: String) async -> ShoppingPreview? {
        do {
            return try await request(
                "api/planning/shopping-lists/preview?menuPlanId=\(planId)&from=\(from)&to=\(to)"
            )
        } catch {
            self.error = error.localizedDescription
            return nil
        }
    }

    func addManualItem(listId: Int, name: String, quantity: Decimal, unit: String, unitPrice: Decimal?) async {
        guard !name.trimmed.isEmpty, quantity > 0, !unit.trimmed.isEmpty else {
            error = "Заполните название, количество и единицу."
            return
        }
        await run(nil) {
            let _: PlanningListItem = try await self.request(
                "api/planning/shopping-lists/\(listId)/items", method: "POST",
                body: ManualShoppingItemInput(name: name.trimmed, quantity: quantity, unit: unit.trimmed, unitPrice: unitPrice)
            )
            await self.loadAll()
            self.flash("Позиция добавлена")
        }
    }

    func updateManualItem(_ item: PlanningListItem, listId: Int, name: String, quantity: Decimal, unit: String, unitPrice: Decimal?, purchased: Bool) async {
        await run(nil) {
            let _: EmptyResponse = try await self.request(
                "api/planning/shopping-lists/\(listId)/items/\(item.id)", method: "PUT",
                body: ManualShoppingItemUpdate(name: name.trimmed, quantity: quantity, unit: unit.trimmed, unitPrice: unitPrice, isPurchased: purchased)
            )
            await self.loadAll()
        }
    }

    func updateItem(_ item: PlanningListItem, available: Decimal, purchased: Bool, price: Decimal?, note: String?) async {
        await run(nil) {
            let _: EmptyResponse = try await self.request(
                "api/planning/shopping-lists/items/\(item.id)", method: "PATCH",
                body: PlanningItemUpdate(
                    availableQuantity: available,
                    isAvailable: available >= item.requiredQuantity,
                    isPurchased: purchased,
                    actualPrice: price,
                    note: note?.trimmed.isEmpty == true ? nil : note?.trimmed
                )
            )
            await self.loadAll()
        }
    }

    func deleteItem(_ id: Int) async {
        await run(nil) {
            let _: EmptyResponse = try await self.request(
                "api/planning/shopping-lists/items/\(id)", method: "DELETE"
            )
            await self.loadAll()
        }
    }

    func recalculate(listId: Int) async {
        await run("Пересчитываем…") {
            let _: EmptyResponse = try await self.request(
                "api/planning/shopping-lists/\(listId)/recalculate", method: "POST"
            )
            await self.loadAll()
            self.flash("Список пересчитан")
        }
    }

    func transferPurchasedToPantry(listId: Int) async {
        guard let list = lists.first(where: { $0.id == listId }), let items = list.items else { return }
        let purchased = items.filter { $0.isPurchased && $0.purchaseQuantity > 0 }
        guard !purchased.isEmpty else {
            flash("Нет новых купленных товаров для списания")
            return
        }
        await run("Списываем в кладовую…") {
            for item in purchased {
                if let ingredientId = item.ingredientId {
                    let _: PantryItem = try await self.request(
                        "api/planning/pantry", method: "POST",
                        body: PantryWrite(
                            ingredientId: ingredientId,
                            quantity: item.purchaseQuantity,
                            unit: item.unit,
                            expirationDate: nil
                        )
                    )
                }
            }
            await self.loadAll()
            self.flash("Купленные товары добавлены в кладовую")
        }
    }

    func deleteList(_ id: Int) async {
        await run(nil) {
            let _: EmptyResponse = try await self.request("api/planning/shopping-lists/\(id)", method: "DELETE")
            await self.loadAll()
            self.flash("Список удалён")
        }
    }

    func copyText(listId: Int) async -> String? {
        do {
            let url = ServerConfig.url(for: "api/planning/shopping-lists/\(listId)/copy-text")
            var request = URLRequest(url: url)
            request.timeoutInterval = 30
            if let token = session?.accessToken {
                request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            }
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                throw HTTPFailure(status: (response as? HTTPURLResponse)?.statusCode ?? 0, message: "Не удалось получить текст списка.")
            }
            return String(data: data, encoding: .utf8)
        } catch {
            self.error = error.localizedDescription
            return nil
        }
    }

    // MARK: Pantry

    func addPantry(ingredientId: Int, quantity: Decimal, unit: String, expiration: String?) async {
        guard quantity > 0, !unit.trimmed.isEmpty else { error = "Укажите количество и единицу."; return }
        await run(nil) {
            let _: PantryItem = try await self.request(
                "api/planning/pantry", method: "POST",
                body: PantryWrite(ingredientId: ingredientId, quantity: quantity, unit: unit.trimmed, expirationDate: expiration)
            )
            await self.loadAll()
            self.flash("Добавлено в кладовую")
        }
    }

    func updatePantry(id: Int, ingredientId: Int, quantity: Decimal, unit: String, expiration: String?) async {
        await run(nil) {
            let _: EmptyResponse = try await self.request(
                "api/planning/pantry/\(id)", method: "PUT",
                body: PantryWrite(ingredientId: ingredientId, quantity: quantity, unit: unit.trimmed, expirationDate: expiration)
            )
            await self.loadAll()
        }
    }

    func deletePantry(id: Int) async {
        await run(nil) {
            let _: EmptyResponse = try await self.request("api/planning/pantry/\(id)", method: "DELETE")
            await self.loadAll()
        }
    }

    func setIngredientCategory(ingredientId: Int, categoryId: Int?) async {
        await run(nil) {
            let _: EmptyResponse = try await self.request(
                "api/planning/ingredients/\(ingredientId)/category", method: "PUT", body: categoryId
            )
            await self.loadAll()
        }
    }

    // MARK: Settings

    func loadSettings() async {
        do {
            async let b: PlanningSettings = request("api/planning/settings/budget")
            async let n: PlanningSettings = request("api/planning/settings/nutrition")
            budget = try await b
            nutrition = try await n
        } catch {
            self.error = error.localizedDescription
        }
    }

    func saveBudget(monthly: Decimal?, weekly: Decimal?, currency: String) async {
        await run(nil) {
            let _: PlanningSettings = try await self.request(
                "api/planning/settings/budget", method: "PUT",
                body: BudgetWrite(monthlyBudget: monthly, currency: currency.uppercased(), weeklyBudget: weekly)
            )
            await self.loadSettings()
            self.flash("Бюджет сохранён")
        }
    }

    func saveNutrition(_ input: NutritionWrite) async {
        await run(nil) {
            let _: PlanningSettings = try await self.request(
                "api/planning/settings/nutrition", method: "PUT", body: input
            )
            await self.loadSettings()
            self.flash("Настройки питания сохранены")
        }
    }

    func loadBudgetSummary(from: String, to: String) async {
        do {
            budgetSummary = try await request("api/planning/budget/summary?from=\(from)&to=\(to)")
        } catch {
            self.error = error.localizedDescription
        }
    }

    func updateRule(_ rule: MenuRule, duration: Int, monthly: Int, active: Bool) async {
        await run(nil) {
            let _: EmptyResponse = try await self.request(
                "api/menu/rules/\(rule.mealTypeId)", method: "PUT",
                body: MenuRuleInput(
                    preparationDurationDays: max(1, min(31, duration)),
                    maxMonthlyOccurrences: max(1, min(31, monthly)),
                    isActive: active
                )
            )
            await self.loadAll()
            self.flash("Правило обновлено")
        }
    }

    // MARK: Imports

    func importExcel(fileName: String, data: Data) async {
        await run("Разбираем книгу…") {
            var request = URLRequest(url: ServerConfig.url(for: "api/imports/excel"))
            request.httpMethod = "POST"
            request.timeoutInterval = 90
            guard let token = self.session?.accessToken else {
                throw HTTPFailure(status: 401, message: "Нет активной сессии.")
            }
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            let boundary = "Boundary-\(UUID().uuidString)"
            request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

            var body = Data()
            func append(_ text: String) { body.append(Data(text.utf8)) }
            append("--\(boundary)\r\n")
            append("Content-Disposition: form-data; name=\"file\"; filename=\"\(fileName)\"\r\n")
            append("Content-Type: application/vnd.openxmlformats-officedocument.spreadsheetml.sheet\r\n\r\n")
            body.append(data)
            append("\r\n--\(boundary)--\r\n")
            request.httpBody = body

            let (responseData, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse else {
                throw HTTPFailure(status: 0, message: "Сервер не ответил.")
            }
            guard (200..<300).contains(http.statusCode) else {
                let message = self.parseApiError(status: http.statusCode, data: responseData)
                throw HTTPFailure(status: http.statusCode, message: message)
            }
            self.lastImport = try self.decoder.decode(ImportBatch.self, from: responseData)
            await self.loadAll()
            self.flash(self.lastImport?.alreadyImported == true ? "Эта книга уже была импортирована" : "Импорт завершён")
        }
    }

    func loadImportHistory() async {
        do {
            importHistory = try await request("api/imports")
        } catch {
            self.error = error.localizedDescription
        }
    }

    // MARK: Invites

    func invite(email: String) async {
        guard let householdId = selectedHouseholdId else { return }
        guard email.contains("@") else { error = "Введите корректный email."; return }
        await run(nil) {
            let created: InviteCreated = try await self.request(
                "api/households/\(householdId)/invites", method: "POST",
                body: ["email": email.trimmed]
            )
            self.lastInviteToken = created.inviteToken
        }
    }

    func acceptInvite(token: String) async {
        await run(nil) {
            let _: EmptyResponse = try await self.request(
                "api/households/invites/accept", method: "POST",
                body: RefreshInput(refreshToken: token, householdId: nil)
            )
            try await self.loadAccount()
            await self.loadAll()
            self.flash("Приглашение принято")
        }
    }

    // MARK: Session

    private func store(_ credentials: SessionCredentials) {
        session = credentials
        isAuthenticated = true
        selectedHouseholdId = credentials.householdId
        role = credentials.role
        SessionKeychain.save(credentials)
    }

    private func clearSession() {
        session = nil
        isAuthenticated = false
        selectedHouseholdId = nil
        role = ""
        SessionKeychain.clear()
    }

    private func request<T: Decodable>(_ path: String, method: String = "GET", body: Encodable? = nil) async throws -> T {
        do {
            return try await send(path, method: method, body: body, token: session?.accessToken)
        } catch let failure as HTTPFailure where failure.status == 401 {
            guard let refreshed = await refreshSession() else { throw failure }
            return try await send(path, method: method, body: body, token: refreshed.accessToken)
        }
    }

    private func refreshSession() async -> SessionCredentials? {
        if let refreshTask { return await refreshTask.value }
        guard let current = session else { return nil }
        let task = Task { [weak self] () -> SessionCredentials? in
            guard let self else { return nil }
            do {
                let next: SessionCredentials = try await self.send(
                    "api/auth/refresh", method: "POST",
                    body: RefreshInput(refreshToken: current.refreshToken, householdId: current.householdId),
                    token: nil
                )
                self.store(next)
                return next
            } catch let failure as HTTPFailure {
                if [400, 401, 403].contains(failure.status) {
                    self.clearSession()
                }
                return nil
            } catch {
                return nil
            }
        }
        refreshTask = task
        let result = await task.value
        refreshTask = nil
        return result
    }

    private func send<T: Decodable>(_ path: String, method: String = "GET", body: Encodable? = nil, token: String?) async throws -> T {
        var request = URLRequest(url: ServerConfig.url(for: path))
        request.httpMethod = method
        request.timeoutInterval = 30
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let token { request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }
        if let body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try encoder.encode(AnyEncodable(body))
        }
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch let urlError as URLError {
            switch urlError.code {
            case .timedOut:
                throw HTTPFailure(status: 408, message: "Превышено время ожидания ответа от сервера (таймаут). Проверьте интернет-соединение.")
            case .notConnectedToInternet, .networkConnectionLost:
                throw HTTPFailure(status: 0, message: "Сетевое соединение потеряно. Проверьте подключение к сети.")
            case .cannotConnectToHost, .cannotFindHost:
                throw HTTPFailure(status: 0, message: "Не удалось подключиться к серверу. Убедитесь, что сервер запущен.")
            default:
                throw HTTPFailure(status: 0, message: "Ошибка сети: \(urlError.localizedDescription)")
            }
        } catch {
            throw HTTPFailure(status: 0, message: error.localizedDescription)
        }

        guard let http = response as? HTTPURLResponse else {
            throw HTTPFailure(status: 0, message: "Сервер вернул некорректный ответ.")
        }

        guard (200..<300).contains(http.statusCode) else {
            let message = parseApiError(status: http.statusCode, data: data)
            throw HTTPFailure(status: http.statusCode, message: message)
        }

        // Endpoints that answer 204/empty body: the caller asked for EmptyResponse, so no payload
        // is expected. Anything else must decode normally, so a broken contract fails loudly.
        if let empty = EmptyResponse() as? T { return empty }
        return try decoder.decode(T.self, from: data)
    }

    private func parseApiError(status: Int, data: Data) -> String {
        if let err = try? decoder.decode(APIError.self, from: data), let message = err.message, !message.isEmpty {
            return message
        }
        switch status {
        case 400: return "Некорректные данные в запросе. Проверьте заполненные поля."
        case 401: return "Сессия истекла. Войдите в аккаунт заново."
        case 403: return "У вас нет доступа к этой информации или действию."
        case 404: return "Запрошенный объект не найден."
        case 409: return "Не удалось выполнить операцию из-за конфликта данных."
        case 413: return "Файл слишком большой. Выберите файл меньшего размера."
        case 500: return "Внутренняя ошибка сервера (500). Попробуйте позже."
        default: return "Ошибка HTTP \(status)"
        }
    }

    // MARK: Helpers

    /// Wraps an async action with a busy indicator and consistent error surfacing.
    /// Network failures are shown as-is — they are never replaced with a timeout message.
    private func run(_ message: String?, _ action: @escaping () async throws -> Void) async {
        busyMessage = message
        if message == nil { isLoading = true }
        defer {
            busyMessage = nil
            isLoading = false
        }
        do {
            try await action()
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func flash(_ message: String) {
        toast = message
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_200_000_000)
            if self.toast == message { self.toast = nil }
        }
    }
}
