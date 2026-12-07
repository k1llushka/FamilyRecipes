package ru.familyrecipes.app.viewmodel

import android.content.Context
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import ru.familyrecipes.app.data.*
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.launch
import java.time.LocalDate

data class PlanningState(
    val loading:Boolean=false,val saving:Boolean=false,val connected:Boolean?=null,val error:String?=null,
    val family:List<FamilyMemberDto> = emptyList(),val categories:List<DishCategoryDto> = emptyList(),
    val dishes:List<DishDto> = emptyList(),val ingredients:List<IngredientDto> = emptyList(),val ingredientCategories:List<IngredientCategoryDto> = emptyList(),val plans:List<MenuPlanDto> = emptyList(),
    val shoppingLists:List<PlanningListDto> = emptyList(),val pantry:List<PantryDto> = emptyList(),val rules:List<MenuRuleDto> = emptyList(),
    val budget:BudgetDto?=null,val budgetSummary:BudgetSummaryDto?=null,val nutrition:NutritionDto?=null,val menuNutrition:MenuNutritionDto?=null,val preview:MenuPreviewDto?=null,val copiedText:String?=null,
    val lastImport:ImportBatchDto?=null,val lastInviteToken:String?=null
)

class PlanningViewModel(context:Context=ru.familyrecipes.app.AppContext.app):ViewModel(){
    private val repo=PlanningRepository(context.applicationContext)
    var state by mutableStateOf(PlanningState(loading=true));private set

    init { if(ApiClient.hasSession(context)) refresh() else state=state.copy(loading=false) }
    fun clearError(){state=state.copy(error=null)}
    private fun fail(t:Throwable){if(t is CancellationException)throw t;state=state.copy(loading=false,saving=false,connected=false,error=repo.readableError(t))}
    fun refresh()=viewModelScope.launch {
        state=state.copy(loading=true,error=null)
        try {
            val family=repo.family();val categories=repo.categories();val dishes=repo.dishes();val ingredients=repo.ingredients();val ingredientCategories=repo.ingredientCategories()
            val plans=repo.plans();val lists=repo.shoppingLists();val pantry=repo.pantry();val rules=repo.rules();val budget=repo.budget();val nutrition=repo.nutrition();val today=LocalDate.now();val first=today.withDayOfMonth(1);val last=today.withDayOfMonth(today.lengthOfMonth());val budgetSummary=repo.budgetSummary(first.toString(),last.toString())
            state=state.copy(loading=false,connected=true,family=family,categories=categories,dishes=dishes,ingredients=ingredients,ingredientCategories=ingredientCategories,plans=plans,shoppingLists=lists,pantry=pantry,rules=rules,budget=budget,budgetSummary=budgetSummary,nutrition=nutrition,error=null)
        }catch(t:Throwable){fail(t)}
    }
    fun checkConnection()=viewModelScope.launch{state=state.copy(saving=true,error=null);try{repo.checkConnection();state=state.copy(saving=false,connected=true,error=null)}catch(t:Throwable){fail(t)}}
    fun setApiUrl(context:Context,value:String){try{ApiClient.setBaseUrl(context,value);state=state.copy(connected=null,error=null);refresh()}catch(t:Throwable){state=state.copy(error=t.message?:"Неверный адрес API")}}
    fun addMember(name:String,breakfast:Double,lunch:Double,dinner:Double)=mutate{repo.addMember(FamilyMemberWriteDto(name,listOf(PortionInputDto("Breakfast",breakfast),PortionInputDto("Lunch",lunch),PortionInputDto("Dinner",dinner))))}
    fun updateMember(id:Int,name:String,breakfast:Double,lunch:Double,dinner:Double)=mutate{repo.updateMember(id,FamilyMemberWriteDto(name,listOf(PortionInputDto("Breakfast",breakfast),PortionInputDto("Lunch",lunch),PortionInputDto("Dinner",dinner))))}
    fun removeMember(id:Int)=mutate{repo.deleteMember(id)}
    fun deactivateMember(id:Int)=mutate{repo.setMemberActive(id,false)}
    fun activateMember(id:Int)=mutate{repo.setMemberActive(id,true)}
    fun generate(from:String,to:String)=viewModelScope.launch{state=state.copy(saving=true,error=null,preview=null);try{val result=repo.generate(from,to);state=state.copy(saving=false,preview=result)}catch(t:Throwable){fail(t)}}
    fun savePreview(name:String)=viewModelScope.launch{val p=state.preview?:return@launch;state=state.copy(saving=true,error=null);try{repo.saveMenu(name,p.startDate,p.endDate);state=state.copy(saving=false,preview=null);refresh()}catch(t:Throwable){fail(t)}}
    fun regenerate(planId:Int)=mutate{repo.regenerate(planId)}
    fun loadMenuNutrition(planId:Int,from:String,to:String)=viewModelScope.launch{try{state=state.copy(menuNutrition=repo.menuNutrition(planId,from,to),error=null)}catch(t:Throwable){fail(t)}}
    fun loadBudgetSummary(from:String,to:String)=viewModelScope.launch{try{state=state.copy(budgetSummary=repo.budgetSummary(from,to))}catch(t:Throwable){fail(t)}}
    fun replace(planId:Int,entryId:Int,dishId:Int)=mutate{repo.replace(planId,entryId,dishId)}
    fun lock(planId:Int,entryId:Int,value:Boolean)=mutate{repo.lock(planId,entryId,value)}
    fun createShoppingList(name:String,plan:MenuPlanDto,from:String,to:String)=mutate{repo.createShoppingList(CreatePlanningListDto(name,from,to,plan.id))}
    fun updateShoppingItem(item:PlanningListItemDto,available:Double?=null,purchased:Boolean=item.isPurchased,actualPrice:Double?=item.actualPrice)=mutate{val qty=available?:item.availableQuantity;repo.updateShoppingItem(item.id,PlanningItemUpdateDto(qty,qty>0,purchased,actualPrice))}
    fun deleteShoppingItem(itemId:Int)=mutate{repo.deleteShoppingItem(itemId)}
    fun copyShoppingList(id:Int)=viewModelScope.launch{try{state=state.copy(copiedText=repo.copyShoppingList(id),error=null)}catch(t:Throwable){fail(t)}}
    fun addPantry(ingredientId:Int,quantity:Double,unit:String)=mutate{repo.addPantry(PantryWriteDto(ingredientId,quantity,unit))}
    fun updatePantry(item:PantryDto,quantity:Double,unit:String)=mutate{repo.updatePantry(item.id,PantryWriteDto(item.ingredientId,quantity,unit,item.expirationDate))}
    fun deletePantry(id:Int)=mutate{repo.deletePantry(id)}
    fun saveDish(input:DishWriteDto,id:Int?=null)=mutate{if(id==null)repo.addDish(input)else repo.updateDish(id,input)}
    fun markDishReady(dishId:Int)=mutate{repo.setDishStatus(dishId,"Ready")}
    fun saveBudget(monthly:Double?,weekly:Double?,currency:String)=mutate{repo.saveBudget(BudgetWriteDto(monthly,weekly,currency))}
    fun saveNutrition(calories:Boolean,macros:Boolean,calorieTarget:Double?,protein:Double?,fat:Double?,carbohydrates:Double?)=mutate{repo.saveNutrition(NutritionWriteDto(calories,macros,calorieTarget,protein,fat,carbohydrates))}
    fun importExcel(fileName:String,bytes:ByteArray)=viewModelScope.launch{state=state.copy(saving=true,error=null);try{val result=repo.importExcel(fileName,bytes);state=state.copy(saving=false,lastImport=result);refresh()}catch(t:Throwable){fail(t)}}
    fun invite(householdId:Int,email:String)=viewModelScope.launch{state=state.copy(saving=true,error=null);try{val invite=repo.invite(householdId,email);state=state.copy(saving=false,lastInviteToken=invite.inviteToken)}catch(t:Throwable){fail(t)}}
    fun acceptInvite(token:String)=mutate{repo.acceptInvite(token)}
    private fun mutate(call:suspend()->Unit)=viewModelScope.launch{state=state.copy(saving=true,error=null);try{call();state=state.copy(saving=false);refresh()}catch(t:Throwable){fail(t)}}
}
