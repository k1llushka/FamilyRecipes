import Foundation
import Combine
import Security

private struct SessionCredentials: Codable {
    let accessToken: String
    let refreshToken: String
    let expiresAt: String
    let householdId: Int
    let role: String
}

private struct AuthInput: Codable { let email: String; let password: String }
private struct RegisterInput: Codable { let email: String; let password: String; let displayName: String; let householdName: String }
private struct RefreshInput: Codable { let refreshToken: String; let householdId: Int? }
private struct EmptyResponse: Decodable {}
private struct AnyEncodable: Encodable {
    let encodeBody: (Encoder) throws -> Void
    init<T: Encodable>(_ value: T) { encodeBody = value.encode }
    func encode(to encoder: Encoder) throws { try encodeBody(encoder) }
}
private struct HTTPFailure: LocalizedError { let status: Int; let message: String; var errorDescription: String? { message } }

private enum SessionKeychain {
    private static let service = Bundle.main.bundleIdentifier ?? "ru.familyrecipes.ios"
    private static let account = "familyrecipes.session"

    static func load() -> SessionCredentials? {
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
                                    kSecAttrService as String: service,
                                    kSecAttrAccount as String: account,
                                    kSecReturnData as String: true,
                                    kSecMatchLimit as String: kSecMatchLimitOne]
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return try? JSONDecoder().decode(SessionCredentials.self, from: data)
    }

    static func save(_ session: SessionCredentials) {
        guard let data = try? JSONEncoder().encode(session) else { return }
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
                                    kSecAttrService as String: service,
                                    kSecAttrAccount as String: account]
        SecItemDelete(query as CFDictionary)
        var item = query
        item[kSecValueData as String] = data
        item[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        SecItemAdd(item as CFDictionary, nil)
    }

    static func clear() {
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
                                    kSecAttrService as String: service,
                                    kSecAttrAccount as String: account]
        SecItemDelete(query as CFDictionary)
    }
}

@MainActor final class AppModel: ObservableObject {
    @Published var members: [FamilyMember] = []
    @Published var categories: [DishCategory] = []
    @Published var dishes: [Dish] = []
    @Published var plans: [MenuPlan] = []
    @Published var lists: [PlanningList] = []
    @Published var preview: MenuPreview?
    @Published var budget: PlanningSettings?
    @Published var nutrition: PlanningSettings?
    @Published var pantry: [PantryItem] = []
    @Published var catalog: [CatalogIngredient] = []
    @Published var lastInviteToken: String?
    @Published var lastImport: ImportBatch?
    @Published var households: [HouseholdChoice] = []
    @Published var displayName = ""
    @Published var email = ""
    @Published var error: String?
    @Published var isLoading = false
    private var session: SessionCredentials?
    @Published private(set) var isAuthenticated = false
    @Published private(set) var selectedHouseholdId: Int?

    @Published var apiBaseURL = UserDefaults.standard.string(forKey: "familyRecipes.apiBaseURL") ?? "http://localhost:5000/" {
        didSet { UserDefaults.standard.set(apiBaseURL, forKey: "familyRecipes.apiBaseURL") }
    }
    private var refreshTask: Task<SessionCredentials?, Never>?
    private var decoder: JSONDecoder { JSONDecoder() }
    init() {
        session = SessionKeychain.load()
        isAuthenticated = session != nil
        selectedHouseholdId = session?.householdId
    }

    func bootstrap() async {
        guard session != nil else { return }
        do {
            try await loadAccount()
            await loadHome()
            await loadSettings()
        } catch {
            clearSession()
            self.error = "Сессия истекла. Войдите снова."
        }
    }

    func login(email: String, password: String) async {
        guard !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, password.count >= 8 else {
            error = "Введите email и пароль длиной не менее 8 символов."
            return
        }
        isLoading = true
        defer { isLoading = false }
        do {
            let credentials: SessionCredentials = try await send("api/auth/login", method: "POST", body: AuthInput(email: email, password: password), token: nil)
            store(credentials)
            try await loadAccount()
            await loadHome()
            await loadSettings()
        } catch { self.error = error.localizedDescription }
    }

    func register(email: String, password: String, displayName: String, householdName: String) async {
        guard !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, password.count >= 8,
              !displayName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !householdName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            error = "Заполните email, пароль (не менее 8 символов), имя и название семьи."
            return
        }
        isLoading = true
        defer { isLoading = false }
        do {
            let input = RegisterInput(email: email, password: password, displayName: displayName, householdName: householdName)
            let credentials: SessionCredentials = try await send("api/auth/register", method: "POST", body: input, token: nil)
            store(credentials)
            try await loadAccount()
            await loadHome()
            await loadSettings()
        } catch { self.error = error.localizedDescription }
    }

    func logout() async {
        if let current = session {
            do {
                let _: EmptyResponse = try await send("api/auth/logout", method: "POST", body: RefreshInput(refreshToken: current.refreshToken, householdId: current.householdId), token: current.accessToken)
            } catch let failure as HTTPFailure where failure.status == 401 {
                if let refreshed = await refreshSession() {
                    do { let _: EmptyResponse = try await send("api/auth/logout", method: "POST", body: RefreshInput(refreshToken: refreshed.refreshToken, householdId: refreshed.householdId), token: refreshed.accessToken) } catch { }
                }
            } catch { }
        }
        clearSession()
        members = []; categories = []; dishes = []; plans = []; lists = []; preview = nil
        budget = nil; nutrition = nil; households = []; displayName = ""; email = ""
        pantry = []; catalog = []; lastInviteToken = nil; lastImport = nil
    }

    func switchHousehold(to householdId: Int) async {
        guard let current = session, current.householdId != householdId else { return }
        do {
            let next: SessionCredentials = try await send("api/auth/refresh", method: "POST", body: RefreshInput(refreshToken: current.refreshToken, householdId: householdId), token: nil)
            store(next)
            try await loadAccount()
            await loadHome()
            await loadSettings()
        } catch { self.error = error.localizedDescription }
    }

    private func store(_ credentials: SessionCredentials) {
        session = credentials
        isAuthenticated = true
        selectedHouseholdId = credentials.householdId
        SessionKeychain.save(credentials)
    }

    private func clearSession() {
        session = nil
        isAuthenticated = false
        selectedHouseholdId = nil
        SessionKeychain.clear()
    }

    private func loadAccount() async throws {
        let account: AccountResponse = try await request("api/auth/me")
        displayName = account.displayName
        email = account.email
        households = account.households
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
                let next: SessionCredentials = try await self.send("api/auth/refresh", method: "POST", body: RefreshInput(refreshToken: current.refreshToken, householdId: current.householdId), token: nil)
                self.store(next)
                return next
            } catch {
                self.clearSession()
                return nil
            }
        }
        refreshTask = task
        let result = await task.value
        refreshTask = nil
        return result
    }

    private func send<T: Decodable>(_ path: String, method: String = "GET", body: Encodable? = nil, token: String?) async throws -> T {
        guard let base = URL(string: apiBaseURL), let url = URL(string: path, relativeTo: base) else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.timeoutInterval = 25
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let token { request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }
        if let body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONEncoder().encode(AnyEncodable(body))
        }
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw URLError(.badServerResponse) }
        guard (200..<300).contains(http.statusCode) else {
            let message = (try? decoder.decode(APIError.self, from: data).error)
                ?? String(data: data, encoding: .utf8)
                ?? "HTTP \(http.statusCode)"
            throw HTTPFailure(status: http.statusCode, message: message)
        }
        if T.self == EmptyResponse.self { return EmptyResponse() as! T }
        return try decoder.decode(T.self, from: data)
    }

    func loadHome() async {
        isLoading = true; defer { isLoading = false }
        do {
            async let m: [FamilyMember] = request("api/family-members")
            async let c: [DishCategory] = request("api/dishes/categories")
            async let d: [Dish] = request("api/dishes")
            async let p: [MenuPlan] = request("api/menu-plans")
            async let l: [PlanningList] = request("api/planning/shopping-lists")
            async let pantryItems: [PantryItem] = request("api/planning/pantry")
            async let ingredients: [CatalogIngredient] = request("api/planning/ingredients")
            members = try await m; categories = try await c; dishes = try await d; plans = try await p; lists = try await l
            pantry = try await pantryItems; catalog = try await ingredients
        } catch { self.error = error.localizedDescription }
    }

    func generate(from: Date, to: Date) async { do { preview = try await request("api/menu/generate", method: "POST", body: GenerateMenuInput(startDate: from.apiDate, endDate: to.apiDate)) } catch { self.error = error.localizedDescription } }
    func savePreview(name: String) async { guard let preview else { return }; do { let _: MenuPlan = try await request("api/menu-plans", method: "POST", body: CreateMenuInput(name: name, startDate: preview.startDate, endDate: preview.endDate)); self.preview = nil; await loadHome() } catch { self.error = error.localizedDescription } }
    func addMember(name: String, breakfast: Decimal, lunch: Decimal, dinner: Decimal) async { do { let _: FamilyMember = try await request("api/family-members", method: "POST", body: FamilyMemberInput(name: name, portions: [.init(mealType: "Breakfast", grams: breakfast), .init(mealType: "Lunch", grams: lunch), .init(mealType: "Dinner", grams: dinner)])); await loadHome() } catch { self.error = error.localizedDescription } }
    func createShoppingList(name: String, planId: Int, from: String, to: String) async { do { let _: PlanningList = try await request("api/planning/shopping-lists", method: "POST", body: ShoppingListCreate(name: name, startDate: from, endDate: to, menuPlanId: planId)); await loadHome() } catch { self.error = error.localizedDescription } }
    func loadSettings() async { do { budget = try await request("api/planning/settings/budget"); nutrition = try await request("api/planning/settings/nutrition") } catch { self.error = error.localizedDescription } }
    func saveBudget(_ amount: Decimal?, currency: String) async { do { let _: PlanningSettings = try await request("api/planning/settings/budget", method: "PUT", body: BudgetWrite(monthlyBudget: amount, currency: currency)); await loadSettings() } catch { self.error = error.localizedDescription } }
    func saveNutrition(_ calories: Bool, _ macros: Bool) async { do { let _: PlanningSettings = try await request("api/planning/settings/nutrition", method: "PUT", body: NutritionWrite(isCaloriesEnabled: calories, isMacrosEnabled: macros, dailyCalorieTarget: nutrition?.dailyCalorieTarget, proteinTarget: nutrition?.proteinTarget, fatTarget: nutrition?.fatTarget, carbohydratesTarget: nutrition?.carbohydratesTarget)); await loadSettings() } catch { self.error = error.localizedDescription } }
    func updateMember(id: Int, name: String, breakfast: Decimal, lunch: Decimal, dinner: Decimal) async { do { let _: EmptyResponse = try await request("api/family-members/\(id)", method: "PUT", body: FamilyMemberInput(name: name, portions: [.init(mealType: "Breakfast", grams: breakfast), .init(mealType: "Lunch", grams: lunch), .init(mealType: "Dinner", grams: dinner)])); await loadHome() } catch { self.error = error.localizedDescription } }
    func saveDish(_ input: DishWrite, id: Int?) async { do { if let id { let _: EmptyResponse = try await request("api/dishes/\(id)/recipe", method: "PUT", body: input) } else { let _: EmptyResponse = try await request("api/dishes", method: "POST", body: input) }; await loadHome() } catch { self.error = error.localizedDescription } }
    func addPantry(ingredientId: Int, quantity: Decimal, unit: String) async { do { let _: PantryItem = try await request("api/planning/pantry", method: "POST", body: PantryWrite(ingredientId: ingredientId, quantity: quantity, unit: unit)); await loadHome() } catch { self.error = error.localizedDescription } }
    func deletePantry(id: Int) async { do { let _: EmptyResponse = try await request("api/planning/pantry/\(id)", method: "DELETE"); await loadHome() } catch { self.error = error.localizedDescription } }
    func regenerate(planId: Int) async { do { let _: EmptyResponse = try await request("api/menu-plans/\(planId)/regenerate", method: "POST"); await loadHome() } catch { self.error = error.localizedDescription } }
    func invite(email: String) async { guard let householdId = selectedHouseholdId else { return }; do { let created: InviteCreated = try await request("api/households/\(householdId)/invites", method: "POST", body: InviteWrite(email: email)); lastInviteToken = created.inviteToken } catch { self.error = error.localizedDescription } }
    func acceptInvite(token: String) async { do { let _: EmptyResponse = try await request("api/households/invites/accept", method: "POST", body: RefreshInput(refreshToken: token, householdId: nil)); try await loadAccount(); await loadHome() } catch { self.error = error.localizedDescription } }
    func importExcel(fileName: String, data: Data) async {
        guard let base = URL(string: apiBaseURL), let url = URL(string: "api/imports/excel", relativeTo: base), let token = session?.accessToken else { error = "Нет сессии для импорта."; return }
        var request = URLRequest(url: url); request.httpMethod = "POST"; request.timeoutInterval = 60
        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        var body = Data()
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(fileName)\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: application/vnd.openxmlformats-officedocument.spreadsheetml.sheet\r\n\r\n".data(using: .utf8)!)
        body.append(data)
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body
        do {
            let (responseData, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                error = String(data: responseData, encoding: .utf8) ?? "Импорт отклонён"
                return
            }
            lastImport = try decoder.decode(ImportBatch.self, from: responseData)
            await loadHome()
        } catch { self.error = error.localizedDescription }
    }
}

private struct ShoppingListCreate: Codable { let name: String; let startDate: String; let endDate: String; let menuPlanId: Int }
private struct BudgetWrite: Codable { let monthlyBudget: Decimal?; let currency: String; let weeklyBudget: Decimal? = nil }
private struct NutritionWrite: Codable { let isCaloriesEnabled: Bool; let isMacrosEnabled: Bool; let dailyCalorieTarget: Decimal?; let proteinTarget: Decimal?; let fatTarget: Decimal?; let carbohydratesTarget: Decimal? }

extension Date {
    var apiDate: String {
        let formatter = DateFormatter(); formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX"); formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: self)
    }
}
