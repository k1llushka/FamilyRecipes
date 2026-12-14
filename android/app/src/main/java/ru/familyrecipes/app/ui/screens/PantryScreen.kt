package ru.familyrecipes.app.ui.screens

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Add
import androidx.compose.material.icons.outlined.Delete
import androidx.compose.material.icons.outlined.Kitchen
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.FilterChip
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
import ru.familyrecipes.app.data.PantryDto
import ru.familyrecipes.app.ui.Fmt
import ru.familyrecipes.app.ui.components.*
import ru.familyrecipes.app.ui.theme.AppColors
import ru.familyrecipes.app.ui.theme.AppSpacing
import ru.familyrecipes.app.ui.theme.AppTypography

@Composable
fun PantryScreen(state: UiState, vm: AppViewModel) {
    var showAdd by rememberSaveable { mutableStateOf(false) }
    var editItem by remember { mutableStateOf<PantryDto?>(null) }

    LazyColumn(Modifier.fillMaxSize().padding(horizontal = AppSpacing.l), verticalArrangement = Arrangement.spacedBy(AppSpacing.m)) {
        item { Spacer(Modifier.height(AppSpacing.s)) }
        item { Text("Кладовая", style = AppTypography.title(), color = AppColors.TerracottaDeep) }
        item { Text("Что уже есть дома — это учитывается в списке покупок", style = AppTypography.body(14), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.68f)) }
        item { Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) { SecondaryActionButton("Добавить продукт", onClick = { showAdd = true }) ; SecondaryActionButton("Обновить", onClick = { vm.refreshAll() }) } }

        if (state.loading && state.pantry.isEmpty()) item { LoadingBlock() }
        state.error?.let { item { ErrorBlock(it) { vm.refreshAll() } } }

        if (state.pantry.isEmpty() && !state.loading) {
            item { AppCard { EmptyState("Кладовая пуста", "Добавьте продукты, которые уже есть дома.") { Icon(Icons.Outlined.Kitchen, null, tint = AppColors.Terracotta) } } }
        }

        items(state.pantry, key = { it.id }) { item ->
            AppCard(onClick = { editItem = item }) {
                Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                    Column(Modifier.weight(1f)) {
                        Text(item.displayName, style = AppTypography.heading(15))
                        Text("${Fmt.qty(item.quantity, item.unit)}${item.category?.let { " · $it" } ?: ""}", style = AppTypography.caption(12), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.65f))
                        item.expirationDate?.let { Text("Годен до ${Fmt.date(it)}", style = AppTypography.caption(11), color = AppColors.Amber) }
                    }
                    IconButton(onClick = { vm.deletePantry(item.id) }) { Icon(Icons.Outlined.Delete, contentDescription = "Удалить") }
                }
            }
        }
        item { Spacer(Modifier.height(20.dp)) }
    }

    if (showAdd) {
        PantryDialog(
            title = "Добавить в кладовую",
            ingredients = state.ingredients,
            initial = null,
            onDismiss = { showAdd = false },
            onSave = { ingredientId, qty, unit, exp ->
                vm.addPantry(ingredientId, qty, unit, exp); showAdd = false
            }
        )
    }
    editItem?.let { item ->
        PantryDialog(
            title = "Изменить остаток",
            ingredients = state.ingredients,
            initial = item,
            onDismiss = { editItem = null },
            onSave = { ingredientId, qty, unit, exp ->
                vm.updatePantry(item.id, ingredientId, qty, unit, exp); editItem = null
            }
        )
    }
}

@Composable
private fun PantryDialog(
    title: String,
    ingredients: List<ru.familyrecipes.app.data.CatalogIngredientDto>,
    initial: PantryDto?,
    onDismiss: () -> Unit,
    onSave: (Int, Double, String, String?) -> Unit
) {
    var query by rememberSaveable { mutableStateOf(initial?.displayName ?: "") }
    var selectedId by rememberSaveable { mutableStateOf(initial?.ingredientId) }
    var qty by rememberSaveable { mutableStateOf(initial?.quantity?.let { Fmt.qty(it) } ?: "1") }
    var unit by rememberSaveable { mutableStateOf(initial?.unit ?: "г") }
    var exp by rememberSaveable { mutableStateOf(initial?.expirationDate ?: "") }
    val filtered = remember(query, ingredients) {
        val q = query.trim().lowercase()
        if (q.isBlank()) ingredients.take(20) else ingredients.filter { it.name.lowercase().contains(q) }.take(20)
    }

    AlertDialog(
        onDismissRequest = onDismiss,
        confirmButton = { TextButton(onClick = { val id = selectedId; val q = Fmt.parseDecimal(qty); if (id != null && q != null && q > 0) onSave(id, q, unit, exp.ifBlank { null }) }, enabled = selectedId != null && (Fmt.parseDecimal(qty) ?: 0.0) > 0) { Text("Сохранить") } },
        dismissButton = { TextButton(onClick = onDismiss) { Text("Отмена") } },
        title = { Text(title) },
        text = {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                AppTextField(query, { query = it; selectedId = null }, label = "Продукт", placeholder = "Начните вводить название")
                if (selectedId == null) {
                    Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        filtered.forEach { ing ->
                            FilterChip(selected = false, onClick = { selectedId = ing.id; query = ing.name; unit = ing.defaultUnit.ifBlank { unit } }, label = { Text(ing.name) })
                        }
                        if (filtered.isEmpty()) Text("Ничего не найдено", style = AppTypography.caption(12))
                    }
                } else {
                    Text("Выбрано: $query", style = AppTypography.caption(12), color = AppColors.Sage)
                }
                AppTextField(qty, { qty = it }, label = "Количество", keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal))
                AppTextField(unit, { unit = it }, label = "Единица")
                AppTextField(exp, { exp = it }, label = "Годен до (ГГГГ-ММ-ДД)", placeholder = "необязательно")
            }
        }
    )
}
