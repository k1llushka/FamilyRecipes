package ru.familyrecipes.app.data

import android.content.Context
import okhttp3.MediaType.Companion.toMediaTypeOrNull
import okhttp3.MultipartBody
import okhttp3.RequestBody.Companion.toRequestBody

class AppRepository(private val context: Context) {
    private val api get() = ApiClient.api(context)

    fun baseUrl(): String = ApiClient.baseUrl(context)
    fun setBaseUrl(url: String) = ApiClient.setBaseUrl(context, url)
    fun hasSession(): Boolean = ApiClient.hasSession(context)
    fun session(): AuthSessionDto? = ApiClient.session(context)
    fun clearSession() = ApiClient.clearSession(context)

    suspend fun login(email: String, password: String): AuthSessionDto = api.login(LoginInput(email.trim(), password)).also { ApiClient.saveSession(context, it) }
    suspend fun register(email: String, password: String, displayName: String, householdName: String): AuthSessionDto =
        api.register(RegisterInput(email.trim(), password, displayName.trim(), householdName.trim())).also { ApiClient.saveSession(context, it) }
    suspend fun logout() {
        val s = session() ?: return
        runCatching { api.logout(RefreshInput(s.refreshToken, s.householdId)) }
        clearSession()
    }
    suspend fun switchHousehold(householdId: Int): AuthSessionDto {
        val s = session() ?: error("Сессия не найдена")
        return api.refresh(RefreshInput(s.refreshToken, householdId)).also { ApiClient.saveSession(context, it) }
    }
    suspend fun me() = api.me()
    suspend fun updateProfile(name: String) = api.updateMe(UpdateProfileInput(name.trim()))
    suspend fun households() = api.households()
    suspend fun householdMembers(householdId: Int) = api.householdMembers(householdId)
    suspend fun invite(householdId: Int, email: String) = api.invite(householdId, InviteInput(email.trim()))
    suspend fun acceptInvite(token: String) = api.acceptInvite(RefreshInput(token, null))

    suspend fun family() = api.family()
    suspend fun addMember(input: FamilyMemberWriteDto) = api.addMember(input)
    suspend fun updateMember(id: Int, input: FamilyMemberWriteDto) = api.updateMember(id, input)
    suspend fun setMemberActive(id: Int, active: Boolean) = api.setMemberActive(id, active)
    suspend fun deleteMember(id: Int) = api.deleteMember(id)

    suspend fun categories() = api.dishCategories()
    suspend fun dishes() = api.dishes()
    suspend fun ingredients() = api.ingredients()
    suspend fun ingredientCategories() = api.ingredientCategories()
    suspend fun addDish(input: DishWriteDto) = api.addDish(input).close()
    suspend fun updateDish(id: Int, input: DishWriteDto) = api.updateDish(id, input)
    suspend fun deleteDish(id: Int) = api.deleteDish(id)
    suspend fun setDishStatus(id: Int, status: String) = api.setDishStatus(id, status)
    suspend fun bulkDeleteDishes(ids: List<Int>) = api.bulkDeleteDishes(mapOf("dishIds" to ids)).close()
    suspend fun clearAllDishes() = api.clearAllDishes().close()

    suspend fun rules() = api.rules()
    suspend fun updateRule(mealTypeId: Int, input: MenuRuleUpdateDto) = api.updateRule(mealTypeId, input)
    suspend fun generate(from: String, to: String) = api.generate(GenerateMenuInputDto(from, to))
    suspend fun plans() = api.plans()
    suspend fun plan(id: Int) = api.plan(id)
    suspend fun createPlan(name: String, from: String, to: String) = api.createPlan(CreateMenuInputDto(name.trim(), from, to))
    suspend fun regeneratePreview(planId: Int) = api.regeneratePreview(planId)
    suspend fun regenerate(planId: Int) = api.regenerate(planId)
    suspend fun replaceEntry(planId: Int, entryId: Int, dishId: Int) = api.replaceEntry(planId, entryId, ReplaceDishInputDto(dishId))
    suspend fun lockEntry(planId: Int, entryId: Int, locked: Boolean) = api.lockEntry(planId, entryId, locked)
    suspend fun deletePlan(id: Int) = api.deletePlan(id)
    suspend fun nutrition(planId: Int, from: String? = null, to: String? = null) = api.nutrition(planId, from, to)

    suspend fun shoppingLists() = api.shoppingLists()
    suspend fun createShoppingList(input: ShoppingListCreateDto) = api.createShoppingList(input)
    suspend fun recalculateList(id: Int) = api.recalculate(id)
    suspend fun addManualItem(listId: Int, input: ManualShoppingItemInputDto) = api.addManualItem(listId, input)
    suspend fun updateManualItem(listId: Int, itemId: Int, input: ManualShoppingItemUpdateDto) = api.updateManualItem(listId, itemId, input)
    suspend fun updateShoppingItem(id: Int, input: PlanningItemUpdateDto) = api.updateShoppingItem(id, input)
    suspend fun deleteShoppingItem(id: Int) = api.deleteShoppingItem(id)
    suspend fun deleteShoppingList(id: Int) = api.deleteShoppingList(id)
    suspend fun copyShoppingList(id: Int): String = api.copyShoppingList(id).string()

    suspend fun pantry() = api.pantry()
    suspend fun addPantry(input: PantryWriteDto) = api.addPantry(input)
    suspend fun updatePantry(id: Int, input: PantryWriteDto) = api.updatePantry(id, input)
    suspend fun deletePantry(id: Int) = api.deletePantry(id)

    suspend fun budget() = api.budget()
    suspend fun saveBudget(input: BudgetWriteDto) = api.saveBudget(input)
    suspend fun nutritionSettings() = api.nutritionSettings()
    suspend fun saveNutrition(input: NutritionWriteDto) = api.saveNutrition(input)
    suspend fun budgetSummary(from: String, to: String) = api.budgetSummary(from, to)

    suspend fun importHistory() = api.importHistory()
    suspend fun importExcel(fileName: String, bytes: ByteArray): ImportBatchDto {
        val part = MultipartBody.Part.createFormData(
            "file",
            fileName,
            bytes.toRequestBody("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet".toMediaTypeOrNull())
        )
        return api.importExcel(part)
    }
}
