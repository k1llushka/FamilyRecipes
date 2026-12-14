package ru.familyrecipes.app.ui

import android.content.Intent
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.ui.unit.dp
import ru.familyrecipes.app.*
import ru.familyrecipes.app.data.*
import ru.familyrecipes.app.viewmodel.PlanningState
import ru.familyrecipes.app.viewmodel.PlanningViewModel
import java.time.DayOfWeek
import java.time.LocalDate
import java.time.format.DateTimeFormatter
import java.util.Locale

private val ruDate=DateTimeFormatter.ofPattern("d MMMM yyyy",Locale("ru"))
private fun period(date:LocalDate,mode:Int):Pair<String,String>{val start=when(mode){0->date;1->date.with(DayOfWeek.MONDAY);else->date.withDayOfMonth(1)};val end=when(mode){0->date;1->start.plusDays(6);else->date.withDayOfMonth(date.lengthOfMonth())};return start.toString() to end.toString()}
private fun money(value:Double?,currency:String="RUB")=value?.let{"%.2f %s".format(Locale("ru"),it,if(currency=="RUB")"₽" else currency)}?:"не указана"
private fun nutritionLine(value:NutritionValueDto):String {
    fun formatted(amount:Double?,complete:Boolean):String = amount?.let{"%.0f".format(Locale("ru"),it)} ?: if(complete) "—" else "неполно"
    return "Ккал ${formatted(value.calories,value.caloriesComplete)} · Б ${formatted(value.protein,value.proteinComplete)} г · Ж ${formatted(value.fat,value.fatComplete)} г · У ${formatted(value.carbohydrates,value.carbohydratesComplete)} г"
}

@Composable fun MainMenuScreen(s:PlanningState,vm:PlanningViewModel){
    var mode by remember { mutableIntStateOf(0) }
    var date by remember { mutableStateOf(LocalDate.now()) }
    var planMenu by remember { mutableStateOf(false) }
    var saveName by remember { mutableStateOf("Семейное меню") }
    val (from,to)=period(date,mode)
    val selected=s.plans.firstOrNull { it.startDate<=to && it.endDate>=from }
    LaunchedEffect(selected?.id,from,to){if(selected!=null)vm.loadMenuNutrition(selected.id,from,to)}
    Column(Modifier.fillMaxSize().padding(horizontal=16.dp,vertical=10.dp)) {
        Row(horizontalArrangement=Arrangement.spacedBy(8.dp)) {
            listOf("День","Неделя","Месяц").forEachIndexed { i,label ->
                FilterChip(selected=mode==i,onClick={mode=i},label={Text(label)})
            }
        }
        Row(Modifier.fillMaxWidth(),verticalAlignment=Alignment.CenterVertically,horizontalArrangement=Arrangement.SpaceBetween) {
            TextButton(onClick={date=when(mode){0->date.minusDays(1);1->date.minusWeeks(1);else->date.minusMonths(1)}}){Text("‹ Назад")}
            Text(if(mode==0) date.format(ruDate) else if(mode==1) "$from — $to" else date.format(DateTimeFormatter.ofPattern("LLLL yyyy",Locale("ru"))),fontWeight=FontWeight.SemiBold)
            TextButton(onClick={date=when(mode){0->date.plusDays(1);1->date.plusWeeks(1);else->date.plusMonths(1)}}){Text("Вперёд ›")}
        }
        Row(horizontalArrangement=Arrangement.spacedBy(8.dp)) {
            Button(enabled=!s.saving,onClick={vm.generate(from,to)}) { Text(if(s.saving) "Составляем…" else "Сгенерировать меню") }
            if(selected!=null){TextButton(onClick={planMenu=true}){Text("Планы ▾")};OutlinedButton(onClick={vm.regenerate(selected.id)},enabled=!s.saving){Text("Пересоздать")}}
        }
        if(s.loading) LinearProgressIndicator(Modifier.fillMaxWidth())
        s.preview?.let { preview ->
            Card(Modifier.fillMaxWidth().padding(vertical=8.dp)) {
                Column(Modifier.padding(12.dp)) {
                    Text("Предложение сервера",style=MaterialTheme.typography.titleMedium,fontWeight=FontWeight.Bold)
                    Text("${preview.entries.size} позиций · ${preview.startDate}—${preview.endDate}")
                    preview.warnings.forEach { Text(it,color=MaterialTheme.colorScheme.error) }
                    OutlinedTextField(saveName,{saveName=it},label={Text("Название плана")},singleLine=true,modifier=Modifier.fillMaxWidth())
                    Button(onClick={vm.savePreview(saveName)},enabled=saveName.isNotBlank()&&!s.saving){Text("Сохранить меню")}
                    preview.entries.groupBy{it.date}.forEach { (day,entries) ->
                        Text(day,Modifier.padding(top=6.dp),fontWeight=FontWeight.Bold)
                        entries.forEach { entry -> Text("${entry.meal}: ${entry.dish} · ${"%.0f".format(entry.portionGramsPerPerson)} г/чел. ${if(entry.isReheated) "· разогрев" else ""}") }
                    }
                }
            }
        }
        if(selected!=null) {
            Row(Modifier.fillMaxWidth(),verticalAlignment=Alignment.CenterVertically) {
                Text(selected.name,style=MaterialTheme.typography.titleMedium,fontWeight=FontWeight.Bold)
                Spacer(Modifier.weight(1f))
                if(selected.entries.isNotEmpty()) TextButton(onClick={vm.createShoppingList("Покупки ${selected.name}",selected,from,to)}){Text("Список покупок")}
            }
            LazyColumn(Modifier.weight(1f),verticalArrangement=Arrangement.spacedBy(8.dp)) {
                s.menuNutrition?.let{nutrition->item(key="nutrition-total"){Card(Modifier.fillMaxWidth()){Column(Modifier.padding(12.dp)){Text("КБЖУ за период",fontWeight=FontWeight.Bold);Text(nutritionLine(nutrition.total));nutrition.days.forEach{day->Text("${day.date}: ${nutritionLine(day.total)}",style=MaterialTheme.typography.bodySmall)}}}}}
                items(selected.entries.filter{it.date>=from&&it.date<=to},key={it.id?:it.hashCode()}) { entry -> MenuEntryCard(entry,selected.id,s,vm) }
            }
        } else {
            if(s.preview==null&&!s.loading) Text("На этот период меню ещё не сохранено. Составьте меню, чтобы сервер проверил рецепты и лимиты.",Modifier.padding(top=14.dp),color=MaterialTheme.colorScheme.onSurfaceVariant)
            Spacer(Modifier.weight(1f))
        }
    }
    if(planMenu) AlertDialog(onDismissRequest={planMenu=false},title={Text("Меню на период")},text={Column{ s.plans.filter{it.startDate<=to&&it.endDate>=from}.forEach{p->TextButton(onClick={planMenu=false}){Text("${p.name} · ${p.startDate}—${p.endDate}")}};if(s.plans.none{it.startDate<=to&&it.endDate>=from})Text("Сохранённых планов на этот период нет") }},confirmButton={TextButton(onClick={planMenu=false}){Text("Закрыть")}})
}

@Composable private fun MenuEntryCard(entry:PlannedDishDto,planId:Int,s:PlanningState,vm:PlanningViewModel){
    var menu by remember{mutableStateOf(false)};var choices by remember{mutableStateOf(false)}
    val dish=s.dishes.firstOrNull{it.id==entry.dishId};val options=s.dishes.filter{it.categoryId==dish?.categoryId&&it.id!=entry.dishId&&it.status=="Ready"&&it.defaultPortionGrams!=null}
    Card(Modifier.fillMaxWidth()){Column(Modifier.padding(12.dp)){Row(verticalAlignment=Alignment.CenterVertically){Column(Modifier.weight(1f)){Text(entry.meal,fontWeight=FontWeight.SemiBold);Text(entry.dish,style=MaterialTheme.typography.titleMedium);Text("${"%.0f".format(entry.portionGramsPerPerson)} г/чел. · ${"%.1f".format(entry.plannedServings)} порц.${if(entry.isReheated)" · разогрев" else ""}",style=MaterialTheme.typography.bodySmall)};Checkbox(checked=entry.isLocked,onCheckedChange={if(entry.id!=null)vm.lock(planId,entry.id,it)},enabled=entry.id!=null);Text("Фикс.",style=MaterialTheme.typography.labelSmall)};if(options.isNotEmpty()&&entry.id!=null){Box{TextButton(onClick={choices=true}){Text("Заменить блюдо ▾")};DropdownMenu(choices,{choices=false}){options.forEach{option->DropdownMenuItem(text={Text(option.name)},onClick={choices=false;vm.replace(planId,entry.id!!,option.id)})}}};};entry.memberPortions.forEach{Text("${it.name}: ${"%.0f".format(it.grams)} г",style=MaterialTheme.typography.labelSmall,color=MaterialTheme.colorScheme.onSurfaceVariant)}}}
}

@Composable fun FamilyScreen(s:PlanningState,vm:PlanningViewModel){var editing by remember{mutableStateOf<FamilyMemberDto?>(null)};var adding by remember{mutableStateOf(false)}
    Column(Modifier.fillMaxSize().padding(16.dp)){Row(Modifier.fillMaxWidth(),verticalAlignment=Alignment.CenterVertically){Text("Семья",style=MaterialTheme.typography.titleLarge,fontWeight=FontWeight.Bold);Spacer(Modifier.weight(1f));Button(onClick={adding=true}){Text("Добавить")}};Text("Общая масса на приём пищи: завтрак ${s.family.filter{it.isActive}.sumOf{it.portions.firstOrNull{p->p.mealType=="Breakfast"}?.portionGrams?:0.0}.toInt()} г · обед ${s.family.filter{it.isActive}.sumOf{it.portions.firstOrNull{p->p.mealType=="Lunch"}?.portionGrams?:0.0}.toInt()} г · ужин ${s.family.filter{it.isActive}.sumOf{it.portions.firstOrNull{p->p.mealType=="Dinner"}?.portionGrams?:0.0}.toInt()} г",style=MaterialTheme.typography.bodySmall,color=MaterialTheme.colorScheme.onSurfaceVariant,modifier=Modifier.padding(vertical=8.dp));if(s.family.isEmpty()&&!s.loading)Text("Добавьте членов семьи и задайте порции отдельно.");LazyColumn(verticalArrangement=Arrangement.spacedBy(8.dp)){items(s.family,key={it.id}){m->Card(Modifier.fillMaxWidth()){Column(Modifier.padding(12.dp)){Row(verticalAlignment=Alignment.CenterVertically){Text(m.name,Modifier.weight(1f),fontWeight=FontWeight.Bold);Text(if(m.isActive)"Активен" else "Неактивен",style=MaterialTheme.typography.labelSmall);TextButton(onClick={editing=m}){Text("Изменить")}};Text("Завтрак ${grams(m,"Breakfast")} г · Обед ${grams(m,"Lunch")} г · Ужин ${grams(m,"Dinner")} г");Row{TextButton(onClick={if(m.isActive)vm.deactivateMember(m.id)else vm.activateMember(m.id)}){Text(if(m.isActive)"Деактивировать" else "Активировать")};TextButton(onClick={vm.removeMember(m.id)}){Text("Удалить")}}}}}}
    }
    if(adding||editing!=null)MemberDialog(editing,save={id,name,b,l,d->if(id==null)vm.addMember(name,b,l,d)else vm.updateMember(id,name,b,l,d);adding=false;editing=null},close={adding=false;editing=null})
}
private fun grams(member:FamilyMemberDto,key:String)=member.portions.firstOrNull{it.mealType==key}?.portionGrams?.toInt()?.toString()?:"—"

@Composable private fun MemberDialog(member:FamilyMemberDto?,save:(Int?,String,Double,Double,Double)->Unit,close:()->Unit){var name by remember{mutableStateOf(member?.name.orEmpty())};var b by remember{mutableStateOf(member?.portions?.firstOrNull{it.mealType=="Breakfast"}?.portionGrams?.toString().orEmpty())};var l by remember{mutableStateOf(member?.portions?.firstOrNull{it.mealType=="Lunch"}?.portionGrams?.toString().orEmpty())};var d by remember{mutableStateOf(member?.portions?.firstOrNull{it.mealType=="Dinner"}?.portionGrams?.toString().orEmpty())};var error by remember{mutableStateOf<String?>(null)};AlertDialog(onDismissRequest=close,title={Text(if(member==null)"Новый член семьи" else "Порции · ${member.name}")},text={Column(Modifier.verticalScroll(rememberScrollState())){OutlinedTextField(name,{name=it},label={Text("Имя")});OutlinedTextField(b,{b=it},label={Text("Завтрак, г")},keyboardOptions=KeyboardOptions(keyboardType=KeyboardType.Decimal));OutlinedTextField(l,{l=it},label={Text("Обед, г")},keyboardOptions=KeyboardOptions(keyboardType=KeyboardType.Decimal));OutlinedTextField(d,{d=it},label={Text("Ужин, г")},keyboardOptions=KeyboardOptions(keyboardType=KeyboardType.Decimal));error?.let{Text(it,color=MaterialTheme.colorScheme.error)}}},confirmButton={TextButton(onClick={val bv=b.toDoubleOrNull();val lv=l.toDoubleOrNull();val dv=d.toDoubleOrNull();if(name.isBlank()||bv==null||lv==null||dv==null||bv<=0||lv<=0||dv<=0)error="Введите имя и положительные граммовки для всех приёмов пищи" else save(member?.id,name,bv,lv,dv)}){Text("Сохранить")}},dismissButton={TextButton(onClick=close){Text("Отмена")}})}

@Composable fun DishesScreen(s:PlanningState,vm:PlanningViewModel,legacyState:ScreenState,legacyVm:RecipesViewModel) {
    var query by remember { mutableStateOf("") }
    var category by remember { mutableIntStateOf(0) }
    var old by remember { mutableStateOf(false) }
    var editing by remember { mutableStateOf<DishDto?>(null) }
    var details by remember { mutableStateOf<DishDto?>(null) }
    var legacyDetails by remember { mutableStateOf<RecipeDto?>(null) }
    Column(Modifier.fillMaxSize().padding(horizontal=16.dp,vertical=8.dp)) {
        Row(horizontalArrangement=Arrangement.spacedBy(8.dp)) {
            FilterChip(!old,{old=false},label={Text("Блюда")})
            FilterChip(old,{old=true;legacyVm.refresh()},label={Text("Старые рецепты")})
        }
        if(old) {
            OutlinedTextField(query,{query=it;legacyVm.refresh(it.takeIf(String::isNotBlank))},modifier=Modifier.fillMaxWidth(),label={Text("Поиск рецептов")})
            Row(Modifier.fillMaxWidth(),horizontalArrangement=Arrangement.SpaceBetween) {
                Text("Старый каталог · ${legacyState.recipes.size}",fontWeight=FontWeight.SemiBold)
                TextButton(onClick={legacyVm.refresh()}){Text("Обновить")}
            }
            LazyColumn(Modifier.weight(1f)) {
                items(legacyState.recipes,key={it.id}) { recipe ->
                    Card(Modifier.fillMaxWidth().padding(vertical=4.dp)) {
                        Column(Modifier.padding(12.dp)) {
                            Text(recipe.name,fontWeight=FontWeight.Bold)
                            Text("${recipe.category.orEmpty()} · ${recipe.cookMinutes} мин · ${recipe.ingredients.size} ингредиентов")
                            TextButton(onClick={legacyDetails=recipe}){Text("Подробнее")}
                        }
                    }
                }
            }
        } else {
            Row(Modifier.fillMaxWidth(),horizontalArrangement=Arrangement.SpaceBetween,verticalAlignment=Alignment.CenterVertically) {
                Text("Каталог блюд · ${s.dishes.size}",fontWeight=FontWeight.SemiBold)
                Button(onClick={editing=DishDto(0,"",s.categories.firstOrNull()?.id?:0)}){Text("Добавить")}
            }
            OutlinedTextField(query,{query=it},modifier=Modifier.fillMaxWidth(),singleLine=true,label={Text("Найти блюдо")})
            Row(Modifier.fillMaxWidth().horizontalScroll(rememberScrollState()),horizontalArrangement=Arrangement.spacedBy(4.dp)) {
                FilterChip(category==0,{category=0},label={Text("Все")})
                s.categories.forEach { item -> FilterChip(category==item.id,{category=item.id},label={Text(item.name)}) }
            }
            val filtered=s.dishes.filter { dish ->
                (category==0||dish.categoryId==category) &&
                    (query.isBlank()||dish.name.contains(query,true)||dish.ingredients.any{it.name.contains(query,true)})
            }
            LazyColumn(Modifier.weight(1f),verticalArrangement=Arrangement.spacedBy(8.dp)) {
                items(filtered,key={it.id}) { dish ->
                    Card(Modifier.fillMaxWidth()) {
                        Column(Modifier.padding(12.dp)) {
                            Row(verticalAlignment=Alignment.CenterVertically) {
                                Text(dish.name,Modifier.weight(1f),fontWeight=FontWeight.Bold)
                                if(dish.status=="NeedsCompletion") AssistChip(onClick={details=dish},label={Text("Требует заполнения")}) else Text("Готов")
                            }
                            Text("${dish.category?:s.categories.firstOrNull{it.id==dish.categoryId}?.name.orEmpty()} · ${dish.cookingTime?:"—"} мин · выход ${dish.defaultPortionGrams?.let{"%.0f г".format(it)}?:"не задан"}",style=MaterialTheme.typography.bodySmall)
                            Text("${dish.ingredients.size} ингредиентов${dish.caloriesPer100Grams?.let{" · ${it.toInt()} ккал/100 г"}.orEmpty()}")
                            Row {
                                TextButton(onClick={details=dish}){Text("Состав")}
                                TextButton(onClick={editing=dish}){Text("Изменить")}
                                if(dish.status=="NeedsCompletion") TextButton(onClick={vm.markDishReady(dish.id)}){Text("Готов")}
                            }
                        }
                    }
                }
            }
        }
    }
    editing?.let { dish -> DishEditorDialog(dish.takeIf{it.id!=0},s.categories,{input->vm.saveDish(input,dish.id.takeIf{it!=0});editing=null},{editing=null}) }
    details?.let { dish ->
        AlertDialog(onDismissRequest={details=null},title={Text(dish.name)},text={
            Column(Modifier.heightIn(max=480.dp).verticalScroll(rememberScrollState())) {
                Text(dish.description.orEmpty())
                Text("${dish.category.orEmpty()} · ${dish.status}")
                Text("Выход: ${dish.defaultPortionGrams?.let{"%.0f г".format(it)}?:"не указан"}")
                Text("Состав",fontWeight=FontWeight.Bold)
                dish.ingredients.forEach{Text("• ${it.name} — ${it.quantity} ${it.unit}")}
                Text("Приготовление",fontWeight=FontWeight.Bold)
                dish.steps.sortedBy{it.stepNumber}.forEach{Text("${it.stepNumber}. ${it.instruction}")}
                val nutrition=listOf(dish.caloriesPer100Grams?.let{"Ккал ${it}"},dish.proteinPer100Grams?.let{"Б ${it}"},dish.fatPer100Grams?.let{"Ж ${it}"},dish.carbohydratesPer100Grams?.let{"У ${it}"}).filterNotNull()
                Text(if(nutrition.isEmpty())"КБЖУ: нет подтверждённых данных" else nutrition.joinToString(" · "))
            }
        },confirmButton={TextButton(onClick={details=null}){Text("Закрыть")}})
    }
    legacyDetails?.let { recipe ->
        AlertDialog(onDismissRequest={legacyDetails=null},title={Text(recipe.name)},text={
            Column(Modifier.heightIn(max=420.dp).verticalScroll(rememberScrollState())) {
                Text(recipe.description.orEmpty())
                recipe.ingredients.forEach{Text("• ${it.name} ${it.quantity?:""} ${it.unit}")}
                recipe.steps.forEach{Text("${it.order}. ${it.instruction}")}
            }
        },confirmButton={TextButton(onClick={legacyDetails=null}){Text("Закрыть")}})
    }
}
@Composable private fun DishEditorDialog(dish:DishDto?,categories:List<DishCategoryDto>,save:(DishWriteDto)->Unit,close:()->Unit){var name by remember{mutableStateOf(dish?.name.orEmpty())};var categoryId by remember{mutableIntStateOf(dish?.categoryId?:categories.firstOrNull()?.id?:0)};var description by remember{mutableStateOf(dish?.description.orEmpty())};var minutes by remember{mutableStateOf(dish?.cookingTime?.toString().orEmpty())};var yield by remember{mutableStateOf(dish?.defaultPortionGrams?.toString().orEmpty())};var ingredientText by remember{mutableStateOf(dish?.ingredients?.joinToString("\n"){"${it.name}|${it.quantity}|${it.unit}"}.orEmpty())};var stepsText by remember{mutableStateOf(dish?.steps?.sortedBy{it.stepNumber}?.joinToString("\n"){it.instruction}.orEmpty())};var ready by remember{mutableStateOf(dish?.status=="Ready")};var categoryMenu by remember{mutableStateOf(false)};var error by remember{mutableStateOf<String?>(null)}
    AlertDialog(onDismissRequest=close,title={Text(if(dish==null)"Новое блюдо" else "Изменить блюдо")},text={Column(Modifier.heightIn(max=540.dp).verticalScroll(rememberScrollState())){OutlinedTextField(name,{name=it},label={Text("Название")});Box{TextButton(onClick={categoryMenu=true}){Text(categories.firstOrNull{it.id==categoryId}?.name?:"Выберите категорию")};DropdownMenu(categoryMenu,{categoryMenu=false}){categories.forEach{DropdownMenuItem(text={Text(it.name)},onClick={categoryId=it.id;categoryMenu=false})}}};OutlinedTextField(description,{description=it},label={Text("Описание")});OutlinedTextField(minutes,{minutes=it},label={Text("Время, минут")},keyboardOptions=KeyboardOptions(keyboardType=KeyboardType.Number));OutlinedTextField(yield,{yield=it},label={Text("Выход готового блюда, г")},keyboardOptions=KeyboardOptions(keyboardType=KeyboardType.Decimal));OutlinedTextField(ingredientText,{ingredientText=it},label={Text("Ингредиенты: название|количество|единица")},minLines=3);OutlinedTextField(stepsText,{stepsText=it},label={Text("Шаги приготовления, по одному на строку")},minLines=3);Row(verticalAlignment=Alignment.CenterVertically){Checkbox(ready,{ready=it});Text("Рецепт заполнен и готов к меню")};error?.let{Text(it,color=MaterialTheme.colorScheme.error)}}},confirmButton={TextButton(onClick={val ings=ingredientText.lines().filter{it.isNotBlank()}.mapNotNull{line->val a=line.split('|');val q=a.getOrNull(1)?.trim()?.toDoubleOrNull();if(a.size==3&&a[0].isNotBlank()&&q!=null&&q>0)DishIngredientWriteDto(a[0].trim(),q,a[2].trim())else null};val steps=stepsText.lines().map{it.trim()}.filter{it.isNotBlank()};val out=yield.toDoubleOrNull();if(name.isBlank()||categoryId<=0)error="Введите название и категорию" else if(ready&&(out==null||out<=0||ings.isEmpty()||steps.isEmpty()))error="Для готового рецепта нужны выход, ингредиенты и шаги" else if(ingredientText.lines().count{it.isNotBlank()}!=ings.size)error="Исправьте строки состава: название|количество|единица" else save(DishWriteDto(name,categoryId,description.ifBlank{null},minutes.toIntOrNull(),out,null,null,null,null,"Android",ings,steps,null,if(ready)"Ready" else "NeedsCompletion"))}){Text("Сохранить")}},dismissButton={TextButton(onClick=close){Text("Отмена")}})
}
@Composable fun ShoppingScreen(s:PlanningState,vm:PlanningViewModel){
    var listId by remember{mutableIntStateOf(0)}
    var pantryMode by remember{mutableStateOf(false)}
    var addPantry by remember{mutableStateOf(false)}
    var editPantry by remember{mutableStateOf<PantryDto?>(null)}
    var qtyItem by remember{mutableStateOf<PlanningListItemDto?>(null)}
    var actualItem by remember{mutableStateOf<PlanningListItemDto?>(null)}
    var shareText by remember{mutableStateOf<String?>(null)}
    val context=LocalContext.current
    Column(Modifier.fillMaxSize().padding(16.dp)) {
        Row(horizontalArrangement=Arrangement.spacedBy(8.dp)) {
            FilterChip(!pantryMode,{pantryMode=false},label={Text("Покупки")})
            FilterChip(pantryMode,{pantryMode=true},label={Text("Запасы дома")})
        }
        if(pantryMode) {
            Row(Modifier.fillMaxWidth(),verticalAlignment=Alignment.CenterVertically){Text("Запасы",style=MaterialTheme.typography.titleLarge,fontWeight=FontWeight.Bold);Spacer(Modifier.weight(1f));Button(onClick={addPantry=true}){Text("Добавить")}}
            if(s.pantry.isEmpty())Text("Добавьте продукты, которые уже есть дома.")
            LazyColumn(verticalArrangement=Arrangement.spacedBy(8.dp)){items(s.pantry,key={it.id}){p->Card(Modifier.fillMaxWidth()){Row(Modifier.fillMaxWidth().padding(12.dp),verticalAlignment=Alignment.CenterVertically){Column(Modifier.weight(1f)){Text(p.ingredient?.name?:"Продукт #${p.ingredientId}",fontWeight=FontWeight.SemiBold);Text("${p.quantity} ${p.unit}")};TextButton(onClick={editPantry=p}){Text("Изменить")};TextButton(onClick={vm.deletePantry(p.id)}){Text("Удалить")}}}}}
        } else {
            Row(Modifier.fillMaxWidth(),verticalAlignment=Alignment.CenterVertically){Text("Списки покупок",style=MaterialTheme.typography.titleLarge,fontWeight=FontWeight.Bold);Spacer(Modifier.weight(1f));if(s.plans.isNotEmpty())TextButton(onClick={val plan=s.plans.first();vm.createShoppingList("Покупки · ${plan.name}",plan,plan.startDate,plan.endDate)}){Text("Из меню")}}
            if(s.shoppingLists.isEmpty()&&!s.loading)Text("Сформируйте список из сохранённого меню.")
            if(s.shoppingLists.isNotEmpty()) {
                if(s.shoppingLists.none{it.id==listId})listId=s.shoppingLists.first().id
                val list=s.shoppingLists.first{it.id==listId}
                var expanded by remember{mutableStateOf(false)}
                Box{TextButton(onClick={expanded=true}){Text("${list.name} · ${list.startDate}—${list.endDate} ▾")};DropdownMenu(expanded,{expanded=false}){s.shoppingLists.forEach{l->DropdownMenuItem(text={Text(l.name)},onClick={listId=l.id;expanded=false})}}}
                Text("План: ${money(list.totalEstimatedCost)} · факт: ${money(list.totalActualCost)}",style=MaterialTheme.typography.bodySmall)
                Row(horizontalArrangement=Arrangement.spacedBy(8.dp)){OutlinedButton(onClick={vm.copyShoppingList(list.id)}){Text("Копировать нужное")};OutlinedButton(onClick={vm.copyShoppingList(list.id);shareText="Подготовка списка…"}){Text("Поделиться")}}
                val order=s.ingredientCategories.associate{it.name to it.sortOrder}
                val groups=list.items.groupBy{it.category?:"Без категории"}.entries.sortedWith(compareBy({if(it.key=="Без категории")Int.MAX_VALUE else order[it.key]?:Int.MAX_VALUE-1},{it.key}))
                LazyColumn(Modifier.weight(1f),verticalArrangement=Arrangement.spacedBy(8.dp)) {
                    groups.forEach{(category,rows)->
                        item(key="category-$category"){Text("$category · ${money(rows.sumOf{it.estimatedPrice?:0.0})}${if(rows.any{it.estimatedPrice==null})" · есть неизвестные цены" else ""}",Modifier.padding(top=8.dp),fontWeight=FontWeight.Bold)}
                        items(rows,key={it.id}){item->ShoppingItemCard(item,onHome={qtyItem=item},onBought={checked->if(checked)actualItem=item else vm.updateShoppingItem(item,purchased=false)},onDelete={vm.deleteShoppingItem(item.id)})}
                    }
                }
            } else Spacer(Modifier.weight(1f))
        }
    }
    qtyItem?.let{item->QuantityDialog(title="Сколько ${item.name} есть дома?",initial=item.availableQuantity.toString(),unit=item.unit,save={value->vm.updateShoppingItem(item,available=value);qtyItem=null},close={qtyItem=null})}
    actualItem?.let{item->MoneyDialog(item=item,currency=s.budget?.currency?:"RUB",save={price->vm.updateShoppingItem(item,purchased=true,actualPrice=price);actualItem=null},close={actualItem=null})}
    if(addPantry)PantryDialog(s.ingredients,null,{ing,quantity,unit->vm.addPantry(ing,quantity,unit);addPantry=false},{addPantry=false})
    editPantry?.let{item->PantryDialog(s.ingredients,item,{ing,quantity,unit->vm.updatePantry(item,quantity,unit);editPantry=null},{editPantry=null})}
    LaunchedEffect(s.copiedText){s.copiedText?.let{shareText=it}}
    shareText?.let{txt->AlertDialog(onDismissRequest={shareText=null},title={Text("Список готов")},text={Text(if(txt=="Подготовка списка…")"Запрашиваю данные сервера…" else "Скопируйте или отправьте список через меню Android.")},confirmButton={Row{TextButton(onClick={if(txt!="Подготовка списка…"){val clipboard=android.content.ClipData.newPlainText("Список покупок",txt);(context.getSystemService(android.content.Context.CLIPBOARD_SERVICE) as android.content.ClipboardManager).setPrimaryClip(clipboard);shareText=null}}){Text("Копировать")};TextButton(onClick={if(txt!="Подготовка списка…"){context.startActivity(Intent.createChooser(Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT,txt),"Отправить список"));shareText=null}}){Text("Отправить")}}},dismissButton={TextButton(onClick={shareText=null}){Text("Закрыть")}})}
}
@Composable private fun MoneyDialog(item:PlanningListItemDto,currency:String,save:(Double?)->Unit,close:()->Unit){
    var text by remember{mutableStateOf(item.actualPrice?.toString().orEmpty())}
    var error by remember{mutableStateOf<String?>(null)}
    AlertDialog(onDismissRequest=close,title={Text("Покупка · ${item.name}")},text={Column{Text("Введите фактически потраченную сумму или оставьте пустым.");OutlinedTextField(text,{text=it},label={Text("Сумма ($currency)")},keyboardOptions=KeyboardOptions(keyboardType=KeyboardType.Decimal));error?.let{Text(it,color=MaterialTheme.colorScheme.error)}}},confirmButton={TextButton(onClick={val value=text.replace(',','.').toDoubleOrNull();if(text.isNotBlank()&&(value==null||value<0))error="Введите сумму от нуля или оставьте поле пустым" else save(value)}){Text("Отметить купленным")}},dismissButton={TextButton(onClick=close){Text("Отмена")}})
}
@Composable private fun ShoppingItemCard(item:PlanningListItemDto,onHome:()->Unit,onBought:(Boolean)->Unit,onDelete:()->Unit){Card(Modifier.fillMaxWidth()){Column(Modifier.padding(12.dp)){Row(verticalAlignment=Alignment.CenterVertically){Column(Modifier.weight(1f)){Text(item.name,fontWeight=FontWeight.SemiBold);Text("Нужно ${item.requiredQuantity} ${item.unit} · дома ${item.availableQuantity} ${item.unit}",style=MaterialTheme.typography.bodySmall);Text("Купить ${item.purchaseQuantity} ${item.unit} · ${money(item.estimatedPrice)}",color=MaterialTheme.colorScheme.primary)};Checkbox(item.isPurchased,onBought)};Row{TextButton(onClick=onHome){Text("Изменить запас")};TextButton(onClick=onDelete){Text("Убрать")}}}}}
@Composable private fun QuantityDialog(title:String,initial:String,unit:String,save:(Double)->Unit,close:()->Unit){var text by remember{mutableStateOf(initial)};var error by remember{mutableStateOf<String?>(null)};AlertDialog(onDismissRequest=close,title={Text(title)},text={Column{OutlinedTextField(text,{text=it},label={Text("Количество ($unit)")},keyboardOptions=KeyboardOptions(keyboardType=KeyboardType.Decimal));error?.let{Text(it,color=MaterialTheme.colorScheme.error)}}},confirmButton={TextButton(onClick={val v=text.replace(',','.').toDoubleOrNull();if(v==null||v<0)error="Введите число от нуля" else save(v)}){Text("Сохранить")}},dismissButton={TextButton(onClick=close){Text("Отмена")}})}
@Composable private fun PantryDialog(ingredients:List<IngredientDto>,item:PantryDto?,save:(Int,Double,String)->Unit,close:()->Unit){var ingredientId by remember{mutableIntStateOf(item?.ingredientId?:ingredients.firstOrNull()?.id?:0)};var quantity by remember{mutableStateOf(item?.quantity?.toString().orEmpty())};var unit by remember{mutableStateOf(item?.unit?:ingredients.firstOrNull{it.id==ingredientId}?.defaultUnit?:"г")};var menu by remember{mutableStateOf(false)};var error by remember{mutableStateOf<String?>(null)};AlertDialog(onDismissRequest=close,title={Text(if(item==null)"Добавить запас" else "Изменить запас")},text={Column{if(ingredients.isEmpty())Text("В каталоге нет ингредиентов")else Box{TextButton(onClick={menu=true}){Text(ingredients.firstOrNull{it.id==ingredientId}?.name?:"Выберите продукт")};DropdownMenu(menu,{menu=false}){ingredients.forEach{DropdownMenuItem(text={Text(it.name)},onClick={ingredientId=it.id;unit=it.defaultUnit;menu=false})}}};OutlinedTextField(quantity,{quantity=it},label={Text("Количество")},keyboardOptions=KeyboardOptions(keyboardType=KeyboardType.Decimal));OutlinedTextField(unit,{unit=it},label={Text("Единица измерения")});error?.let{Text(it,color=MaterialTheme.colorScheme.error)}}},confirmButton={TextButton(enabled=ingredients.isNotEmpty(),onClick={val v=quantity.replace(',','.').toDoubleOrNull();if(v==null||v<0||unit.isBlank())error="Проверьте количество и единицу" else save(ingredientId,v,unit)}){Text("Сохранить")}},dismissButton={TextButton(onClick=close){Text("Отмена")}})}

@Composable fun SettingsScreen(s:PlanningState,vm:PlanningViewModel,households:List<HouseholdChoiceDto> = emptyList(),onSwitchHousehold:(Int)->Unit={},accountError:String?=null,onLogout:()->Unit={}){
    val context=LocalContext.current
    var url by remember(context){mutableStateOf(ApiClient.baseUrl(context))}
    var monthly by remember{mutableStateOf(s.budget?.monthlyBudget?.toString().orEmpty())}
    var weekly by remember{mutableStateOf(s.budget?.weeklyBudget?.toString().orEmpty())}
    var currency by remember{mutableStateOf(s.budget?.currency?:"RUB")}
    var calories by remember{mutableStateOf(s.nutrition?.isCaloriesEnabled?:false)}
    var macros by remember{mutableStateOf(s.nutrition?.isMacrosEnabled?:false)}
    var inviteEmail by remember{mutableStateOf("")}
    var inviteToken by remember{mutableStateOf("")}
    val picker=rememberLauncherForActivityResult(ActivityResultContracts.GetContent()){uri->
        if(uri==null)return@rememberLauncherForActivityResult
        val name=uri.lastPathSegment?.substringAfterLast('/')?.takeIf{it.endsWith(".xlsx",true)}?:"menu.xlsx"
        val bytes=context.contentResolver.openInputStream(uri)?.use{it.readBytes()}
        if(bytes==null)vm.clearError() else vm.importExcel(name,bytes)
    }
    LaunchedEffect(s.budget){monthly=s.budget?.monthlyBudget?.toString().orEmpty();weekly=s.budget?.weeklyBudget?.toString().orEmpty();currency=s.budget?.currency?:"RUB"}
    LaunchedEffect(s.nutrition){calories=s.nutrition?.isCaloriesEnabled?:false;macros=s.nutrition?.isMacrosEnabled?:false}
    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(16.dp)){
        Text("Настройки",style=MaterialTheme.typography.titleLarge,fontWeight=FontWeight.Bold)
        Text("API",style=MaterialTheme.typography.titleMedium,modifier=Modifier.padding(top=12.dp))
        OutlinedTextField(url,{url=it},modifier=Modifier.fillMaxWidth(),label={Text("Адрес сервера")},singleLine=true)
        Text("Для Android Emulator: http://10.0.2.2:5050/. Для устройства задайте HTTPS-адрес сервера.",style=MaterialTheme.typography.bodySmall)
        Row(horizontalArrangement=Arrangement.spacedBy(8.dp)){Button(onClick={vm.setApiUrl(context,url)}){Text("Сохранить адрес")};OutlinedButton(onClick=vm::checkConnection){Text("Проверить")}}
        Text(if(s.connected==true)"Соединение установлено" else if(s.connected==false)"Нет соединения" else "Статус не проверен",color=if(s.connected==true)MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurfaceVariant)
        OutlinedButton(onClick=vm::refresh){Text("Обновить данные")}
        HorizontalDivider(Modifier.padding(vertical=12.dp))
        Text("Импорт Excel",style=MaterialTheme.typography.titleMedium)
        Text("Файл загружается только на сервер. HouseholdId берётся из сессии, а не из книги.",style=MaterialTheme.typography.bodySmall)
        Button(onClick={picker.launch("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")},enabled=!s.saving){Text(if(s.saving)"Импорт…" else "Выбрать .xlsx")}
        s.lastImport?.let{Text("Пакет #${it.batchId}"+if(it.alreadyImported)" уже был загружен" else " создан · неполных блюд ${it.incompleteDishes}")}
        HorizontalDivider(Modifier.padding(vertical=12.dp))
        Text("Бюджет",style=MaterialTheme.typography.titleMedium)
        OutlinedTextField(monthly,{monthly=it},label={Text("Месячный бюджет")},keyboardOptions=KeyboardOptions(keyboardType=KeyboardType.Decimal))
        OutlinedTextField(weekly,{weekly=it},label={Text("Недельный бюджет")},keyboardOptions=KeyboardOptions(keyboardType=KeyboardType.Decimal))
        OutlinedTextField(currency,{currency=it},label={Text("Валюта, например RUB")})
        Button(onClick={vm.saveBudget(monthly.toDoubleOrNull(),weekly.toDoubleOrNull(),currency)}){Text("Сохранить бюджет")}
        s.budgetSummary?.let{b->Card(Modifier.fillMaxWidth().padding(top=8.dp)){Column(Modifier.padding(12.dp)){Text("Расходы за месяц",fontWeight=FontWeight.Bold);Text("План: ${money(b.estimatedCost,b.currency)} · факт: ${money(b.actualCost,b.currency)}");Text("Остаток: ${money(b.remainingBudget,b.currency)} · прогноз: ${money(b.forecastCost,b.currency)}");if(b.unknownPriceItems>0)Text("Неизвестная цена у ${b.unknownPriceItems} поз.");if(b.isOverBudget)Text("Прогноз превышает месячный бюджет",color=MaterialTheme.colorScheme.error);b.categories.forEach{Text("${it.category}: план ${money(it.estimatedCost,b.currency)}, факт ${money(it.actualCost,b.currency)}",style=MaterialTheme.typography.bodySmall)}}}}
        HorizontalDivider(Modifier.padding(vertical=12.dp))
        Text("Питание",style=MaterialTheme.typography.titleMedium)
        Row(verticalAlignment=Alignment.CenterVertically){Checkbox(calories,{calories=it});Text("Показывать калорийность")}
        Row(verticalAlignment=Alignment.CenterVertically){Checkbox(macros,{macros=it});Text("Показывать БЖУ")}
        Button(onClick={vm.saveNutrition(calories,macros,s.nutrition?.dailyCalorieTarget,s.nutrition?.proteinTarget,s.nutrition?.fatTarget,s.nutrition?.carbohydratesTarget)}){Text("Сохранить настройки питания")}
        HorizontalDivider(Modifier.padding(vertical=12.dp))
        Text("Семья и доступ",style=MaterialTheme.typography.titleMedium)
        accountError?.let{Text(it,color=MaterialTheme.colorScheme.error)}
        if(households.size>1){
            households.forEach{house->
                FilterChip(selected=house.id==ApiClient.currentHouseholdId(context),onClick={onSwitchHousehold(house.id)},label={Text("${house.name} · ${house.role}")})
            }
        }
        OutlinedTextField(inviteEmail,{inviteEmail=it},label={Text("Email для приглашения")},singleLine=true,modifier=Modifier.fillMaxWidth())
        Button(onClick={ApiClient.currentHouseholdId(context)?.let{vm.invite(it,inviteEmail)}},enabled=inviteEmail.contains('@')){Text("Создать приглашение")}
        s.lastInviteToken?.let{Text("Токен приглашения: $it",style=MaterialTheme.typography.bodySmall)}
        OutlinedTextField(inviteToken,{inviteToken=it},label={Text("Токен приглашения")},singleLine=true,modifier=Modifier.fillMaxWidth())
        OutlinedButton(onClick={vm.acceptInvite(inviteToken)},enabled=inviteToken.isNotBlank()){Text("Принять приглашение")}
        HorizontalDivider(Modifier.padding(vertical=12.dp))
        Text("Аккаунт",style=MaterialTheme.typography.titleMedium)
        Text("Домохозяйство #${ApiClient.currentHouseholdId(context)?:"—"}")
        OutlinedButton(onClick=onLogout){Text("Выйти")}
        Text("Версия 1.0",Modifier.padding(top=12.dp),style=MaterialTheme.typography.bodySmall)
    }
}

@Composable fun MenuScreenContent(s:PlanningState,vm:PlanningViewModel) {
    MainMenuScreen(s, vm)
}
@Composable fun ShoppingScreenOnly(s:PlanningState,vm:PlanningViewModel) {
    ShoppingScreen(s, vm)
}
@Composable fun PantryScreenOnly(s:PlanningState,vm:PlanningViewModel) {
    FamilyScreen(s, vm)
}
