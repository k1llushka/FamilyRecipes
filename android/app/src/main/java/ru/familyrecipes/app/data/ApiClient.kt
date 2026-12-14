package ru.familyrecipes.app.data

import ru.familyrecipes.app.AppContext
import ru.familyrecipes.app.RecipesApi
import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import kotlinx.serialization.decodeFromString
import kotlinx.serialization.encodeToString
import kotlinx.serialization.json.Json
import okhttp3.Authenticator
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import okhttp3.Response
import okhttp3.Route
import okhttp3.OkHttpClient
import okhttp3.HttpUrl.Companion.toHttpUrlOrNull
import retrofit2.Retrofit
import retrofit2.converter.kotlinx.serialization.asConverterFactory
import retrofit2.http.Body
import retrofit2.http.DELETE
import retrofit2.http.GET
import retrofit2.http.HTTP
import retrofit2.http.PATCH
import retrofit2.http.POST
import retrofit2.http.PUT
import retrofit2.http.Path
import retrofit2.http.Query
import java.security.KeyStore
import java.util.concurrent.TimeUnit
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

interface PlanningApi {
    @GET("api/family-members") suspend fun family():List<FamilyMemberDto>
    @POST("api/family-members") suspend fun addMember(@Body input:FamilyMemberWriteDto):FamilyMemberDto
    @PUT("api/family-members/{id}") suspend fun updateMember(@Path("id") id:Int,@Body input:FamilyMemberWriteDto)
    @DELETE("api/family-members/{id}") suspend fun deleteMember(@Path("id") id:Int)
    @PATCH("api/family-members/{id}/active") suspend fun setMemberActive(@Path("id") id:Int,@Body active:Boolean)
    @PUT("api/family-members/{id}/dish-portions/{dishId}") suspend fun setDishPortion(@Path("id") memberId:Int,@Path("dishId") dishId:Int,@Body input:DishPortionWriteDto)
    @GET("api/dishes/categories") suspend fun dishCategories():List<DishCategoryDto>
    @GET("api/dishes") suspend fun dishes(@Query("categoryId") categoryId:Int?=null):List<DishDto>
    @POST("api/dishes") suspend fun addDish(@Body input:DishWriteDto):okhttp3.ResponseBody
    @PUT("api/dishes/{id}/recipe") suspend fun updateDish(@Path("id") id:Int,@Body input:DishWriteDto)
    @PUT("api/dishes/{id}/status") suspend fun setDishStatus(@Path("id") id:Int,@Body status:String)
    @GET("api/planning/ingredients") suspend fun ingredients():List<IngredientDto>
    @GET("api/planning/ingredients/categories") suspend fun ingredientCategories():List<IngredientCategoryDto>
    @GET("api/menu-plans") suspend fun plans(@Query("from") from:String?=null,@Query("to") to:String?=null):List<MenuPlanDto>
    @GET("api/menu/rules") suspend fun rules():List<MenuRuleDto>
    @POST("api/menu/generate") suspend fun generate(@Body input:GenerateMenuWriteDto):MenuPreviewDto
    @POST("api/menu-plans") suspend fun saveMenu(@Body input:CreateMenuWriteDto):okhttp3.ResponseBody
    @POST("api/menu-plans/{planId}/regenerate") suspend fun regenerate(@Path("planId") planId:Int)
    @GET("api/menu-plans/{planId}/nutrition") suspend fun menuNutrition(@Path("planId") planId:Int,@Query("from") from:String,@Query("to") to:String):MenuNutritionDto
    @POST("api/menu-plans/{planId}/entries/{entryId}/replace") suspend fun replace(@Path("planId") planId:Int,@Path("entryId") entryId:Int,@Body input:ReplaceDishWriteDto)
    @PATCH("api/menu-plans/{planId}/entries/{entryId}/lock") suspend fun lock(@Path("planId") planId:Int,@Path("entryId") entryId:Int,@Body locked:Boolean)
    @GET("api/planning/shopping-lists") suspend fun shoppingLists():List<PlanningListDto>
    @POST("api/planning/shopping-lists") suspend fun createShoppingList(@Body input:CreatePlanningListDto):okhttp3.ResponseBody
    @PATCH("api/planning/shopping-lists/items/{id}") suspend fun updateShoppingItem(@Path("id") id:Int,@Body input:PlanningItemUpdateDto)
    @DELETE("api/planning/shopping-lists/items/{id}") suspend fun deleteShoppingItem(@Path("id") id:Int)
    @GET("api/planning/shopping-lists/{id}/copy-text") suspend fun copyShoppingList(@Path("id") id:Int,@Query("onlyNeeded") onlyNeeded:Boolean=true):okhttp3.ResponseBody
    @GET("api/planning/pantry") suspend fun pantry():List<PantryDto>
    @POST("api/planning/pantry") suspend fun addPantry(@Body input:PantryWriteDto):PantryDto
    @PUT("api/planning/pantry/{id}") suspend fun updatePantry(@Path("id") id:Int,@Body input:PantryWriteDto)
    @DELETE("api/planning/pantry/{id}") suspend fun deletePantry(@Path("id") id:Int)
    @GET("api/planning/settings/budget") suspend fun budget():BudgetDto
    @GET("api/planning/budget/summary") suspend fun budgetSummary(@Query("from") from:String,@Query("to") to:String):BudgetSummaryDto
    @PUT("api/planning/settings/budget") suspend fun saveBudget(@Body input:BudgetWriteDto):BudgetDto
    @GET("api/planning/settings/nutrition") suspend fun nutrition():NutritionDto
    @PUT("api/planning/settings/nutrition") suspend fun saveNutrition(@Body input:NutritionWriteDto):NutritionDto
    @retrofit2.http.Multipart @POST("api/imports/excel") suspend fun importExcel(@retrofit2.http.Part file:okhttp3.MultipartBody.Part):ImportBatchDto
    @POST("api/households/{id}/invites") suspend fun invite(@Path("id") id:Int,@Body input:InviteWriteDto):InviteCreatedDto
    @POST("api/households/invites/accept") suspend fun acceptInvite(@Body input:RefreshWriteDto)
}

private interface AuthApi {
    @POST("api/auth/login") suspend fun login(@Body input:LoginWriteDto):AuthSessionDto
    @POST("api/auth/register") suspend fun register(@Body input:RegisterWriteDto):AuthSessionDto
    @POST("api/auth/logout") suspend fun logout(@Body input:RefreshWriteDto):okhttp3.ResponseBody
    @POST("api/auth/refresh") suspend fun switchHousehold(@Body input:RefreshWriteDto):AuthSessionDto
    @retrofit2.http.GET("api/auth/me") suspend fun account():AuthAccountDto
}

private object AndroidSessionStore {
    private const val PREFS="family_recipes_api"
    private const val SESSION_KEY="encrypted_session"
    private const val ALIAS="FamilyRecipes.Session.AES"
    private const val TRANSFORMATION="AES/GCM/NoPadding"

    private fun key():SecretKey {
        val store=KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        (store.getKey(ALIAS,null) as? SecretKey)?.let{return it}
        val generator=KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES,"AndroidKeyStore")
        generator.init(KeyGenParameterSpec.Builder(ALIAS,KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM).setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setRandomizedEncryptionRequired(true).build())
        return generator.generateKey()
    }

    fun load(context:Context,json:Json):AuthSessionDto?=runCatching {
        val encoded=context.applicationContext.getSharedPreferences(PREFS,Context.MODE_PRIVATE).getString(SESSION_KEY,null)?:return null
        val data=Base64.decode(encoded,Base64.NO_WRAP)
        require(data.size>12)
        val cipher=Cipher.getInstance(TRANSFORMATION)
        cipher.init(Cipher.DECRYPT_MODE,key(),GCMParameterSpec(128,data.copyOfRange(0,12)))
        json.decodeFromString<AuthSessionDto>(cipher.doFinal(data.copyOfRange(12,data.size)).toString(Charsets.UTF_8))
    }.getOrNull()

    fun save(context:Context,json:Json,session:AuthSessionDto) {
        val cipher=Cipher.getInstance(TRANSFORMATION);cipher.init(Cipher.ENCRYPT_MODE,key())
        val encrypted=cipher.iv+cipher.doFinal(json.encodeToString(session).toByteArray(Charsets.UTF_8))
        context.applicationContext.getSharedPreferences(PREFS,Context.MODE_PRIVATE).edit()
            .putString(SESSION_KEY,Base64.encodeToString(encrypted,Base64.NO_WRAP)).apply()
    }

    fun clear(context:Context) {
        context.applicationContext.getSharedPreferences(PREFS,Context.MODE_PRIVATE).edit().remove(SESSION_KEY).apply()
    }
}

object ApiClient {
    private const val PREFS="family_recipes_api"
    private const val URL_KEY="base_url"
    private const val EMULATOR_URL="http://10.0.2.2:5050/"
    private val json=Json { ignoreUnknownKeys=true; explicitNulls=false; coerceInputValues=true }
    private val refreshLock=Any()
    private val http=OkHttpClient.Builder().connectTimeout(10,TimeUnit.SECONDS).readTimeout(25,TimeUnit.SECONDS).writeTimeout(20,TimeUnit.SECONDS).retryOnConnectionFailure(true)
        .addInterceptor { chain ->
            val path = chain.request().url.encodedPath
            val isAuthRequest = path.endsWith("/login") || path.endsWith("/register")
            val session = if (isAuthRequest) null else AndroidSessionStore.load(AppContext.app, json)
            val token = session?.accessToken
            val request = chain.request().newBuilder().apply {
                if (token != null) header("Authorization", "Bearer $token")
            }.build()
            chain.proceed(request)
        }
        .authenticator(object:Authenticator {
            override fun authenticate(route:Route?,response:Response):Request? {
                val failedToken=response.request.header("Authorization")?.removePrefix("Bearer ")?:return null
                if(responseCount(response)>=2)return null
                synchronized(refreshLock) {
                    val current=AndroidSessionStore.load(AppContext.app,json)?:return null
                    if(current.accessToken!=failedToken)return response.request.newBuilder().header("Authorization","Bearer ${current.accessToken}").build()
                    val next=refreshSessionBlocking(current)?:run { AndroidSessionStore.clear(AppContext.app);return null }
                    AndroidSessionStore.save(AppContext.app,json,next)
                    return response.request.newBuilder().header("Authorization","Bearer ${next.accessToken}").build()
                }
            }
        }).build()
    @Volatile private var cachedUrl:String?=null
    @Volatile private var cachedRecipes:RecipesApi?=null
    @Volatile private var cachedPlanning:PlanningApi?=null
    @Volatile private var cachedAuth:AuthApi?=null
    fun baseUrl(context:Context):String {
        val saved = context.applicationContext.getSharedPreferences(PREFS,Context.MODE_PRIVATE).getString(URL_KEY,null)
        if (saved == null || saved.contains(":5000")) {
            context.applicationContext.getSharedPreferences(PREFS,Context.MODE_PRIVATE).edit().putString(URL_KEY, EMULATOR_URL).apply()
            return EMULATOR_URL
        }
        return saved
    }
    fun hasSession(context:Context):Boolean=AndroidSessionStore.load(context,json)!=null
    fun currentHouseholdId(context:Context):Int?=AndroidSessionStore.load(context,json)?.householdId
    fun setBaseUrl(context:Context,value:String){val normalized=value.trim().let{if(it.endsWith("/"))it else "$it/"};require(normalized.startsWith("https://")||normalized==EMULATOR_URL){"Используйте HTTPS. HTTP разрешён только для API на Android Emulator (10.0.2.2)."};require(normalized.toHttpUrlOrNull()!=null){"Введите корректный адрес API."};context.applicationContext.getSharedPreferences(PREFS,Context.MODE_PRIVATE).edit().putString(URL_KEY,normalized).apply();synchronized(this){cachedUrl=null;cachedRecipes=null;cachedPlanning=null;cachedAuth=null}}
    suspend fun login(context:Context,email:String,password:String):AuthSessionDto { ensure(context);return cachedAuth!!.login(LoginWriteDto(email.trim(),password)).also{AndroidSessionStore.save(context,json,it)} }
    suspend fun register(context:Context,email:String,password:String,name:String,household:String):AuthSessionDto { ensure(context);return cachedAuth!!.register(RegisterWriteDto(email.trim(),password,name.trim(),household.trim())).also{AndroidSessionStore.save(context,json,it)} }
    suspend fun logout(context:Context) { val current=AndroidSessionStore.load(context,json);if(current!=null){runCatching{ensure(context);cachedAuth!!.logout(RefreshWriteDto(current.refreshToken,current.householdId)).close()};AndroidSessionStore.clear(context)} }
    suspend fun households(context:Context):List<HouseholdChoiceDto>{ensure(context);return cachedAuth!!.account().households}
    suspend fun switchHousehold(context:Context,householdId:Int):AuthSessionDto { ensure(context);val current=AndroidSessionStore.load(context,json)?:throw IllegalStateException("Войдите в аккаунт перед сменой домохозяйства.");return cachedAuth!!.switchHousehold(RefreshWriteDto(current.refreshToken,householdId)).also{AndroidSessionStore.save(context,json,it)} }
    private fun ensure(context:Context) {
        val url=baseUrl(context)
        synchronized(this){if(cachedUrl!=url||cachedRecipes==null||cachedPlanning==null||cachedAuth==null){cachedUrl=url;val builder=Retrofit.Builder().baseUrl(url).client(http).addConverterFactory(json.asConverterFactory("application/json; charset=UTF-8".toMediaType()));val retrofit=builder.build();cachedRecipes=retrofit.create(RecipesApi::class.java);cachedPlanning=retrofit.create(PlanningApi::class.java);cachedAuth=retrofit.create(AuthApi::class.java)}}
    }
    internal fun recipes(context:Context):RecipesApi { ensure(context);return cachedRecipes!! }
    fun planning(context:Context):PlanningApi { ensure(context);return cachedPlanning!! }

    private fun refreshSessionBlocking(current:AuthSessionDto):AuthSessionDto?=runCatching {
        val url=(cachedUrl?:EMULATOR_URL)+"api/auth/refresh"
        val body=json.encodeToString(RefreshWriteDto(current.refreshToken,current.householdId)).toRequestBody("application/json; charset=UTF-8".toMediaType())
        val request=Request.Builder().url(url).post(body).header("Accept","application/json").build()
        OkHttpClient.Builder().connectTimeout(10,TimeUnit.SECONDS).readTimeout(25,TimeUnit.SECONDS).build().newCall(request).execute().use { response ->
            if(!response.isSuccessful)return null
            json.decodeFromString<AuthSessionDto>(response.body?.string()?:return null)
        }
    }.getOrNull()

    private fun responseCount(response:Response):Int { var count=1;var prior=response.priorResponse;while(prior!=null){count++;prior=prior.priorResponse};return count }
}
