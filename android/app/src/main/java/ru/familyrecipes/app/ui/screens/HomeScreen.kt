package ru.familyrecipes.app.ui.screens

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.CalendarMonth
import androidx.compose.material.icons.outlined.ChevronRight
import androidx.compose.material.icons.outlined.Kitchen
import androidx.compose.material.icons.outlined.Person
import androidx.compose.material.icons.outlined.RestaurantMenu
import androidx.compose.material.icons.outlined.Settings
import androidx.compose.material.icons.outlined.ShoppingCart
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import ru.familyrecipes.app.AppViewModel
import ru.familyrecipes.app.UiState
import ru.familyrecipes.app.ui.Fmt
import ru.familyrecipes.app.ui.components.AppCard
import ru.familyrecipes.app.ui.components.EmptyState
import ru.familyrecipes.app.ui.components.ErrorBlock
import ru.familyrecipes.app.ui.components.IconBadge
import ru.familyrecipes.app.ui.components.LoadingBlock
import ru.familyrecipes.app.ui.components.Pill
import ru.familyrecipes.app.ui.components.SectionTitle
import ru.familyrecipes.app.ui.components.StatTile
import ru.familyrecipes.app.ui.theme.AppColors
import ru.familyrecipes.app.ui.theme.AppSpacing
import ru.familyrecipes.app.ui.theme.AppTypography
import java.time.LocalDate

@Composable
fun HomeScreen(
    state: UiState,
    vm: AppViewModel,
    onOpenMenu: () -> Unit,
    onOpenShopping: () -> Unit,
    onOpenPantry: () -> Unit,
    onOpenDishes: () -> Unit,
    onOpenSettings: () -> Unit,
    onOpenFamily: () -> Unit
) {
    LaunchedEffect(Unit) { if (state.plans.isEmpty() && !state.loading) vm.refreshAll(silent = true) }
    val today = LocalDate.now().toString()
    val todayPlan = state.plans.firstOrNull { it.startDate <= today && it.endDate >= today }
    val todayEntries = todayPlan?.entries?.filter { it.date == today }.orEmpty()
    val nearestPlan = state.plans.firstOrNull { it.endDate >= today } ?: state.plans.firstOrNull()
    val name = state.account.displayName.substringBefore(" ").ifBlank { "" }
    val greeting = when (java.time.LocalTime.now().hour) {
        in 5..11 -> "Доброе утро"
        in 12..17 -> "Добрый день"
        in 18..22 -> "Добрый вечер"
        else -> "Доброй ночи"
    } + if (name.isBlank()) "" else ", $name"

    Column(
        Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = AppSpacing.l, vertical = AppSpacing.l),
        verticalArrangement = Arrangement.spacedBy(AppSpacing.m)
    ) {
        Text(greeting, style = AppTypography.title(), color = AppColors.TerracottaDeep)
        Text(Fmt.date(today), style = AppTypography.body(14), color = androidx.compose.material3.MaterialTheme.colorScheme.onSurface.copy(alpha = 0.68f))

        if (state.loading && state.plans.isEmpty()) LoadingBlock("Загружаем данные…")
        state.error?.let { if (state.plans.isEmpty()) ErrorBlock(it) { vm.refreshAll() } }

        AppCard {
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceAround) {
                StatTile("${state.members.count { it.isActive }}", "в семье", AppColors.Terracotta)
                StatTile("${state.dishes.count { it.isReady }}", "готовых блюд", AppColors.Sage)
                StatTile("${state.shoppingLists.sumOf { list -> list.items.count { it.purchaseQuantity > 0 && !it.isPurchased } }}", "к покупке", AppColors.Amber)
            }
        }

        SectionTitle("Сегодня на столе")
        AppCard {
            if (todayEntries.isEmpty()) {
                EmptyState("Меню на сегодня не составлено", "Откройте вкладку «Меню», чтобы составить план на день или неделю.") {
                    Icon(Icons.Outlined.CalendarMonth, contentDescription = null, tint = AppColors.Terracotta)
                }
            } else {
                todayEntries.forEachIndexed { index, entry ->
                    Row(Modifier.fillMaxWidth().padding(vertical = 6.dp), verticalAlignment = Alignment.CenterVertically) {
                        IconBadge({ Icon(Icons.Outlined.RestaurantMenu, null, tint = AppColors.Terracotta) }, AppColors.Terracotta)
                        Column(Modifier.weight(1f).padding(start = 10.dp)) {
                            Text(entry.dish, style = AppTypography.heading(15))
                            Text("${entry.meal} · ${Fmt.grams(entry.portionGramsPerPerson)} на человека", style = AppTypography.caption(12), color = androidx.compose.material3.MaterialTheme.colorScheme.onSurface.copy(alpha = 0.65f))
                        }
                        entry.caloriesPer100Grams?.let { kcal ->
                            Pill(Fmt.kcal(kcal * entry.portionGramsPerPerson / 100), AppColors.Amber)
                        }
                    }
                    if (index != todayEntries.lastIndex) androidx.compose.material3.HorizontalDivider()
                }
            }
        }

        if (nearestPlan != null) {
            SectionTitle("Ближайший план", action = "Открыть") { vm.openPlan(nearestPlan.id); onOpenMenu() }
            AppCard(onClick = { vm.openPlan(nearestPlan.id); onOpenMenu() }) {
                Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                    Column(Modifier.weight(1f)) {
                        Text(nearestPlan.name, style = AppTypography.heading(16))
                        Text(Fmt.range(nearestPlan.startDate, nearestPlan.endDate), style = AppTypography.caption(12), color = androidx.compose.material3.MaterialTheme.colorScheme.onSurface.copy(alpha = 0.65f))
                        Text("${nearestPlan.entryCount ?: nearestPlan.entries?.size ?: 0} приёмов пищи", style = AppTypography.caption(12), color = androidx.compose.material3.MaterialTheme.colorScheme.onSurface.copy(alpha = 0.65f))
                    }
                    Icon(Icons.Outlined.ChevronRight, contentDescription = null)
                }
            }
        }

        SectionTitle("Быстрые действия")
        QuickRow("Состав семьи", "${state.members.count { it.isActive }} активных участников", Icons.Outlined.Person, onOpenFamily)
        QuickRow("Каталог блюд", "${state.dishes.size} блюд, ${state.dishes.count { it.isReady }} готовы", Icons.Outlined.RestaurantMenu, onOpenDishes)
        QuickRow("Покупки", "Списки и товары", Icons.Outlined.ShoppingCart, onOpenShopping)
        QuickRow("Кладовая", "Что уже есть дома", Icons.Outlined.Kitchen, onOpenPantry)
        QuickRow("Настройки", "Профиль, бюджет, импорт и сервер", Icons.Outlined.Settings, onOpenSettings)

        if (state.budget?.monthlyBudget != null) {
            SectionTitle("Бюджет")
            AppCard {
                Text(Fmt.rubles(state.budget.monthlyBudget), style = AppTypography.number(24), color = AppColors.Terracotta)
                Text("месячный лимит", style = AppTypography.caption(12), color = androidx.compose.material3.MaterialTheme.colorScheme.onSurface.copy(alpha = 0.65f))
            }
        }
        Spacer(Modifier.height(12.dp))
    }
}

@Composable
private fun QuickRow(title: String, subtitle: String, icon: androidx.compose.ui.graphics.vector.ImageVector, onClick: () -> Unit) {
    AppCard(onClick = onClick, padding = androidx.compose.foundation.layout.PaddingValues(12.dp)) {
        Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
            IconBadge({ Icon(icon, null, tint = AppColors.Terracotta) }, AppColors.Terracotta)
            Column(Modifier.weight(1f).padding(start = 10.dp)) {
                Text(title, style = AppTypography.heading(15))
                Text(subtitle, style = AppTypography.caption(12), color = androidx.compose.material3.MaterialTheme.colorScheme.onSurface.copy(alpha = 0.65f))
            }
            Icon(Icons.Outlined.ChevronRight, contentDescription = null)
        }
    }
}
