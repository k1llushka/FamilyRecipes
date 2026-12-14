package ru.familyrecipes.app.ui.screens

import android.content.Intent
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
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
import androidx.compose.material.icons.automirrored.outlined.Logout
import androidx.compose.material.icons.outlined.ContentCopy
import androidx.compose.material.icons.outlined.DarkMode
import androidx.compose.material.icons.outlined.Info
import androidx.compose.material.icons.outlined.Language
import androidx.compose.material.icons.outlined.Palette
import androidx.compose.material.icons.outlined.Person
import androidx.compose.material.icons.outlined.UploadFile
import androidx.compose.material3.FilterChip
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.ui.unit.dp
import ru.familyrecipes.app.AppViewModel
import ru.familyrecipes.app.UiState
import ru.familyrecipes.app.data.ApiClient
import ru.familyrecipes.app.data.NutritionWriteDto
import ru.familyrecipes.app.ui.Fmt
import ru.familyrecipes.app.ui.components.*
import ru.familyrecipes.app.ui.theme.AppColors
import ru.familyrecipes.app.ui.theme.AppSpacing
import ru.familyrecipes.app.ui.theme.AppTypography
import java.time.LocalDate

@Composable
fun SettingsScreen(state: UiState, vm: AppViewModel, onClose: () -> Unit) {
    val context = LocalContext.current
    var name by rememberSaveable(state.account.displayName) { mutableStateOf(state.account.displayName) }
    var monthly by rememberSaveable(state.budget?.monthlyBudget) { mutableStateOf(state.budget?.monthlyBudget?.let { Fmt.qty(it) } ?: "") }
    var weekly by rememberSaveable(state.budget?.weeklyBudget) { mutableStateOf(state.budget?.weeklyBudget?.let { Fmt.qty(it) } ?: "") }
    var currency by rememberSaveable(state.budget?.currency) { mutableStateOf(state.budget?.currency ?: "RUB") }
    var calories by rememberSaveable(state.nutrition?.isCaloriesEnabled) { mutableStateOf(state.nutrition?.isCaloriesEnabled ?: false) }
    var macros by rememberSaveable(state.nutrition?.isMacrosEnabled) { mutableStateOf(state.nutrition?.isMacrosEnabled ?: false) }
    var daily by rememberSaveable(state.nutrition?.dailyCalorieTarget) { mutableStateOf(state.nutrition?.dailyCalorieTarget?.let { Fmt.qty(it) } ?: "") }
    var protein by rememberSaveable(state.nutrition?.proteinTarget) { mutableStateOf(state.nutrition?.proteinTarget?.let { Fmt.qty(it) } ?: "") }
    var fat by rememberSaveable(state.nutrition?.fatTarget) { mutableStateOf(state.nutrition?.fatTarget?.let { Fmt.qty(it) } ?: "") }
    var carbs by rememberSaveable(state.nutrition?.carbohydratesTarget) { mutableStateOf(state.nutrition?.carbohydratesTarget?.let { Fmt.qty(it) } ?: "") }
    var inviteEmail by rememberSaveable { mutableStateOf("") }
    var inviteToken by rememberSaveable { mutableStateOf("") }
    var apiUrl by rememberSaveable { mutableStateOf(ApiClient.baseUrl(context)) }

    val picker = rememberLauncherForActivityResult(ActivityResultContracts.GetContent()) { uri ->
        if (uri == null) return@rememberLauncherForActivityResult
        val nameFile = uri.lastPathSegment?.substringAfterLast('/')?.takeIf { it.endsWith(".xlsx", true) } ?: "menu.xlsx"
        val bytes = context.contentResolver.openInputStream(uri)?.use { it.readBytes() } ?: return@rememberLauncherForActivityResult
        vm.importExcel(nameFile, bytes)
    }
    LaunchedEffect(Unit) { vm.loadSettings(silent = true); vm.loadHouseholdMembers(); vm.loadImportHistory() }

    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = AppSpacing.l, vertical = AppSpacing.l), verticalArrangement = Arrangement.spacedBy(AppSpacing.m)) {
        Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
            Text("Настройки", style = AppTypography.title(), color = AppColors.TerracottaDeep, modifier = Modifier.weight(1f))
            TextButton(onClick = onClose) { Text("Готово") }
        }

        state.error?.let { ErrorBlock(it) { vm.refreshAll() } }

        AppCard {
            SectionTitle("Профиль")
            AppTextField(name, { name = it }, label = "Имя")
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                SecondaryActionButton("Сохранить имя", onClick = { vm.updateProfile(name) }, enabled = name.isNotBlank())
                SecondaryActionButton("Выйти", onClick = vm::logout)
            }
            Text(state.account.email, style = AppTypography.caption(12), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.65f))
        }

        AppCard {
            SectionTitle("Семья")
            val currentId = ApiClient.session(context)?.householdId
            state.households.forEach { h ->
                Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                    Column(Modifier.weight(1f)) {
                        Text(h.name, style = AppTypography.heading(14))
                        Text(h.role, style = AppTypography.caption(11), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.6f))
                    }
                    if (h.id == currentId) Pill("Активна", AppColors.Sage) else TextButton(onClick = { vm.switchHousehold(h.id) }) { Text("Выбрать") }
                }
            }
            if (state.householdMembers.isNotEmpty()) {
                HorizontalDivider()
                state.householdMembers.forEach { m ->
                    Text("${m.displayName} · ${m.email} (${m.role})", style = AppTypography.caption(12))
                }
            }
            AppTextField(inviteEmail, { inviteEmail = it }, label = "Пригласить по email", placeholder = "person@example.com")
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                SecondaryActionButton("Создать приглашение", onClick = { vm.inviteMember(inviteEmail) }, enabled = inviteEmail.contains("@"))
            }
            state.lastInviteToken?.let { token ->
                AppTextField(token, {}, label = "Токен приглашения (передайте участнику)")
                Text("Токен можно скопировать и отправить вручную.", style = AppTypography.caption(11), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.6f))
            }
            AppTextField(inviteToken, { inviteToken = it }, label = "Принять приглашение по токену")
            SecondaryActionButton("Принять приглашение", onClick = { vm.acceptInvite(inviteToken) }, enabled = inviteToken.isNotBlank())
        }

        AppCard {
            SectionTitle("Бюджет")
            AppTextField(monthly, { monthly = it }, label = "Месячный бюджет", keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal))
            AppTextField(weekly, { weekly = it }, label = "Недельный бюджет", keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal))
            AppTextField(currency, { currency = it }, label = "Валюта", placeholder = "RUB")
            PrimaryActionButton("Сохранить бюджет", onClick = { vm.saveBudget(Fmt.parseDecimal(monthly), Fmt.parseDecimal(weekly), currency) }, loading = state.saving)
            state.budgetSummary?.let { s ->
                HorizontalDivider()
                Text("Сводка: ${Fmt.shortDate(s.from)}–${Fmt.shortDate(s.to)}", style = AppTypography.heading(14))
                Text("План: ${Fmt.rubles(s.estimatedCost)} · Факт: ${Fmt.rubles(s.actualCost)}", style = AppTypography.body(13))
                Text("Остаток: ${Fmt.rubles(s.remainingBudget)} · Неизвестных цен: ${s.unknownPriceItems}", style = AppTypography.caption(12), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.7f))
            }
        }

        AppCard {
            SectionTitle("Питание")
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) { Text("Показывать калории", Modifier.weight(1f)); Switch(calories, { calories = it }) }
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) { Text("Показывать БЖУ", Modifier.weight(1f)); Switch(macros, { macros = it }) }
            AppTextField(daily, { daily = it }, label = "Цель ккал/день", keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal))
            AppTextField(protein, { protein = it }, label = "Белки, г", keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal))
            AppTextField(fat, { fat = it }, label = "Жиры, г", keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal))
            AppTextField(carbs, { carbs = it }, label = "Углеводы, г", keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal))
            PrimaryActionButton("Сохранить настройки питания", onClick = {
                vm.saveNutrition(NutritionWriteDto(calories, macros, Fmt.parseDecimal(daily), Fmt.parseDecimal(protein), Fmt.parseDecimal(fat), Fmt.parseDecimal(carbs)))
            }, loading = state.saving)
        }

        AppCard {
            SectionTitle("Правила меню")
            if (state.rules.isEmpty()) Text("Правила не загружены.", style = AppTypography.body(13))
            state.rules.forEach { rule ->
                RuleRow(rule.mealTypeId, rule.name, rule.preparationDurationDays, rule.maxMonthlyOccurrences, rule.isActive) { d, m, a ->
                    vm.updateRule(rule.mealTypeId, d, m, a)
                }
            }
        }

        AppCard {
            SectionTitle("Импорт меню")
            Text("Загрузите Excel-книгу (.xlsx) с меню/рецептами.", style = AppTypography.body(13), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.7f))
            SecondaryActionButton("Выбрать файл Excel", onClick = { picker.launch("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet") })
            state.lastImport?.let { imp ->
                Text(if (imp.alreadyImported) "Эта книга уже импортировалась." else "Импортировано: ${imp.importedDishesCount} блюд (готово ${imp.readyDishesCount}, черновиков ${imp.draftDishesCount})", style = AppTypography.body(13), color = AppColors.Sage)
            }
            if (state.importHistory.isNotEmpty()) {
                HorizontalDivider()
                state.importHistory.take(5).forEach { h ->
                    Text("${h.sourceFile} · ${h.importedAt?.take(10) ?: ""}", style = AppTypography.caption(12))
                }
            }
        }

        AppCard {
            SectionTitle("Оформление")
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                listOf("system" to "Системная", "light" to "Светлая", "dark" to "Тёмная").forEach { (key, label) ->
                    FilterChip(selected = state.appearance == key, onClick = { vm.setAppearance(key) }, label = { Text(label) })
                }
            }
        }

        AppCard {
            SectionTitle("Сервер")
            Text("Текущий API: ${ApiClient.baseUrl(context)}", style = AppTypography.caption(12), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.7f))
            AppTextField(apiUrl, { apiUrl = it }, label = "Адрес API", placeholder = ApiClient.DEFAULT_URL)
            SecondaryActionButton("Сохранить адрес", onClick = {
                runCatching { ApiClient.setBaseUrl(context, apiUrl); vm.refreshAll() }
                    .onFailure { /* shown by next error */ }
            })
            Text("По умолчанию используется продакшн-сервер FamilyRecipes.", style = AppTypography.caption(11), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.6f))
        }
        Spacer(Modifier.height(20.dp))
    }
}

@Composable
private fun RuleRow(mealTypeId: Int, name: String, duration: Int, monthly: Int, active: Boolean, onSave: (Int, Int, Boolean) -> Unit) {
    var d by rememberSaveable(mealTypeId, duration) { mutableStateOf(duration.toString()) }
    var m by rememberSaveable(mealTypeId, monthly) { mutableStateOf(monthly.toString()) }
    var a by rememberSaveable(mealTypeId, active) { mutableStateOf(active) }
    Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
        Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
            Text(name, style = AppTypography.heading(14), modifier = Modifier.weight(1f))
            Switch(a, { a = it })
        }
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            AppTextField(d, { d = it.filter(Char::isDigit) }, label = "Дней готовки", modifier = Modifier.weight(1f), keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number))
            AppTextField(m, { m = it.filter(Char::isDigit) }, label = "Раз в месяц", modifier = Modifier.weight(1f), keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number))
        }
        SecondaryActionButton("Сохранить правило", onClick = { onSave(d.toIntOrNull() ?: duration, m.toIntOrNull() ?: monthly, a) })
        HorizontalDivider()
    }
}
