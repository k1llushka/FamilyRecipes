package ru.familyrecipes.app

import android.app.Application
import android.content.Context
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import kotlinx.coroutines.launch
import ru.familyrecipes.app.data.*
import java.time.LocalDate
import java.time.format.DateTimeFormatter

data class UiState(
    val loading: Boolean = false,
    val saving: Boolean = false,
    val busyMessage: String? = null,
    val error: String? = null,
    val toast: String? = null,
    val connected: Boolean? = null,

    val isAuthenticated: Boolean = false,
    val account: AccountDto = AccountDto(),
    val households: List<HouseholdChoiceDto> = emptyList(),
    val householdMembers: List<HouseholdMemberDto> = emptyList(),

    val members: List<FamilyMemberDto> = emptyList(),
    val categories: List<DishCategoryDto> = emptyList(),
    val dishes: List<DishDto> = emptyList(),
    val ingredients: List<CatalogIngredientDto> = emptyList(),
    val ingredientCategories: List<IngredientCategoryDto> = emptyList(),

    val plans: List<MenuPlanSummaryDto> = emptyList(),
    val selectedPlan: MenuPlanDetailDto? = null,
    val preview: MenuPreviewDto? = null,
    val regeneratePreview: MenuPreviewDto? = null,
    val menuNutrition: MenuNutritionDto? = null,

    val shoppingLists: List<PlanningListDto> = emptyList(),
    val pantry: List<PantryDto> = emptyList(),

    val budget: BudgetDto? = null,
    val budgetSummary: BudgetSummaryDto? = null,
    val nutrition: NutritionDto? = null,
    val rules: List<MenuRuleDto> = emptyList(),

    val importHistory: List<ImportHistoryItemDto> = emptyList(),
    val lastImport: ImportBatchDto? = null,
    val lastInviteToken: String? = null,

    val appearance: String = "system"
)

class AppViewModel(app: Application) : AndroidViewModel(app) {
    private val repo = AppRepository(app.applicationContext)
    private val prefs = app.applicationContext.getSharedPreferences("family_recipes_api", Context.MODE_PRIVATE)
    var state by mutableStateOf(UiState())
        private set

    init {
        val appearance = prefs.getString("appearance", "system") ?: "system"
        val authed = repo.hasSession()
        state = state.copy(appearance = appearance, isAuthenticated = authed)
        if (authed) {
            bootstrap()
        }
    }

    fun clearError() { state = state.copy(error = null) }
    fun consumeToast() { state = state.copy(toast = null) }
    fun setAppearance(value: String) {
        prefs.edit().putString("appearance", value).apply()
        state = state.copy(appearance = value)
    }

    private fun toast(msg: String) { state = state.copy(toast = msg) }
    private fun fail(t: Throwable) {
        val msg = ApiClient.readableError(t)
        state = state.copy(loading = false, saving = false, busyMessage = null, error = msg)
    }

    private fun launchBusy(message: String? = null, reload: Boolean = true, block: suspend () -> Unit) {
        viewModelScope.launch {
            state = state.copy(saving = true, busyMessage = message, error = null)
            try {
                block()
                state = state.copy(saving = false, busyMessage = null)
                if (reload) refreshAll(silent = true)
            } catch (t: Throwable) { fail(t) }
        }
    }

    fun bootstrap() = viewModelScope.launch {
        state = state.copy(loading = true, error = null)
        try {
            val account = repo.me()
            val households = account.households.ifEmpty { repo.households() }
            state = state.copy(account = account, households = households, isAuthenticated = true)
            refreshAll(silent = true)
            loadSettings(silent = true)
        } catch (t: Throwable) {
            repo.clearSession()
            state = UiState(appearance = state.appearance, error = "Сессия истекла. Войдите снова.")
        }
    }

    fun login(email: String, password: String) = viewModelScope.launch {
        if (!email.contains("@") || password.length < 8) {
            state = state.copy(error = "Введите email и пароль не короче 8 символов.")
            return@launch
        }
        state = state.copy(saving = true, busyMessage = "Вход…", error = null)
        try {
            repo.login(email, password)
            val account = repo.me()
            state = state.copy(isAuthenticated = true, account = account, households = account.households, saving = false, busyMessage = null)
            refreshAll(silent = true)
            loadSettings(silent = true)
        } catch (t: Throwable) { fail(t) }
    }

    fun register(email: String, password: String, displayName: String, householdName: String) = viewModelScope.launch {
        if (!email.contains("@") || password.length < 8 || displayName.isBlank() || householdName.isBlank()) {
            state = state.copy(error = "Заполните email, пароль (8+ символов), имя и название семьи.")
            return@launch
        }
        state = state.copy(saving = true, busyMessage = "Создание аккаунта…", error = null)
        try {
            repo.register(email, password, displayName, householdName)
            val account = repo.me()
            state = state.copy(isAuthenticated = true, account = account, households = account.households, saving = false, busyMessage = null)
            refreshAll(silent = true)
            loadSettings(silent = true)
        } catch (t: Throwable) { fail(t) }
    }

    fun logout() = viewModelScope.launch {
        state = state.copy(saving = true, busyMessage = "Выход…")
        try { repo.logout() } catch (_: Throwable) { repo.clearSession() }
        state = UiState(appearance = state.appearance)
    }

    fun switchHousehold(householdId: Int) = launchBusy("Переключаем семью…") {
        repo.switchHousehold(householdId)
        val account = repo.me()
        state = state.copy(account = account, households = account.households, selectedPlan = null, preview = null)
    }

    fun updateProfile(name: String) = launchBusy("Сохраняем имя…", reload = false) {
        repo.updateProfile(name)
        state = state.copy(account = state.account.copy(displayName = name.trim()))
        toast("Имя обновлено")
    }

    fun loadHouseholdMembers() = viewModelScope.launch {
        val hid = repo.session()?.householdId ?: return@launch
        try { state = state.copy(householdMembers = repo.householdMembers(hid)) } catch (t: Throwable) { state = state.copy(error = ApiClient.readableError(t)) }
    }

    fun refreshAll(silent: Boolean = false) = viewModelScope.launch {
        if (!repo.hasSession()) return@launch
        if (!silent) state = state.copy(loading = true, error = null)
        try {
            val members = repo.family()
            val categories = repo.categories()
            val dishes = repo.dishes()
            val ingredients = repo.ingredients()
            val ingredientCategories = repo.ingredientCategories()
            val plans = repo.plans()
            val shopping = repo.shoppingLists()
            val pantry = repo.pantry()
            val rules = repo.rules()
            val account = runCatching { repo.me() }.getOrDefault(state.account)
            state = state.copy(
                loading = false, connected = true, error = null,
                members = members, categories = categories, dishes = dishes,
                ingredients = ingredients, ingredientCategories = ingredientCategories,
                plans = plans, shoppingLists = shopping, pantry = pantry, rules = rules,
                account = account, households = account.households.ifEmpty { state.households }
            )
        } catch (t: Throwable) {
            if (!silent) fail(t) else state = state.copy(loading = false, connected = false)
        }
    }

    fun loadSettings(silent: Boolean = false) = viewModelScope.launch {
        try {
            val budget = repo.budget()
            val nutrition = repo.nutritionSettings()
            state = state.copy(budget = budget, nutrition = nutrition)
            val today = LocalDate.now()
            val from = today.withDayOfMonth(1).toString()
            val to = today.withDayOfMonth(today.lengthOfMonth()).toString()
            val summary = runCatching { repo.budgetSummary(from, to) }.getOrNull()
            if (summary != null) state = state.copy(budgetSummary = summary)
        } catch (t: Throwable) {
            if (!silent) state = state.copy(error = ApiClient.readableError(t))
        }
    }

    // Family
    fun addMember(name: String, breakfast: Double, lunch: Double, dinner: Double) = launchBusy("Сохраняем участника…") {
        require(name.isNotBlank()) { "Введите имя" }
        repo.addMember(FamilyMemberWriteDto(name.trim(), listOf(PortionInputDto("Breakfast", breakfast), PortionInputDto("Lunch", lunch), PortionInputDto("Dinner", dinner))))
        toast("Участник добавлен")
    }
    fun updateMember(id: Int, name: String, breakfast: Double, lunch: Double, dinner: Double) = launchBusy("Сохраняем изменения…") {
        repo.updateMember(id, FamilyMemberWriteDto(name.trim(), listOf(PortionInputDto("Breakfast", breakfast), PortionInputDto("Lunch", lunch), PortionInputDto("Dinner", dinner))))
        toast("Данные обновлены")
    }
    fun setMemberActive(id: Int, active: Boolean) = launchBusy { repo.setMemberActive(id, active) }
    fun deleteMember(id: Int) = launchBusy { repo.deleteMember(id); toast("Участник удалён") }

    // Dishes
    fun saveDish(input: DishWriteDto, id: Int? = null) = launchBusy("Сохраняем блюдо…") {
        if (id == null) repo.addDish(input) else repo.updateDish(id, input)
        toast("Блюдо сохранено")
    }
    fun deleteDish(id: Int) = launchBusy { repo.deleteDish(id); toast("Блюдо удалено") }
    fun setDishStatus(id: Int, status: String) = launchBusy { repo.setDishStatus(id, status) }
    fun bulkDeleteDishes(ids: List<Int>) = launchBusy("Удаляем блюда…") { repo.bulkDeleteDishes(ids); toast("Выбранные блюда обработаны") }
    fun clearAllDishes() = launchBusy("Очищаем каталог…") { repo.clearAllDishes(); toast("Каталог очищен") }

    // Menu
    fun generateMenu(from: LocalDate, to: LocalDate) = viewModelScope.launch {
        state = state.copy(saving = true, busyMessage = "Составляем меню…", error = null, preview = null)
        try {
            val preview = repo.generate(from.toString(), to.toString())
            state = state.copy(saving = false, busyMessage = null, preview = preview)
        } catch (t: Throwable) { fail(t) }
    }
    fun savePreview(name: String) = viewModelScope.launch {
        val preview = state.preview ?: return@launch
        state = state.copy(saving = true, busyMessage = "Сохраняем план…", error = null)
        try {
            val plan = repo.createPlan(name.ifBlank { "Меню семьи" }, preview.startDate, preview.endDate)
            state = state.copy(saving = false, busyMessage = null, preview = null)
            toast("План «${plan.name}» сохранён")
            refreshAll(silent = true)
        } catch (t: Throwable) { fail(t) }
    }
    fun openPlan(planId: Int) = viewModelScope.launch {
        if (planId <= 0) { state = state.copy(selectedPlan = null, menuNutrition = null); return@launch }
        state = state.copy(loading = true, error = null)
        try {
            val detail = repo.plan(planId)
            val nutrition = runCatching { repo.nutrition(planId) }.getOrNull()
            state = state.copy(loading = false, selectedPlan = detail, menuNutrition = nutrition)
        } catch (t: Throwable) { fail(t) }
    }
    fun closePlan() { state = state.copy(selectedPlan = null, menuNutrition = null, regeneratePreview = null) }
    fun regeneratePreview(planId: Int) = viewModelScope.launch {
        state = state.copy(saving = true, busyMessage = "Готовим новый вариант…", error = null)
        try { state = state.copy(saving = false, busyMessage = null, regeneratePreview = repo.regeneratePreview(planId)) }
        catch (t: Throwable) { fail(t) }
    }
    fun confirmRegeneration(planId: Int) = launchBusy("Пересобираем план…") {
        repo.regenerate(planId)
        state = state.copy(regeneratePreview = null)
        openPlan(planId)
        toast("Меню пересобрано")
    }
    fun cancelRegeneratePreview() { state = state.copy(regeneratePreview = null) }
    fun replaceEntry(planId: Int, entryId: Int, dishId: Int) = launchBusy("Заменяем блюдо…", reload = false) {
        repo.replaceEntry(planId, entryId, dishId)
        openPlan(planId)
        toast("Блюдо заменено")
    }
    fun setEntryLocked(planId: Int, entryId: Int, locked: Boolean) = launchBusy(reload = false) {
        repo.lockEntry(planId, entryId, locked)
        openPlan(planId)
    }
    fun deletePlan(planId: Int) = launchBusy("Удаляем план…") {
        repo.deletePlan(planId)
        if (state.selectedPlan?.id == planId) state = state.copy(selectedPlan = null)
        toast("План удалён")
    }

    // Shopping
    fun createShoppingList(name: String, start: LocalDate, end: LocalDate, menuPlanId: Int?) = launchBusy("Собираем список…") {
        repo.createShoppingList(ShoppingListCreateDto(name.ifBlank { "Список покупок" }, start.toString(), end.toString(), menuPlanId))
        toast("Список создан")
    }
    fun recalculateList(id: Int) = launchBusy("Пересчитываем…") { repo.recalculateList(id); toast("Список пересчитан") }
    fun deleteShoppingList(id: Int) = launchBusy { repo.deleteShoppingList(id); toast("Список удалён") }
    fun addManualItem(listId: Int, name: String, qty: Double, unit: String, price: Double?) = launchBusy {
        repo.addManualItem(listId, ManualShoppingItemInputDto(name.trim(), qty, unit.trim(), price))
        toast("Позиция добавлена")
    }
    fun updateManualItem(listId: Int, itemId: Int, name: String, qty: Double, unit: String, price: Double?, purchased: Boolean) = launchBusy {
        repo.updateManualItem(listId, itemId, ManualShoppingItemUpdateDto(name.trim(), qty, unit.trim(), price, purchased))
    }
    fun updateShoppingItem(item: PlanningListItemDto, available: Double? = null, purchased: Boolean? = null, actualPrice: Double? = item.actualPrice, note: String? = item.note) = launchBusy(reload = true) {
        val a = available ?: item.availableQuantity
        val p = purchased ?: item.isPurchased
        repo.updateShoppingItem(item.id, PlanningItemUpdateDto(a, a >= item.requiredQuantity, p, actualPrice, note))
    }
    fun deleteShoppingItem(id: Int) = launchBusy { repo.deleteShoppingItem(id) }
    fun copyShoppingList(id: Int, onCopied: (String) -> Unit) = viewModelScope.launch {
        try { onCopied(repo.copyShoppingList(id)) } catch (t: Throwable) { state = state.copy(error = ApiClient.readableError(t)) }
    }
    fun transferPurchasedToPantry(list: PlanningListDto) = launchBusy("Списываем в кладовую…") {
        val purchased = list.items.filter { it.isPurchased && it.purchaseQuantity > 0 && it.ingredientId != null }
        if (purchased.isEmpty()) { toast("Нет купленных товаров для списания"); return@launchBusy }
        purchased.forEach { item -> runCatching { repo.addPantry(PantryWriteDto(item.ingredientId!!, item.purchaseQuantity, item.unit)) } }
        toast("Купленные товары добавлены в кладовую")
    }

    // Pantry
    fun addPantry(ingredientId: Int, quantity: Double, unit: String, expiration: String?) = launchBusy { repo.addPantry(PantryWriteDto(ingredientId, quantity, unit, expiration)); toast("Добавлено в кладовую") }
    fun updatePantry(id: Int, ingredientId: Int, quantity: Double, unit: String, expiration: String?) = launchBusy { repo.updatePantry(id, PantryWriteDto(ingredientId, quantity, unit, expiration)) }
    fun deletePantry(id: Int) = launchBusy { repo.deletePantry(id) }

    // Settings
    fun saveBudget(monthly: Double?, weekly: Double?, currency: String) = launchBusy("Сохраняем бюджет…", reload = false) {
        val saved = repo.saveBudget(BudgetWriteDto(monthly, weekly, currency.ifBlank { "RUB" }.uppercase()))
        state = state.copy(budget = saved)
        loadSettings(silent = true)
        toast("Бюджет сохранён")
    }
    fun saveNutrition(input: NutritionWriteDto) = launchBusy("Сохраняем настройки…", reload = false) {
        val saved = repo.saveNutrition(input)
        state = state.copy(nutrition = saved)
        toast("Настройки питания сохранены")
    }
    fun loadBudgetSummary(from: LocalDate, to: LocalDate) = viewModelScope.launch {
        try { state = state.copy(budgetSummary = repo.budgetSummary(from.toString(), to.toString())) } catch (t: Throwable) { state = state.copy(error = ApiClient.readableError(t)) }
    }
    fun updateRule(mealTypeId: Int, duration: Int, monthly: Int, active: Boolean) = launchBusy {
        repo.updateRule(mealTypeId, MenuRuleUpdateDto(duration.coerceIn(1, 31), monthly.coerceIn(1, 31), active))
        toast("Правило обновлено")
    }
    fun loadImportHistory() = viewModelScope.launch {
        try { state = state.copy(importHistory = repo.importHistory()) } catch (_: Throwable) {}
    }
    fun importExcel(fileName: String, bytes: ByteArray) = viewModelScope.launch {
        state = state.copy(saving = true, busyMessage = "Импортируем файл…", error = null)
        try {
            val result = repo.importExcel(fileName, bytes)
            state = state.copy(saving = false, busyMessage = null, lastImport = result)
            toast(if (result.alreadyImported) "Эта книга уже была импортирована" else "Импорт завершён")
            refreshAll(silent = true)
            loadImportHistory()
        } catch (t: Throwable) { fail(t) }
    }
    fun inviteMember(email: String) = launchBusy("Создаём приглашение…", reload = false) {
        val hid = repo.session()?.householdId ?: error("Нет активного домохозяйства")
        val created = repo.invite(hid, email)
        state = state.copy(lastInviteToken = created.inviteToken)
        toast("Приглашение создано")
    }
    fun acceptInvite(token: String) = launchBusy("Принимаем приглашение…") {
        repo.acceptInvite(token)
        val account = repo.me()
        state = state.copy(account = account, households = account.households, lastInviteToken = null)
        toast("Приглашение принято")
    }
}
