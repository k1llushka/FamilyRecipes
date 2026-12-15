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
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Add
import androidx.compose.material.icons.outlined.CalendarMonth
import androidx.compose.material.icons.outlined.Delete
import androidx.compose.material.icons.outlined.Lock
import androidx.compose.material.icons.outlined.LockOpen
import androidx.compose.material.icons.outlined.Refresh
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
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import ru.familyrecipes.app.AppViewModel
import ru.familyrecipes.app.UiState
import ru.familyrecipes.app.data.PlannedDishDto
import ru.familyrecipes.app.ui.Fmt
import ru.familyrecipes.app.ui.components.*
import ru.familyrecipes.app.ui.theme.AppColors
import ru.familyrecipes.app.ui.theme.AppSpacing
import ru.familyrecipes.app.ui.theme.AppTypography
import java.time.DayOfWeek
import java.time.LocalDate

@Composable
fun MenuScreen(state: UiState, vm: AppViewModel) {
    var mode by rememberSaveable { mutableIntStateOf(1) } // 0 day 1 week 2 month
    var anchor by remember { mutableStateOf(LocalDate.now()) }
    var planName by rememberSaveable { mutableStateOf("Меню семьи") }
    var showGenerate by rememberSaveable { mutableStateOf(false) }
    var replaceEntry by remember { mutableStateOf<PlannedDishDto?>(null) }
    var selectedDishId by remember { mutableStateOf<Int?>(null) }
    val (from, to) = period(anchor, mode)

    val detail = state.selectedPlan
    if (detail != null) {
        PlanDetail(
            state = state, vm = vm, planName = detail.name,
            onBack = { vm.closePlan(); vm.refreshAll(silent = true) },
            onReplace = { replaceEntry = it },
            onRegenerate = { vm.regeneratePreview(detail.id) },
            onDelete = { vm.deletePlan(detail.id) }
        )
        replaceEntry?.let { entry ->
            val sameCat = state.dishes.filter { it.category == entry.category && it.isReady }
            val options = (sameCat.ifEmpty { state.dishes.filter { it.isReady } }).filter { it.id != entry.dishId }
            AlertDialog(
                onDismissRequest = { replaceEntry = null },
                confirmButton = { TextButton(onClick = { val id = selectedDishId; if (id != null) { vm.replaceEntry(detail.id, entry.entryId ?: return@TextButton, id); replaceEntry = null; selectedDishId = null } }, enabled = selectedDishId != null) { Text("Заменить") } },
                dismissButton = { TextButton(onClick = { replaceEntry = null }) { Text("Отмена") } },
                title = { Text("Заменить блюдо") },
                text = {
                    LazyColumn(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                        items(options.take(40), key = { it.id }) { dish ->
                            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                                FilterChip(selected = selectedDishId == dish.id, onClick = { selectedDishId = dish.id }, label = { Text(dish.name) })
                            }
                        }
                        if (options.isEmpty()) item { Text("Нет готовых блюд для замены.") }
                    }
                }
            )
        }
        state.regeneratePreview?.let { preview ->
            AlertDialog(
                onDismissRequest = vm::cancelRegeneratePreview,
                confirmButton = { TextButton(onClick = { vm.confirmRegeneration(detail.id) }) { Text("Применить") } },
                dismissButton = { TextButton(onClick = vm::cancelRegeneratePreview) { Text("Отмена") } },
                title = { Text("Предпросмотр пересборки") },
                text = { Text("Будет обновлено ${preview.entries.size} позиций. Зафиксированные блюда сохранятся.") }
            )
        }
        return
    }

    LazyColumn(Modifier.fillMaxSize().padding(horizontal = AppSpacing.l), verticalArrangement = Arrangement.spacedBy(AppSpacing.m)) {
        item { Spacer(Modifier.height(AppSpacing.s)) }
        item { Text("Меню", style = AppTypography.title(), color = AppColors.TerracottaDeep) }
        item { Text("Планирование питания вашей семьи", style = AppTypography.body(14), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.68f)) }

        item {
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                listOf("День", "Неделя", "Месяц").forEachIndexed { i, label ->
                    FilterChip(selected = mode == i, onClick = { mode = i }, label = { Text(label) })
                }
            }
        }
        item {
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.SpaceBetween) {
                TextButton(onClick = { anchor = when (mode) { 0 -> anchor.minusDays(1); 1 -> anchor.minusWeeks(1); else -> anchor.minusMonths(1) } }) { Text("Назад") }
                Text(
                    when (mode) { 0 -> Fmt.date(anchor.toString()); 1 -> Fmt.range(from.toString(), to.toString()); else -> "${anchor.month.name.lowercase().replaceFirstChar { it.titlecase() }} ${anchor.year}" },
                    style = AppTypography.heading(14)
                )
                TextButton(onClick = { anchor = when (mode) { 0 -> anchor.plusDays(1); 1 -> anchor.plusWeeks(1); else -> anchor.plusMonths(1) } }) { Text("Вперёд") }
            }
        }

        item {
            PrimaryActionButton("Сгенерировать меню", onClick = { showGenerate = true; vm.generateMenu(from, to) }, loading = state.saving)
        }

        if (state.loading && state.plans.isEmpty()) item { LoadingBlock() }
        state.error?.let { msg -> item { ErrorBlock(msg) { vm.refreshAll() } } }

        state.preview?.let { preview ->
            item {
                AppCard {
                    SectionTitle("Предложение")
                    Text("${Fmt.range(preview.startDate, preview.endDate)} · ${preview.entries.size} блюд", style = AppTypography.body(13))
                    preview.warnings.forEach { Text(it, style = AppTypography.caption(12), color = MaterialTheme.colorScheme.error) }
                    AppTextField(planName, { planName = it }, label = "Название плана")
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        PrimaryActionButton("Сохранить", onClick = { vm.savePreview(planName) }, modifier = Modifier.weight(1f), loading = state.saving)
                        SecondaryActionButton("Скрыть", onClick = { showGenerate = false; vm.refreshAll(silent = true) })
                    }
                    preview.entries.groupBy { it.date }.forEach { (date, entries) ->
                        Text("${Fmt.weekday(date)}, ${Fmt.date(date)}", style = AppTypography.heading(14), color = AppColors.Terracotta)
                        entries.forEach { e -> Text("${e.meal}: ${e.dish}", style = AppTypography.body(13)) }
                        Spacer(Modifier.height(4.dp))
                    }
                }
            }
        }

        item { SectionTitle("Сохранённые планы") }
        if (state.plans.isEmpty()) {
            item { AppCard { EmptyState("Планов пока нет", "Сгенерируйте меню на период и сохраните его.") { Icon(Icons.Outlined.CalendarMonth, null, tint = AppColors.Terracotta) } } }
        } else {
            items(state.plans, key = { it.id }) { plan ->
                AppCard(onClick = { vm.openPlan(plan.id) }) {
                    Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                        Column(Modifier.weight(1f)) {
                            Text(plan.name, style = AppTypography.heading(16))
                            Text(Fmt.range(plan.startDate, plan.endDate), style = AppTypography.caption(12), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.65f))
                        }
                        Pill("${plan.entryCount ?: plan.entries?.size ?: 0}", AppColors.Sage)
                    }
                }
            }
        }
        item { Spacer(Modifier.height(20.dp)) }
    }
}

@Composable
private fun PlanDetail(
    state: UiState, vm: AppViewModel, planName: String,
    onBack: () -> Unit, onReplace: (PlannedDishDto) -> Unit, onRegenerate: () -> Unit, onDelete: () -> Unit
) {
    val plan = state.selectedPlan ?: return
    val grouped = plan.entries.groupBy { it.date }
    var confirmDelete by remember { mutableStateOf(false) }

    LazyColumn(Modifier.fillMaxSize().padding(horizontal = AppSpacing.l), verticalArrangement = Arrangement.spacedBy(AppSpacing.m)) {
        item { Spacer(Modifier.height(AppSpacing.s)) }
        item {
            Row(verticalAlignment = Alignment.CenterVertically) {
                TextButton(onClick = onBack) { Text("Назад") }
                Spacer(Modifier.weight(1f))
                IconButton(onClick = onRegenerate) { Icon(Icons.Outlined.Refresh, contentDescription = "Пересобрать") }
                IconButton(onClick = { confirmDelete = true }) { Icon(Icons.Outlined.Delete, contentDescription = "Удалить", tint = MaterialTheme.colorScheme.error) }
            }
            Text(planName, style = AppTypography.title(), color = AppColors.TerracottaDeep)
            Text(Fmt.range(plan.startDate, plan.endDate), style = AppTypography.body(14), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.68f))
        }

        state.menuNutrition?.let { n ->
            item {
                AppCard {
                    SectionTitle("Питание за период")
                    Text("Ккал ${n.total.calories?.let { Fmt.qty(it) } ?: "—"} · Б ${Fmt.qty(n.total.protein)} · Ж ${Fmt.qty(n.total.fat)} · У ${Fmt.qty(n.total.carbohydrates)}", style = AppTypography.body(13))
                    if (!n.total.caloriesComplete) Text("Данные по калориям неполные для части блюд.", style = AppTypography.caption(11), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.6f))
                }
            }
        }

        grouped.keys.sorted().forEach { date ->
            item { Text("${Fmt.weekday(date)}, ${Fmt.date(date)}", style = AppTypography.heading(16), color = AppColors.Terracotta) }
            items(grouped[date].orEmpty(), key = { it.entryId ?: (date + it.dish + it.meal) }) { entry ->
                AppCard {
                    Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                        Column(Modifier.weight(1f)) {
                            Text(entry.meal, style = AppTypography.caption(11), color = AppColors.Terracotta)
                            Text(entry.dish, style = AppTypography.heading(15))
                            Text("${Fmt.grams(entry.portionGramsPerPerson)} на человека · ${Fmt.qty(entry.plannedServings)} порц.", style = AppTypography.caption(12), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.65f))
                            if (entry.isReheated) Text("Разогрев", style = AppTypography.caption(11), color = AppColors.Sage)
                        }
                        IconButton(onClick = { entry.entryId?.let { vm.setEntryLocked(plan.id, it, !entry.isLocked) } }) {
                            Icon(if (entry.isLocked) Icons.Outlined.Lock else Icons.Outlined.LockOpen, contentDescription = if (entry.isLocked) "Разблокировать" else "Зафиксировать", tint = if (entry.isLocked) AppColors.Amber else MaterialTheme.colorScheme.onSurface)
                        }
                        TextButton(onClick = { onReplace(entry) }) { Text("Заменить") }
                    }
                }
            }
        }
        item { Spacer(Modifier.height(20.dp)) }
    }

    if (confirmDelete) {
        AlertDialog(
            onDismissRequest = { confirmDelete = false },
            confirmButton = { TextButton(onClick = { confirmDelete = false; onDelete() }) { Text("Удалить") } },
            dismissButton = { TextButton(onClick = { confirmDelete = false }) { Text("Отмена") } },
            title = { Text("Удалить план?") },
            text = { Text("План «$planName» будет удалён.") }
        )
    }
}

private fun period(date: LocalDate, mode: Int): Pair<LocalDate, LocalDate> {
    val start = when (mode) {
        0 -> date
        1 -> date.with(DayOfWeek.MONDAY)
        else -> date.withDayOfMonth(1)
    }
    val end = when (mode) {
        0 -> date
        1 -> start.plusDays(6)
        else -> date.withDayOfMonth(date.lengthOfMonth())
    }
    return start to end
}
