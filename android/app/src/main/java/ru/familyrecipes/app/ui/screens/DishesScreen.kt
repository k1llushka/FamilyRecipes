package ru.familyrecipes.app.ui.screens

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Add
import androidx.compose.material.icons.outlined.Delete
import androidx.compose.material.icons.outlined.Edit
import androidx.compose.material.icons.outlined.RestaurantMenu
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.FilterChip
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import ru.familyrecipes.app.AppViewModel
import ru.familyrecipes.app.UiState
import ru.familyrecipes.app.data.DishDto
import ru.familyrecipes.app.data.DishIngredientWriteDto
import ru.familyrecipes.app.data.DishWriteDto
import ru.familyrecipes.app.ui.Fmt
import ru.familyrecipes.app.ui.components.*
import ru.familyrecipes.app.ui.theme.AppColors
import ru.familyrecipes.app.ui.theme.AppSpacing
import ru.familyrecipes.app.ui.theme.AppTypography

@Composable
fun DishesScreen(state: UiState, vm: AppViewModel) {
    var query by rememberSaveable { mutableStateOf("") }
    var categoryId by rememberSaveable { mutableStateOf<Int?>(null) }
    var onlyReady by rememberSaveable { mutableStateOf(false) }
    var editing by remember { mutableStateOf<DishDto?>(null) }
    var creating by rememberSaveable { mutableStateOf(false) }
    var confirmClear by rememberSaveable { mutableStateOf(false) }

    val filtered = state.dishes.filter { d ->
        (categoryId == null || d.categoryId == categoryId) &&
                (!onlyReady || d.isReady) &&
                (query.isBlank() || d.name.contains(query, ignoreCase = true))
    }

    LazyColumn(Modifier.fillMaxSize().padding(horizontal = AppSpacing.l), verticalArrangement = Arrangement.spacedBy(AppSpacing.m)) {
        item { Spacer(Modifier.height(AppSpacing.s)) }
        item { Text("Блюда", style = AppTypography.title(), color = AppColors.TerracottaDeep) }
        item { Text("Каталог рецептов вашей семьи", style = AppTypography.body(14), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.68f)) }

        item {
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                SecondaryActionButton("Добавить блюдо", onClick = { creating = true })
            }
        }
        item { AppTextField(query, { query = it }, label = "Поиск", placeholder = "Название блюда") }
        item {
            Row(Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                FilterChip(selected = categoryId == null, onClick = { categoryId = null }, label = { Text("Все") })
                FilterChip(selected = onlyReady, onClick = { onlyReady = !onlyReady }, label = { Text("Готовые") })
                state.categories.forEach { cat ->
                    FilterChip(selected = categoryId == cat.id, onClick = { categoryId = if (categoryId == cat.id) null else cat.id }, label = { Text(cat.name) })
                }
            }
        }

        if (state.loading && state.dishes.isEmpty()) item { LoadingBlock() }
        state.error?.let { item { ErrorBlock(it) { vm.refreshAll() } } }

        if (filtered.isEmpty() && !state.loading) {
            item { AppCard { EmptyState("Ничего не найдено", "Измените фильтры или добавьте новое блюдо.") { Icon(Icons.Outlined.RestaurantMenu, null, tint = AppColors.Terracotta) } } }
        }

        items(filtered, key = { it.id }) { dish ->
            AppCard {
                Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.Top) {
                    Column(Modifier.weight(1f)) {
                        Text(dish.name, style = AppTypography.heading(15))
                        Text(
                            listOfNotNull(dish.category, dish.cookingTime?.let { "$it мин" }, dish.defaultPortionGrams?.let { Fmt.grams(it) }).joinToString(" · "),
                            style = AppTypography.caption(12),
                            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.65f)
                        )
                        Text(if (dish.isReady) "Готово" else "Нужно доработать", style = AppTypography.caption(11), color = if (dish.isReady) AppColors.Sage else AppColors.Amber)
                    }
                    Row {
                        IconButton(onClick = { editing = dish }) { Icon(Icons.Outlined.Edit, contentDescription = "Редактировать") }
                        IconButton(onClick = { vm.deleteDish(dish.id) }) { Icon(Icons.Outlined.Delete, contentDescription = "Удалить") }
                    }
                }
            }
        }

        item {
            if (state.dishes.isNotEmpty()) {
                TextButton(onClick = { confirmClear = true }) { Text("Очистить каталог", color = MaterialTheme.colorScheme.error) }
            }
        }
        item { Spacer(Modifier.height(20.dp)) }
    }

    if (creating || editing != null) {
        DishEditorDialog(
            initial = editing,
            categories = state.categories,
            onDismiss = { creating = false; editing = null },
            onSave = { input, id ->
                vm.saveDish(input, id); creating = false; editing = null
            }
        )
    }
    if (confirmClear) {
        AlertDialog(
            onDismissRequest = { confirmClear = false },
            confirmButton = { TextButton(onClick = { confirmClear = false; vm.clearAllDishes() }) { Text("Очистить") } },
            dismissButton = { TextButton(onClick = { confirmClear = false }) { Text("Отмена") } },
            title = { Text("Очистить каталог?") },
            text = { Text("Используемые в меню блюда будут архивированы, остальные удалены.") }
        )
    }
}

@Composable
private fun DishEditorDialog(
    initial: DishDto?,
    categories: List<ru.familyrecipes.app.data.DishCategoryDto>,
    onDismiss: () -> Unit,
    onSave: (DishWriteDto, Int?) -> Unit
) {
    var name by rememberSaveable { mutableStateOf(initial?.name ?: "") }
    var categoryId by rememberSaveable { mutableStateOf(initial?.categoryId ?: categories.firstOrNull()?.id) }
    var description by rememberSaveable { mutableStateOf(initial?.description ?: "") }
    var cookingTime by rememberSaveable { mutableStateOf(initial?.cookingTime?.toString() ?: "") }
    var portion by rememberSaveable { mutableStateOf(initial?.defaultPortionGrams?.let { Fmt.qty(it) } ?: "") }
    var calories by rememberSaveable { mutableStateOf(initial?.caloriesPer100Grams?.let { Fmt.qty(it) } ?: "") }
    var protein by rememberSaveable { mutableStateOf(initial?.proteinPer100Grams?.let { Fmt.qty(it) } ?: "") }
    var fat by rememberSaveable { mutableStateOf(initial?.fatPer100Grams?.let { Fmt.qty(it) } ?: "") }
    var carbs by rememberSaveable { mutableStateOf(initial?.carbohydratesPer100Grams?.let { Fmt.qty(it) } ?: "") }
    var ingredientsText by rememberSaveable { mutableStateOf(initial?.ingredients?.joinToString("\n") { "${it.name};${Fmt.qty(it.quantity)};${it.unit}" } ?: "") }
    var stepsText by rememberSaveable { mutableStateOf(initial?.steps?.sortedBy { it.stepNumber }?.joinToString("\n") { it.instruction } ?: "") }
    var statusReady by rememberSaveable { mutableStateOf(initial?.isReady ?: false) }

    AlertDialog(
        onDismissRequest = onDismiss,
        confirmButton = {
            TextButton(onClick = {
                val catId = categoryId ?: return@TextButton
                val ingredients = ingredientsText.lines().mapNotNull { line ->
                    val parts = line.split(";").map { it.trim() }
                    if (parts.size < 3 || parts[0].isBlank()) null else {
                        val q = Fmt.parseDecimal(parts[1]) ?: return@mapNotNull null
                        DishIngredientWriteDto(parts[0], q, parts[2].ifBlank { "г" })
                    }
                }
                val steps = stepsText.lines().map { it.trim() }.filter { it.isNotBlank() }
                val input = DishWriteDto(
                    name = name.trim(),
                    categoryId = catId,
                    description = description.ifBlank { null },
                    cookingTime = cookingTime.toIntOrNull(),
                    defaultPortionGrams = Fmt.parseDecimal(portion),
                    caloriesPer100Grams = Fmt.parseDecimal(calories),
                    proteinPer100Grams = Fmt.parseDecimal(protein),
                    fatPer100Grams = Fmt.parseDecimal(fat),
                    carbohydratesPer100Grams = Fmt.parseDecimal(carbs),
                    source = initial?.source ?: "Android",
                    ingredients = ingredients,
                    steps = steps,
                    cookingLossPercent = initial?.cookingLossPercent,
                    status = if (statusReady) "Ready" else "NeedsCompletion"
                )
                onSave(input, initial?.id)
            }, enabled = name.isNotBlank() && categoryId != null) { Text("Сохранить") }
        },
        dismissButton = { TextButton(onClick = onDismiss) { Text("Отмена") } },
        title = { Text(if (initial == null) "Новое блюдо" else "Редактирование блюда") },
        text = {
            LazyColumn(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                item { AppTextField(name, { name = it }, label = "Название") }
                item {
                    Text("Категория", style = AppTypography.caption(12), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.7f))
                    Row(Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                        categories.forEach { cat -> FilterChip(selected = categoryId == cat.id, onClick = { categoryId = cat.id }, label = { Text(cat.name) }) }
                    }
                }
                item { AppTextField(description, { description = it }, label = "Описание", singleLine = false, minLines = 2) }
                item { AppTextField(cookingTime, { cookingTime = it.filter(Char::isDigit) }, label = "Время готовки, мин", keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number)) }
                item { AppTextField(portion, { portion = it }, label = "Порция, г", keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal)) }
                item { AppTextField(calories, { calories = it }, label = "Ккал на 100 г", keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal)) }
                item { Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    AppTextField(protein, { protein = it }, label = "Белки", modifier = Modifier.weight(1f), keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal))
                    AppTextField(fat, { fat = it }, label = "Жиры", modifier = Modifier.weight(1f), keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal))
                    AppTextField(carbs, { carbs = it }, label = "Углев.", modifier = Modifier.weight(1f), keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal))
                } }
                item { AppTextField(ingredientsText, { ingredientsText = it }, label = "Ингредиенты (по строке: название;кол-во;ед.)", singleLine = false, minLines = 3) }
                item { AppTextField(stepsText, { stepsText = it }, label = "Шаги (каждый с новой строки)", singleLine = false, minLines = 3) }
                item { Row(verticalAlignment = Alignment.CenterVertically) { FilterChip(selected = statusReady, onClick = { statusReady = !statusReady }, label = { Text(if (statusReady) "Статус: готово" else "Статус: черновик") }) } }
            }
        }
    )
}
