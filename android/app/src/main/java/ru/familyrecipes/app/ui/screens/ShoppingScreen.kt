package ru.familyrecipes.app.ui.screens

import android.content.Intent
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
import androidx.compose.material.icons.outlined.ContentCopy
import androidx.compose.material.icons.outlined.Delete
import androidx.compose.material.icons.outlined.Refresh
import androidx.compose.material.icons.outlined.Share
import androidx.compose.material.icons.outlined.ShoppingCart
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Checkbox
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
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import ru.familyrecipes.app.AppViewModel
import ru.familyrecipes.app.UiState
import ru.familyrecipes.app.data.PlanningListDto
import ru.familyrecipes.app.data.PlanningListItemDto
import ru.familyrecipes.app.ui.Fmt
import ru.familyrecipes.app.ui.components.*
import ru.familyrecipes.app.ui.theme.AppColors
import ru.familyrecipes.app.ui.theme.AppSpacing
import ru.familyrecipes.app.ui.theme.AppTypography
import java.time.LocalDate

@Composable
fun ShoppingScreen(state: UiState, vm: AppViewModel) {
    val context = LocalContext.current
    var selectedListId by rememberSaveable { mutableStateOf<Int?>(null) }
    var showCreate by rememberSaveable { mutableStateOf(false) }
    var createName by rememberSaveable { mutableStateOf("Список покупок") }
    var createPlanId by rememberSaveable { mutableStateOf<Int?>(null) }
    var addItemToList by remember { mutableStateOf<PlanningListDto?>(null) }

    val selected = state.shoppingLists.firstOrNull { it.id == selectedListId }

    if (selected != null) {
        ShoppingListDetail(
            list = selected,
            onBack = { selectedListId = null },
            onRefresh = { vm.refreshAll() },
            onRecalculate = { vm.recalculateList(selected.id) },
            onDeleteList = { vm.deleteShoppingList(selected.id); selectedListId = null },
            onCopy = {
                vm.copyShoppingList(selected.id) { text ->
                    val send = Intent(Intent.ACTION_SEND).apply { type = "text/plain"; putExtra(Intent.EXTRA_TEXT, text) }
                    context.startActivity(Intent.createChooser(send, "Поделиться списком"))
                }
            },
            onAddManual = { addItemToList = selected },
            onToggle = { item, checked -> vm.updateShoppingItem(item, purchased = checked) },
            onDeleteItem = { vm.deleteShoppingItem(it.id) },
            onTransferToPantry = { vm.transferPurchasedToPantry(selected) }
        )
        addItemToList?.let { list ->
            ManualItemDialog(
                title = "Добавить товар",
                onDismiss = { addItemToList = null },
                onSave = { name, qty, unit, price ->
                    vm.addManualItem(list.id, name, qty, unit, price); addItemToList = null
                }
            )
        }
        return
    }

    LazyColumn(Modifier.fillMaxSize().padding(horizontal = AppSpacing.l), verticalArrangement = Arrangement.spacedBy(AppSpacing.m)) {
        item { Spacer(Modifier.height(AppSpacing.s)) }
        item { Text("Покупки", style = AppTypography.title(), color = AppColors.TerracottaDeep) }
        item { Text("Списки на основе меню и ручные покупки", style = AppTypography.body(14), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.68f)) }

        item {
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                SecondaryActionButton("Новый список", onClick = { showCreate = !showCreate })
                SecondaryActionButton("Обновить", onClick = { vm.refreshAll() })
            }
        }

        if (showCreate) {
            item {
                AppCard {
                    SectionTitle("Создать список из плана")
                    AppTextField(createName, { createName = it }, label = "Название")
                    if (state.plans.isEmpty()) {
                        Text("Сначала сохраните план меню.", style = AppTypography.caption(12), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.7f))
                    } else {
                        Text("План меню", style = AppTypography.caption(12), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.7f))
                        state.plans.take(6).forEach { plan ->
                            FilterChip(selected = createPlanId == plan.id, onClick = { createPlanId = plan.id }, label = { Text("${plan.name} (${Fmt.shortRange(plan.startDate, plan.endDate)})") })
                        }
                    }
                    PrimaryActionButton("Создать", onClick = {
                        val plan = state.plans.firstOrNull { it.id == createPlanId } ?: state.plans.firstOrNull()
                        if (plan != null) {
                            vm.createShoppingList(createName, LocalDate.parse(plan.startDate.take(10)), LocalDate.parse(plan.endDate.take(10)), plan.id)
                            showCreate = false
                        }
                    }, enabled = state.plans.isNotEmpty(), loading = state.saving)
                }
            }
        }

        if (state.loading && state.shoppingLists.isEmpty()) item { LoadingBlock() }
        state.error?.let { item { ErrorBlock(it) { vm.refreshAll() } } }

        if (state.shoppingLists.isEmpty() && !state.loading) {
            item { AppCard { EmptyState("Списков пока нет", "Создайте список из плана меню или добавьте ручной список позже.") { Icon(Icons.Outlined.ShoppingCart, null, tint = AppColors.Terracotta) } } }
        }

        items(state.shoppingLists, key = { it.id }) { list ->
            val toBuy = list.items.count { it.purchaseQuantity > 0 && !it.isPurchased }
            val bought = list.items.count { it.isPurchased }
            AppCard(onClick = { selectedListId = list.id }) {
                Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                    Column(Modifier.weight(1f)) {
                        Text(list.name, style = AppTypography.heading(16))
                        Text(Fmt.range(list.startDate, list.endDate), style = AppTypography.caption(12), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.65f))
                        Text("Купить: $toBuy · Куплено: $bought", style = AppTypography.caption(12), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.65f))
                    }
                    Icon(Icons.Outlined.ShoppingCart, contentDescription = null, tint = AppColors.Terracotta)
                }
            }
        }
        item { Spacer(Modifier.height(20.dp)) }
    }
}

@Composable
private fun ShoppingListDetail(
    list: PlanningListDto,
    onBack: () -> Unit,
    onRefresh: () -> Unit,
    onRecalculate: () -> Unit,
    onDeleteList: () -> Unit,
    onCopy: () -> Unit,
    onAddManual: () -> Unit,
    onToggle: (PlanningListItemDto, Boolean) -> Unit,
    onDeleteItem: (PlanningListItemDto) -> Unit,
    onTransferToPantry: () -> Unit
) {
    var confirmDelete by remember { mutableStateOf(false) }
    val toBuy = list.items.filter { it.purchaseQuantity > 0 && !it.isPurchased }
    val bought = list.items.filter { it.isPurchased }
    val covered = list.items.filter { it.purchaseQuantity <= 0 && !it.isPurchased }

    LazyColumn(Modifier.fillMaxSize().padding(horizontal = AppSpacing.l), verticalArrangement = Arrangement.spacedBy(AppSpacing.m)) {
        item { Spacer(Modifier.height(AppSpacing.s)) }
        item {
            Row(verticalAlignment = Alignment.CenterVertically) {
                TextButton(onClick = onBack) { Text("Назад") }
                Spacer(Modifier.weight(1f))
                IconButton(onClick = onCopy) { Icon(Icons.Outlined.Share, contentDescription = "Поделиться") }
                IconButton(onClick = onRecalculate) { Icon(Icons.Outlined.Refresh, contentDescription = "Пересчитать") }
                IconButton(onClick = { confirmDelete = true }) { Icon(Icons.Outlined.Delete, contentDescription = "Удалить", tint = MaterialTheme.colorScheme.error) }
            }
            Text(list.name, style = AppTypography.title(), color = AppColors.TerracottaDeep)
            Text(Fmt.range(list.startDate, list.endDate), style = AppTypography.body(14), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.68f))
        }

        item {
            AppCard {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceAround) {
                    StatTile("${toBuy.size}", "купить", AppColors.Terracotta)
                    StatTile("${bought.size}", "куплено", AppColors.Sage)
                    StatTile(Fmt.rubles(list.totalEstimatedCost), "оценка", AppColors.Amber)
                }
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    SecondaryActionButton("Добавить товар", onClick = onAddManual)
                    SecondaryActionButton("В кладовую", onClick = onTransferToPantry)
                }
            }
        }

        fun section(title: String, items: List<PlanningListItemDto>, tint: androidx.compose.ui.graphics.Color) {
            item { SectionTitle(title) }
            if (items.isEmpty()) {
                item { Text("Нет позиций.", style = AppTypography.caption(12), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.6f)) }
            } else {
                items(items, key = { it.id }) { item ->
                    AppCard(padding = androidx.compose.foundation.layout.PaddingValues(10.dp)) {
                        Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                            Checkbox(checked = item.isPurchased, onCheckedChange = { onToggle(item, it) })
                            Column(Modifier.weight(1f)) {
                                Text(item.name, style = AppTypography.heading(14))
                                val qty = if (item.purchaseQuantity > 0) item.purchaseQuantity else item.requiredQuantity
                                Text("${Fmt.qty(qty, item.unit)} · ${item.category ?: "Без категории"}", style = AppTypography.caption(12), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.65f))
                                if (item.isManual) Text("Ручная позиция", style = AppTypography.caption(11), color = AppColors.Sage)
                            }
                            if (item.isManual) IconButton(onClick = { onDeleteItem(item) }) { Icon(Icons.Outlined.Delete, contentDescription = "Удалить") }
                        }
                    }
                }
            }
        }

        section("Нужно купить", toBuy, AppColors.Terracotta)
        section("Уже есть дома", covered, AppColors.Sage)
        section("Куплено", bought, AppColors.Amber)
        item { Spacer(Modifier.height(20.dp)) }
    }

    if (confirmDelete) {
        AlertDialog(
            onDismissRequest = { confirmDelete = false },
            confirmButton = { TextButton(onClick = { confirmDelete = false; onDeleteList() }) { Text("Удалить") } },
            dismissButton = { TextButton(onClick = { confirmDelete = false }) { Text("Отмена") } },
            title = { Text("Удалить список?") },
            text = { Text("Список «${list.name}» будет удалён.") }
        )
    }
}

@Composable
private fun ManualItemDialog(title: String, onDismiss: () -> Unit, onSave: (String, Double, String, Double?) -> Unit) {
    var name by rememberSaveable { mutableStateOf("") }
    var qty by rememberSaveable { mutableStateOf("1") }
    var unit by rememberSaveable { mutableStateOf("шт") }
    var price by rememberSaveable { mutableStateOf("") }
    AlertDialog(
        onDismissRequest = onDismiss,
        confirmButton = { TextButton(onClick = { val q = Fmt.parseDecimal(qty); if (name.isNotBlank() && q != null && q > 0) onSave(name, q, unit, Fmt.parseDecimal(price)) }, enabled = name.isNotBlank()) { Text("Сохранить") } },
        dismissButton = { TextButton(onClick = onDismiss) { Text("Отмена") } },
        title = { Text(title) },
        text = {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                AppTextField(name, { name = it }, label = "Название")
                AppTextField(qty, { qty = it }, label = "Количество", keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal))
                AppTextField(unit, { unit = it }, label = "Единица")
                AppTextField(price, { price = it }, label = "Цена (необязательно)", keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal))
            }
        }
    )
}
