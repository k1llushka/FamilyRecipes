package ru.familyrecipes.app

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.clickable
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.DateRange
import androidx.compose.material.icons.filled.ShoppingCart
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.Menu
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import androidx.lifecycle.viewmodel.compose.viewModel
import kotlinx.coroutines.launch
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json
import okhttp3.MediaType.Companion.toMediaType
import retrofit2.Retrofit
import retrofit2.converter.kotlinx.serialization.asConverterFactory
import retrofit2.http.*
import coil.compose.AsyncImage
import coil.ImageLoader
import coil.decode.SvgDecoder
import ru.familyrecipes.app.ui.*
import ru.familyrecipes.app.viewmodel.PlanningViewModel
import ru.familyrecipes.app.data.ApiClient

@Serializable data class CategoryDto(val id:Int, val name:String, val recipeCount:Int=0)
@Serializable data class RecipeDto(val id:Int,val name:String,val description:String?=null,val categoryId:Int=0,val category:String?=null,val cookMinutes:Int=0,val servings:Int=2,val difficulty:String?=null,val notes:String?=null,val photoPath:String?=null,val ingredients:List<IngredientView> = emptyList(),val steps:List<StepView> = emptyList())
@Serializable data class IngredientView(val name:String,val quantity:Double?=null,val unit:String,val note:String?=null)
@Serializable data class StepView(val order:Int,val instruction:String)
@Serializable data class RecipeIngredientInput(val name:String,val quantity:Double,val unit:String,val note:String="")
@Serializable data class RecipeStepInput(val order:Int,val instruction:String)
@Serializable data class RecipeInput(val name:String,val description:String,val categoryId:Int,val cookMinutes:Int,val servings:Int,val difficulty:String,val notes:String,val photoPath:String?=null,val ingredients:List<RecipeIngredientInput> = emptyList(),val steps:List<RecipeStepInput> = emptyList())
@Serializable data class ShoppingInput(val productName:String,val quantity:Double,val unit:String)
@Serializable data class ShoppingItemDto(val id:Int,val productName:String,val quantity:Double?=null,val unit:String?=null,val isBought:Boolean=false)
@Serializable data class ShoppingListDto(val id:Int,val name:String,val items:List<ShoppingItemDto> = emptyList())

internal interface RecipesApi {
    @GET("api/recipes") suspend fun recipes(@Query("q") query:String?=null,@Query("categoryId") categoryId:Int?=null,@Query("sort") sort:String?=null):List<RecipeDto>
    @GET("api/categories") suspend fun categories():List<CategoryDto>
    @POST("api/recipes") suspend fun create(@Body input:RecipeInput):okhttp3.ResponseBody
    @GET("api/shopping") suspend fun shopping():List<ShoppingListDto>
    @POST("api/shopping") suspend fun newList(@Body name:String):ShoppingListDto
    @POST("api/shopping/{id}/items") suspend fun addItem(@Path("id") id:Int,@Body input:ShoppingInput):ShoppingListDto
    @POST("api/shopping/{id}/recipes/{recipeId}") suspend fun addRecipe(@Path("id") id:Int,@Path("recipeId") recipeId:Int):ShoppingListDto
    @PATCH("api/shopping/items/{itemId}/bought") suspend fun bought(@Path("itemId") id:Int,@Body value:Boolean)
    @DELETE("api/shopping/items/{itemId}") suspend fun deleteItem(@Path("itemId") id:Int)
    @GET("api/settings") suspend fun settings():Map<String,String>
}
internal val api:RecipesApi get()=ApiClient.recipes(AppContext.app)
data class ScreenState(val loading:Boolean=false,val recipes:List<RecipeDto> = emptyList(),val categories:List<CategoryDto> = emptyList(),val lists:List<ShoppingListDto> = emptyList(),val settings:Map<String,String> = emptyMap(),val error:String?=null)
class RecipesViewModel:ViewModel(){ var state by mutableStateOf(ScreenState(loading=true)); private set
    init { if(ApiClient.hasSession(AppContext.app)) refresh() else state=state.copy(loading=false) }
    fun refresh(q:String?=null,categoryId:Int?=null,sort:String?=null)=viewModelScope.launch { state=state.copy(loading=true,error=null); runCatching { Triple(api.recipes(q,categoryId,sort),api.categories(),api.shopping()) }.onSuccess { (r,c,l)->state=state.copy(loading=false,recipes=r,categories=c,lists=l) }.onFailure { state=state.copy(loading=false,error="Не удалось связаться с сервером. Проверьте API и подключение к сети.") } }
    fun loadSettings()=viewModelScope.launch { runCatching{api.settings()}.onSuccess{state=state.copy(settings=it)} }
    fun create(name:String,description:String,categoryId:Int,minutes:Int,servings:Int,difficulty:String,notes:String,ingredients:List<RecipeIngredientInput>,steps:List<RecipeStepInput>)=viewModelScope.launch { runCatching { api.create(RecipeInput(name,description,categoryId,minutes,servings,difficulty,notes,ingredients=ingredients,steps=steps)).close() }.onSuccess { refresh() }.onFailure { state=state.copy(error="Не удалось сохранить рецепт: ${it.message}") } }
    fun newShoppingList()=viewModelScope.launch { runCatching { api.newList("Покупки") }.onSuccess { refresh() }.onFailure { state=state.copy(error="Не удалось создать список") } }
    fun addProduct(listId:Int,name:String,qty:Double,unit:String)=viewModelScope.launch { runCatching { api.addItem(listId,ShoppingInput(name,qty,unit)) }.onSuccess { refresh() }.onFailure { state=state.copy(error="Не удалось добавить продукт") } }
    fun addRecipe(listId:Int,recipeId:Int)=viewModelScope.launch { runCatching { api.addRecipe(listId,recipeId) }.onSuccess { refresh() }.onFailure { state=state.copy(error="Не удалось добавить ингредиенты") } }
    fun setBought(id:Int,value:Boolean)=viewModelScope.launch { runCatching { api.bought(id,value) }.onSuccess { refresh() } }
    fun deleteItem(id:Int)=viewModelScope.launch { runCatching { api.deleteItem(id) }.onSuccess { refresh() } }
}

object AppContext { lateinit var app:android.content.Context }
class MainActivity:ComponentActivity(){ override fun onCreate(savedInstanceState:Bundle?){super.onCreate(savedInstanceState);AppContext.app=applicationContext;setContent { val dark=androidx.compose.foundation.isSystemInDarkTheme();MaterialTheme(colorScheme=if(dark)darkColorScheme(primary=Color(0xFFE08A68),secondary=Color(0xFFB4C28A),background=Color(0xFF161210),surface=Color(0xFF211B18)) else lightColorScheme(primary=Color(0xFFC3522E),secondary=Color(0xFF5B7B5B),background=Color(0xFFFFF9F1),surface=Color.White)) { FamilyRecipesApp() } } } }

@Composable fun FamilyRecipesApp(vm:RecipesViewModel= viewModel(),planningVm:PlanningViewModel= viewModel()) {
    val context=LocalContext.current
    val scope= rememberCoroutineScope()
    var authenticated by remember { mutableStateOf(ApiClient.hasSession(context)) }
    var householdChoices by remember { mutableStateOf(emptyList<ru.familyrecipes.app.data.HouseholdChoiceDto>()) }
    var accountError by remember { mutableStateOf<String?>(null) }
    val old=vm.state
    val planning=planningVm.state
    var tab by remember { mutableIntStateOf(0) }

    LaunchedEffect(authenticated){
        if(authenticated){
            runCatching{ApiClient.households(context)}.onSuccess{householdChoices=it}.onFailure{accountError=it.message}
        } else {
            householdChoices=emptyList()
            accountError=null
        }
    }
    if(!authenticated){AuthScreen(onAuthenticated={authenticated=true;vm.refresh();planningVm.refresh()});return}

    Scaffold(
        containerColor=MaterialTheme.colorScheme.background,
        bottomBar = {
            NavigationBar(
                containerColor = MaterialTheme.colorScheme.surface,
                contentColor = MaterialTheme.colorScheme.primary
            ) {
                val items = listOf(
                    Triple("Главная", Icons.Default.Home, 0),
                    Triple("Меню", Icons.Default.DateRange, 1),
                    Triple("Покупки", Icons.Default.ShoppingCart, 2),
                    Triple("Кладовая", Icons.Default.CheckCircle, 3),
                    Triple("Блюда", Icons.Default.Menu, 4)
                )
                items.forEach { (label, icon, i) ->
                    NavigationBarItem(
                        selected = tab == i,
                        onClick = { tab = i },
                        icon = { Icon(icon, contentDescription = label) },
                        label = { Text(label) },
                        colors = NavigationBarItemDefaults.colors(
                            selectedIconColor = MaterialTheme.colorScheme.primary,
                            selectedTextColor = MaterialTheme.colorScheme.primary,
                            indicatorColor = MaterialTheme.colorScheme.primary.copy(alpha = 0.15f)
                        )
                    )
                }
            }
        }
    ) { padding ->
        Column(Modifier.fillMaxSize().padding(padding)) {
            planning.error?.let { msg ->
                Card(Modifier.fillMaxWidth().padding(horizontal=16.dp, vertical=8.dp)) {
                    Row(Modifier.padding(12.dp), verticalAlignment=Alignment.CenterVertically) {
                        Text(msg, Modifier.weight(1f), color = MaterialTheme.colorScheme.error)
                        TextButton(onClick = { planningVm.clearError(); planningVm.refresh() }) { Text("Повторить") }
                    }
                }
            }
            when(tab) {
                0 -> MainMenuScreen(planning, planningVm)
                1 -> MenuScreenContent(planning, planningVm)
                2 -> ShoppingScreenOnly(planning, planningVm)
                3 -> PantryScreenOnly(planning, planningVm)
                4 -> DishesScreen(planning, planningVm, old, vm)
            }
        }
    }
}

@Composable private fun AuthScreen(onAuthenticated:()->Unit){
    val context= LocalContext.current
    val scope= rememberCoroutineScope()
    var register by remember { mutableStateOf(false) }
    var email by remember { mutableStateOf("") }
    var password by remember { mutableStateOf("") }
    var displayName by remember { mutableStateOf("") }
    var householdName by remember { mutableStateOf("") }
    var url by remember { mutableStateOf(ApiClient.baseUrl(context)) }
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf<String?>(null) }
    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal=24.dp, vertical=32.dp),verticalArrangement=Arrangement.spacedBy(12.dp)){
        Text("Семейные рецепты",style=MaterialTheme.typography.headlineMedium,fontWeight=FontWeight.Bold,color=Color(0xFF442F26))
        Text(if(register)"Создайте аккаунт и домохозяйство" else "Войдите в своё домохозяйство",style=MaterialTheme.typography.titleMedium)
        OutlinedTextField(url,{url=it},modifier=Modifier.fillMaxWidth(),label={Text("Адрес API")},singleLine=true)
        Text("Эмулятор: http://10.0.2.2:5050/. Для физического устройства укажите HTTPS-адрес сервера.",style=MaterialTheme.typography.bodySmall)
        OutlinedTextField(email,{email=it},modifier=Modifier.fillMaxWidth(),label={Text("Email")},singleLine=true)
        OutlinedTextField(password,{password=it},modifier=Modifier.fillMaxWidth(),label={Text("Пароль")},singleLine=true)
        if(register){OutlinedTextField(displayName,{displayName=it},modifier=Modifier.fillMaxWidth(),label={Text("Ваше имя")},singleLine=true);OutlinedTextField(householdName,{householdName=it},modifier=Modifier.fillMaxWidth(),label={Text("Название семьи")},singleLine=true)}
        error?.let { Text(it,color=MaterialTheme.colorScheme.error) }
        Button(enabled=!busy,onClick={scope.launch{busy=true;error=null;runCatching{ApiClient.setBaseUrl(context,url);if(register)ApiClient.register(context,email,password,displayName,householdName) else ApiClient.login(context,email,password)}.onSuccess{onAuthenticated()}.onFailure{error=it.message?.takeIf(String::isNotBlank)?:"Не удалось подключиться к API."};busy=false}},modifier=Modifier.fillMaxWidth()) { Text(if(busy)"Подключение…" else if(register)"Создать аккаунт" else "Войти") }
        TextButton(enabled=!busy,onClick={register=!register;error=null},modifier=Modifier.fillMaxWidth()){Text(if(register)"Уже есть аккаунт? Войти" else "Создать аккаунт")}
    }
}
@Composable private fun RecipeCard(r:RecipeDto,onOpen:()->Unit,onAdd:()->Unit){val context=LocalContext.current;val loader= remember{ImageLoader.Builder(context).components{add(SvgDecoder.Factory())}.build()};Card(Modifier.fillMaxWidth().clickable(onClick=onOpen),shape=RoundedCornerShape(22.dp),colors=CardDefaults.cardColors(containerColor=Color.White),elevation=CardDefaults.cardElevation(2.dp)){Column(Modifier.padding(12.dp)){if(!r.photoPath.isNullOrBlank())AsyncImage(model="http://10.0.2.2:5050${r.photoPath}",imageLoader=loader,contentDescription=r.name,modifier=Modifier.fillMaxWidth().height(150.dp),contentScale=androidx.compose.ui.layout.ContentScale.Crop);Text(r.name,style=MaterialTheme.typography.titleMedium,fontWeight=FontWeight.Bold,color=Color(0xFF442F26),modifier=Modifier.padding(top=8.dp));Text("${r.category?:"Рецепт"} · ${r.cookMinutes} мин · ${r.servings} порц.",color=Color(0xFF75655B));if(!r.description.isNullOrBlank())Text(r.description.orEmpty(),modifier=Modifier.padding(top=5.dp));Row(Modifier.fillMaxWidth(),horizontalArrangement=Arrangement.SpaceBetween){Text("${r.ingredients.size} ингредиентов",modifier=Modifier.padding(top=12.dp),color=Color(0xFF75655B));TextButton(onClick=onAdd){Text("В покупки")}}} } }
@Composable private fun RecipeDetails(r:RecipeDto,add:()->Unit,close:()->Unit){AlertDialog(onDismissRequest=close,title={Text(r.name)},text={Column(Modifier.heightIn(max=440.dp)){val context=LocalContext.current;val loader=remember{ImageLoader.Builder(context).components{add(SvgDecoder.Factory())}.build()};if(!r.photoPath.isNullOrBlank())AsyncImage(model="http://10.0.2.2:5050${r.photoPath}",imageLoader=loader,contentDescription=r.name,modifier=Modifier.fillMaxWidth().height(150.dp),contentScale=androidx.compose.ui.layout.ContentScale.Crop);Text("${r.category?:""} · ${r.cookMinutes} минут · ${r.servings} порций · ${r.difficulty.orEmpty()}");Text(r.description.orEmpty(),modifier=Modifier.padding(vertical=8.dp));Text("Ингредиенты",fontWeight=FontWeight.Bold);r.ingredients.forEach{item->val note=item.note.orEmpty();Text("• ${item.name} — ${item.quantity?.toString()?:"по вкусу"} ${item.unit}${if(note.isNotBlank())" ($note)" else ""}")};Text("Приготовление",fontWeight=FontWeight.Bold,modifier=Modifier.padding(top=12.dp));r.steps.forEach{Text("${it.order}. ${it.instruction}",modifier=Modifier.padding(vertical=3.dp))};if(!r.notes.isNullOrBlank())Text("Заметки: ${r.notes.orEmpty()}",modifier=Modifier.padding(top=8.dp))}},confirmButton={TextButton(onClick=add){Text("Добавить в покупки")}},dismissButton={TextButton(onClick=close){Text("Закрыть")}})}
@Composable private fun ErrorPanel(message:String,retry:()->Unit){Column {Text(message,color=MaterialTheme.colorScheme.error);TextButton(onClick=retry){Text("Повторить")}}}
@Composable private fun RecipeEditor(categories:List<CategoryDto>,save:(String,String,Int,Int,Int,String,String,List<RecipeIngredientInput>,List<RecipeStepInput>)->Unit,close:()->Unit){var name by remember{mutableStateOf("")};var desc by remember{mutableStateOf("")};var min by remember{mutableStateOf("20")};var serv by remember{mutableStateOf("2")};var diff by remember{mutableStateOf("Лёгкая")};var notes by remember{mutableStateOf("")};var selected by remember{mutableIntStateOf(categories.firstOrNull()?.id?:1)};var error by remember{mutableStateOf<String?>(null)};val ingredients= remember{mutableStateListOf(Triple("","","г"))};val steps= remember{mutableStateListOf("")};AlertDialog(onDismissRequest=close,title={Text("Новый рецепт")},text={Column(Modifier.heightIn(max=560.dp).verticalScroll(rememberScrollState()),verticalArrangement=Arrangement.spacedBy(8.dp)){OutlinedTextField(name,{name=it},label={Text("Название *")});OutlinedTextField(desc,{desc=it},label={Text("Описание")});if(categories.isNotEmpty()) {var expanded by remember{mutableStateOf(false)};Box{TextButton(onClick={expanded=true}){Text(categories.firstOrNull{it.id==selected}?.name?:"Категория")};DropdownMenu(expanded,{expanded=false}){categories.forEach{c->DropdownMenuItem(text={Text(c.name)},onClick={selected=c.id;expanded=false})}}} };OutlinedTextField(min,{min=it},label={Text("Минуты")});OutlinedTextField(serv,{serv=it},label={Text("Порции")});OutlinedTextField(diff,{diff=it},label={Text("Сложность")});Text("Ингредиенты",fontWeight=FontWeight.Bold);ingredients.forEachIndexed{index,row->OutlinedTextField(row.first,{ingredients[index]=row.copy(first=it)},label={Text("Продукт ${index+1}")});Row{OutlinedTextField(row.second,{ingredients[index]=row.copy(second=it)},modifier=Modifier.weight(1f),label={Text("Кол-во")});OutlinedTextField(row.third,{ingredients[index]=row.copy(third=it)},modifier=Modifier.weight(1f),label={Text("Единица")})}};TextButton(onClick={ingredients.add(Triple("","","г"))}){Text("+ Добавить ингредиент")};Text("Шаги приготовления",fontWeight=FontWeight.Bold);steps.forEachIndexed{index,step->OutlinedTextField(step,{steps[index]=it},label={Text("Шаг ${index+1}")})};TextButton(onClick={steps.add("")}){Text("+ Добавить шаг")};OutlinedTextField(notes,{notes=it},label={Text("Заметки")});error?.let{Text(it,color=MaterialTheme.colorScheme.error)} }},confirmButton={TextButton(onClick={val m=min.toIntOrNull();val s=serv.toIntOrNull();val ing=ingredients.mapNotNull{row->val qty=row.second.toDoubleOrNull();if(row.first.isNotBlank()&&qty!=null&&qty>0)RecipeIngredientInput(row.first,qty,row.third.ifBlank{"шт."})else null};val st=steps.mapIndexedNotNull{i,value->value.takeIf{it.isNotBlank()}?.let{RecipeStepInput(i+1,it)}};if(name.isBlank())error="Введите название" else if(m==null||m<0||s==null||s<1)error="Проверьте время и порции" else if(ing.size!=ingredients.count{it.first.isNotBlank()})error="Проверьте количество ингредиентов" else save(name,desc,selected,m,s,diff,notes,ing,st)}){Text("Сохранить")}},dismissButton={TextButton(onClick=close){Text("Отмена")}}) }
@Composable private fun ProductDialog(save:(String,Double,String)->Unit,close:()->Unit){var n by remember{mutableStateOf("")};var q by remember{mutableStateOf("1")};var u by remember{mutableStateOf("шт.")};AlertDialog(onDismissRequest=close,title={Text("Новый продукт")},text={Column{OutlinedTextField(n,{n=it},label={Text("Название")});OutlinedTextField(q,{q=it},label={Text("Количество")});OutlinedTextField(u,{u=it},label={Text("Единица")})}},confirmButton={TextButton(onClick={val qty=q.toDoubleOrNull();if(n.isNotBlank()&&qty!=null&&qty>0)save(n,qty,u)}){Text("Добавить")}},dismissButton={TextButton(onClick=close){Text("Отмена")}})}
