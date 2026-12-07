package ru.familyrecipes.app.data

import android.content.Context
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.RequestBody.Companion.toRequestBody
import org.json.JSONObject
import retrofit2.HttpException
import java.io.IOException

class PlanningRepository(private val context:Context) {
    private val api get()=ApiClient.planning(context)
    suspend fun family()=api.family()
    suspend fun addMember(input:FamilyMemberWriteDto)=api.addMember(input)
    suspend fun updateMember(id:Int,input:FamilyMemberWriteDto)=api.updateMember(id,input)
    suspend fun deleteMember(id:Int)=api.deleteMember(id)
    suspend fun setMemberActive(id:Int,active:Boolean)=api.setMemberActive(id,active)
    suspend fun categories()=api.dishCategories()
    suspend fun dishes()=api.dishes()
    suspend fun ingredients()=api.ingredients()
    suspend fun ingredientCategories()=api.ingredientCategories()
    suspend fun plans()=api.plans()
    suspend fun rules()=api.rules()
    suspend fun generate(from:String,to:String)=api.generate(GenerateMenuWriteDto(from,to))
    suspend fun saveMenu(name:String,from:String,to:String)=api.saveMenu(CreateMenuWriteDto(name,from,to)).close()
    suspend fun regenerate(planId:Int)=api.regenerate(planId)
    suspend fun menuNutrition(planId:Int,from:String,to:String)=api.menuNutrition(planId,from,to)
    suspend fun budgetSummary(from:String,to:String)=api.budgetSummary(from,to)
    suspend fun replace(planId:Int,entryId:Int,dishId:Int)=api.replace(planId,entryId,ReplaceDishWriteDto(dishId))
    suspend fun lock(planId:Int,entryId:Int,value:Boolean)=api.lock(planId,entryId,value)
    suspend fun shoppingLists()=api.shoppingLists()
    suspend fun createShoppingList(input:CreatePlanningListDto)=api.createShoppingList(input).close()
    suspend fun updateShoppingItem(id:Int,input:PlanningItemUpdateDto)=api.updateShoppingItem(id,input)
    suspend fun deleteShoppingItem(id:Int)=api.deleteShoppingItem(id)
    suspend fun copyShoppingList(id:Int)=api.copyShoppingList(id).use{it.string()}
    suspend fun pantry()=api.pantry()
    suspend fun addPantry(input:PantryWriteDto)=api.addPantry(input)
    suspend fun updatePantry(id:Int,input:PantryWriteDto)=api.updatePantry(id,input)
    suspend fun deletePantry(id:Int)=api.deletePantry(id)
    suspend fun budget()=api.budget()
    suspend fun saveBudget(input:BudgetWriteDto)=api.saveBudget(input)
    suspend fun nutrition()=api.nutrition()
    suspend fun saveNutrition(input:NutritionWriteDto)=api.saveNutrition(input)
    suspend fun addDish(input:DishWriteDto)=api.addDish(input).close()
    suspend fun updateDish(id:Int,input:DishWriteDto)=api.updateDish(id,input)
    suspend fun setDishStatus(id:Int,status:String)=api.setDishStatus(id,status)
    suspend fun importExcel(fileName:String,bytes:ByteArray)=api.importExcel(okhttp3.MultipartBody.Part.createFormData("file",fileName,bytes.toRequestBody("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet".toMediaType())))
    suspend fun invite(householdId:Int,email:String)=api.invite(householdId,InviteWriteDto(email))
    suspend fun acceptInvite(token:String)=api.acceptInvite(RefreshWriteDto(token,null))
    suspend fun checkConnection()=api.dishCategories()

    fun readableError(error:Throwable):String=when(error){
        is HttpException->{
            val body=runCatching{error.response()?.errorBody()?.string()}.getOrNull().orEmpty()
            val message=runCatching{JSONObject(body).optString("error").ifBlank{JSONObject(body).optString("detail").ifBlank{JSONObject(body).optString("title")}}}.getOrNull()
            when(error.code()){
                400->message?.takeIf{it.isNotBlank()}?:"Проверьте введённые данные."
                401,403->"Сервер не разрешил это действие."
                404->"Запрошенные данные не найдены. Проверьте, что backend обновлён."
                409->message?.takeIf{it.isNotBlank()}?:"Сервер не может выполнить действие из-за ограничений меню."
                in 500..599->"Ошибка сервера (${error.code()}). Попробуйте позже."
                else->message?.takeIf{it.isNotBlank()}?:"Ошибка запроса (${error.code()})."
            }
        }
        is IOException->"Нет связи с API. Проверьте адрес сервера и подключение к сети."
        else->error.message?.takeIf{it.isNotBlank()}?:"Не удалось выполнить запрос. Попробуйте ещё раз."
    }
}
