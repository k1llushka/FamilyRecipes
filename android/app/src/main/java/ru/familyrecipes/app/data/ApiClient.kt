package ru.familyrecipes.app.data

import android.content.Context
import android.net.Uri
import kotlinx.serialization.encodeToString
import kotlinx.serialization.json.Json
import okhttp3.Authenticator
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.MultipartBody
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import okhttp3.Response
import okhttp3.Route
import retrofit2.HttpException
import retrofit2.Retrofit
import retrofit2.converter.kotlinx.serialization.asConverterFactory
import retrofit2.http.Body
import retrofit2.http.DELETE
import retrofit2.http.GET
import retrofit2.http.PATCH
import retrofit2.http.POST
import retrofit2.http.PUT
import retrofit2.http.Path
import retrofit2.http.Query
import java.io.IOException
import java.util.concurrent.TimeUnit

interface FamilyRecipesApi {
    // Auth
    @POST("api/auth/login") suspend fun login(@Body input: LoginInput): AuthSessionDto
    @POST("api/auth/register") suspend fun register(@Body input: RegisterInput): AuthSessionDto
    @POST("api/auth/refresh") suspend fun refresh(@Body input: RefreshInput): AuthSessionDto
    @POST("api/auth/logout") suspend fun logout(@Body input: RefreshInput): okhttp3.ResponseBody
    @GET("api/auth/me") suspend fun me(): AccountDto
    @PUT("api/auth/me") suspend fun updateMe(@Body input: UpdateProfileInput)

    // Households
    @GET("api/households") suspend fun households(): List<HouseholdChoiceDto>
    @GET("api/households/{id}/members") suspend fun householdMembers(@Path("id") id: Int): List<HouseholdMemberDto>
    @POST("api/households/{id}/invites") suspend fun invite(@Path("id") id: Int, @Body input: InviteInput): InviteCreatedDto
    @POST("api/households/invites/accept") suspend fun acceptInvite(@Body input: RefreshInput)

    // Family members
    @GET("api/family-members") suspend fun family(): List<FamilyMemberDto>
    @POST("api/family-members") suspend fun addMember(@Body input: FamilyMemberWriteDto): FamilyMemberDto
    @PUT("api/family-members/{id}") suspend fun updateMember(@Path("id") id: Int, @Body input: FamilyMemberWriteDto)
    @PATCH("api/family-members/{id}/active") suspend fun setMemberActive(@Path("id") id: Int, @Body active: Boolean)
    @DELETE("api/family-members/{id}") suspend fun deleteMember(@Path("id") id: Int)

    // Dishes/catalog
    @GET("api/dishes/categories") suspend fun dishCategories(): List<DishCategoryDto>
    @GET("api/dishes") suspend fun dishes(@Query("categoryId") categoryId: Int? = null): List<DishDto>
    @POST("api/dishes") suspend fun addDish(@Body input: DishWriteDto): okhttp3.ResponseBody
    @PUT("api/dishes/{id}/recipe") suspend fun updateDish(@Path("id") id: Int, @Body input: DishWriteDto)
    @PUT("api/dishes/{id}/status") suspend fun setDishStatus(@Path("id") id: Int, @Body status: String)
    @DELETE("api/dishes/{id}") suspend fun deleteDish(@Path("id") id: Int)
    @retrofit2.http.HTTP(method = "POST", path = "api/dishes/bulk-delete", hasBody = true)
    suspend fun bulkDeleteDishes(@Body input: Map<String, List<Int>>): okhttp3.ResponseBody
    @POST("api/dishes/clear-all") suspend fun clearAllDishes(): okhttp3.ResponseBody

    @GET("api/planning/ingredients") suspend fun ingredients(): List<CatalogIngredientDto>
    @GET("api/planning/ingredients/categories") suspend fun ingredientCategories(): List<IngredientCategoryDto>

    // Menu
    @GET("api/menu/rules") suspend fun rules(): List<MenuRuleDto>
    @PUT("api/menu/rules/{mealTypeId}") suspend fun updateRule(@Path("mealTypeId") mealTypeId: Int, @Body input: MenuRuleUpdateDto)
    @POST("api/menu/generate") suspend fun generate(@Body input: GenerateMenuInputDto): MenuPreviewDto
    @GET("api/menu-plans") suspend fun plans(@Query("from") from: String? = null, @Query("to") to: String? = null): List<MenuPlanSummaryDto>
    @GET("api/menu-plans/{id}") suspend fun plan(@Path("id") id: Int): MenuPlanDetailDto
    @POST("api/menu-plans") suspend fun createPlan(@Body input: CreateMenuInputDto): MenuPlanSummaryDto
    @POST("api/menu-plans/{planId}/regenerate-preview") suspend fun regeneratePreview(@Path("planId") planId: Int): MenuPreviewDto
    @POST("api/menu-plans/{planId}/regenerate") suspend fun regenerate(@Path("planId") planId: Int)
    @POST("api/menu-plans/{planId}/entries/{entryId}/replace") suspend fun replaceEntry(@Path("planId") planId: Int, @Path("entryId") entryId: Int, @Body input: ReplaceDishInputDto)
    @PATCH("api/menu-plans/{planId}/entries/{entryId}/lock") suspend fun lockEntry(@Path("planId") planId: Int, @Path("entryId") entryId: Int, @Body locked: Boolean)
    @DELETE("api/menu-plans/{id}") suspend fun deletePlan(@Path("id") id: Int)
    @GET("api/menu-plans/{planId}/nutrition") suspend fun nutrition(@Path("planId") planId: Int, @Query("from") from: String? = null, @Query("to") to: String? = null): MenuNutritionDto

    // Shopping
    @GET("api/planning/shopping-lists") suspend fun shoppingLists(): List<PlanningListDto>
    @POST("api/planning/shopping-lists") suspend fun createShoppingList(@Body input: ShoppingListCreateDto): PlanningListDto
    @POST("api/planning/shopping-lists/{id}/recalculate") suspend fun recalculate(@Path("id") id: Int)
    @POST("api/planning/shopping-lists/{id}/items") suspend fun addManualItem(@Path("id") id: Int, @Body input: ManualShoppingItemInputDto): PlanningListItemDto
    @PUT("api/planning/shopping-lists/{listId}/items/{itemId}") suspend fun updateManualItem(@Path("listId") listId: Int, @Path("itemId") itemId: Int, @Body input: ManualShoppingItemUpdateDto)
    @PATCH("api/planning/shopping-lists/items/{id}") suspend fun updateShoppingItem(@Path("id") id: Int, @Body input: PlanningItemUpdateDto)
    @DELETE("api/planning/shopping-lists/items/{id}") suspend fun deleteShoppingItem(@Path("id") id: Int)
    @DELETE("api/planning/shopping-lists/{id}") suspend fun deleteShoppingList(@Path("id") id: Int)
    @GET("api/planning/shopping-lists/{id}/copy-text") suspend fun copyShoppingList(@Path("id") id: Int, @Query("onlyNeeded") onlyNeeded: Boolean = true): okhttp3.ResponseBody

    // Pantry
    @GET("api/planning/pantry") suspend fun pantry(): List<PantryDto>
    @POST("api/planning/pantry") suspend fun addPantry(@Body input: PantryWriteDto): PantryDto
    @PUT("api/planning/pantry/{id}") suspend fun updatePantry(@Path("id") id: Int, @Body input: PantryWriteDto)
    @DELETE("api/planning/pantry/{id}") suspend fun deletePantry(@Path("id") id: Int)

    // Settings/budget/imports
    @GET("api/planning/settings/budget") suspend fun budget(): BudgetDto
    @PUT("api/planning/settings/budget") suspend fun saveBudget(@Body input: BudgetWriteDto): BudgetDto
    @GET("api/planning/settings/nutrition") suspend fun nutritionSettings(): NutritionDto
    @PUT("api/planning/settings/nutrition") suspend fun saveNutrition(@Body input: NutritionWriteDto): NutritionDto
    @GET("api/planning/budget/summary") suspend fun budgetSummary(@Query("from") from: String, @Query("to") to: String): BudgetSummaryDto
    @GET("api/imports") suspend fun importHistory(): List<ImportHistoryItemDto>
    @retrofit2.http.Multipart
    @POST("api/imports/excel")
    suspend fun importExcel(@retrofit2.http.Part file: MultipartBody.Part): ImportBatchDto
}

object ApiClient {
    private const val PREFS = "family_recipes_api"
    private const val URL_KEY = "base_url"
    const val DEFAULT_URL = "https://familyrecipes-api.onrender.com/"
    private val json = Json { ignoreUnknownKeys = true; explicitNulls = false; coerceInputValues = true }
    private val refreshLock = Any()

    @Volatile private var cachedUrl: String? = null
    @Volatile private var cachedApi: FamilyRecipesApi? = null

    private fun normalized(url: String): String {
        val trimmed = url.trim().ifBlank { DEFAULT_URL }
        val withSlash = if (trimmed.endsWith("/")) trimmed else "$trimmed/"
        require(withSlash.startsWith("https://") || withSlash.startsWith("http://10.0.2.2")) {
            "Используйте HTTPS адрес сервера. HTTP разрешён только для эмулятора (10.0.2.2)."
        }
        return withSlash
    }

    fun baseUrl(context: Context): String {
        val prefs = context.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val saved = prefs.getString(URL_KEY, null)
        val resolved = if (saved.isNullOrBlank()) DEFAULT_URL else runCatching { normalized(saved) }.getOrDefault(DEFAULT_URL)
        // Migrate old emulator/local default from previous Android build to production API.
        if (resolved == "http://10.0.2.2:5050/" || resolved == "http://localhost:5050/") {
            prefs.edit().putString(URL_KEY, DEFAULT_URL).apply()
            cachedUrl = null; cachedApi = null
            return DEFAULT_URL
        }
        return resolved
    }

    fun setBaseUrl(context: Context, value: String) {
        val norm = normalized(value)
        context.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString(URL_KEY, norm).apply()
        synchronized(this) { cachedUrl = null; cachedApi = null }
    }

    fun hasSession(context: Context): Boolean = SessionStore.load(context, json) != null
    fun session(context: Context): AuthSessionDto? = SessionStore.load(context, json)
    fun clearSession(context: Context) = SessionStore.clear(context)
    fun saveSession(context: Context, session: AuthSessionDto) = SessionStore.save(context, json, session)

    fun api(context: Context): FamilyRecipesApi {
        val app = context.applicationContext
        val url = baseUrl(app)
        synchronized(this) {
            if (cachedApi != null && cachedUrl == url) return cachedApi!!
            val client = OkHttpClient.Builder()
                .connectTimeout(15, TimeUnit.SECONDS)
                .readTimeout(35, TimeUnit.SECONDS)
                .writeTimeout(35, TimeUnit.SECONDS)
                .retryOnConnectionFailure(true)
                .addInterceptor { chain ->
                    val original = chain.request()
                    val path = original.url.encodedPath
                    val isAuth = path.endsWith("/api/auth/login") || path.endsWith("/api/auth/register") || path.endsWith("/api/auth/refresh")
                    val session = if (isAuth) null else SessionStore.load(app, json)
                    val req = original.newBuilder().apply {
                        if (session != null) header("Authorization", "Bearer ${session.accessToken}")
                        header("Accept", "application/json")
                    }.build()
                    chain.proceed(req)
                }
                .authenticator(TokenAuthenticator(app, json))
                .build()
            val retrofit = Retrofit.Builder().baseUrl(url).client(client)
                .addConverterFactory(json.asConverterFactory("application/json; charset=UTF-8".toMediaType()))
                .build()
            cachedApi = retrofit.create(FamilyRecipesApi::class.java)
            cachedUrl = url
            return cachedApi!!
        }
    }

    fun readableError(error: Throwable): String = when (error) {
        is HttpException -> {
            val body = runCatching { error.response()?.errorBody()?.string() }.getOrNull().orEmpty()
            val parsed = runCatching { json.decodeFromString<ApiErrorDto>(body) }.getOrNull()
            val message = parsed?.message?.takeIf { it.isNotBlank() }
            when (error.code()) {
                400 -> message ?: "Проверьте введённые данные."
                401 -> "Сессия истекла. Войдите снова."
                403 -> "Недостаточно прав для этого действия."
                404 -> "Данные не найдены. Проверьте адрес сервера."
                409 -> message ?: "Не удалось выполнить действие из-за конфликта данных."
                413 -> "Файл слишком большой."
                in 500..599 -> "Ошибка сервера (${error.code()}). Попробуйте позже."
                else -> message ?: "Ошибка запроса (${error.code()})."
            }
        }
        is IOException -> {
            val detail = error.localizedMessage?.takeIf { it.isNotBlank() }?.let { ": $it" } ?: ""
            "Нет связи с сервером$detail"
        }
        else -> error.message?.takeIf { it.isNotBlank() } ?: "Не удалось выполнить запрос."
    }

    private class TokenAuthenticator(private val context: Context, private val json: Json) : Authenticator {
        override fun authenticate(route: Route?, response: Response): Request? {
            if (responseCount(response) >= 2) return null
            val failed = response.request.header("Authorization")?.removePrefix("Bearer ") ?: return null
            synchronized(refreshLock) {
                val current = SessionStore.load(context, json) ?: return null
                if (current.accessToken != failed) {
                    return response.request.newBuilder().header("Authorization", "Bearer ${current.accessToken}").build()
                }
                val refreshed = runCatching { refreshBlocking(current) }.getOrNull() ?: run {
                    SessionStore.clear(context)
                    return null
                }
                SessionStore.save(context, json, refreshed)
                return response.request.newBuilder().header("Authorization", "Bearer ${refreshed.accessToken}").build()
            }
        }

        private fun refreshBlocking(current: AuthSessionDto): AuthSessionDto? {
            val url = baseUrl(context) + "api/auth/refresh"
            val body = json.encodeToString(RefreshInput(current.refreshToken, current.householdId))
                .toRequestBody("application/json; charset=UTF-8".toMediaType())
            val req = Request.Builder().url(url).post(body).header("Accept", "application/json").build()
            OkHttpClient.Builder().connectTimeout(10, TimeUnit.SECONDS).readTimeout(20, TimeUnit.SECONDS).build()
                .newCall(req).execute().use { resp ->
                    if (!resp.isSuccessful) return null
                    val text = resp.body?.string() ?: return null
                    return json.decodeFromString<AuthSessionDto>(text)
                }
        }

        private fun responseCount(response: Response): Int {
            var count = 1
            var prior = response.priorResponse
            while (prior != null) { count++; prior = prior.priorResponse }
            return count
        }
    }
}
