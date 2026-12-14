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
import androidx.compose.material.icons.outlined.Delete
import androidx.compose.material.icons.outlined.Edit
import androidx.compose.material.icons.outlined.Person
import androidx.compose.material.icons.outlined.PersonAdd
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Switch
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
import ru.familyrecipes.app.data.FamilyMemberDto
import ru.familyrecipes.app.ui.Fmt
import ru.familyrecipes.app.ui.components.*
import ru.familyrecipes.app.ui.theme.AppColors
import ru.familyrecipes.app.ui.theme.AppSpacing
import ru.familyrecipes.app.ui.theme.AppTypography

@Composable
fun FamilyScreen(state: UiState, vm: AppViewModel, onBack: () -> Unit) {
    var showAdd by rememberSaveable { mutableStateOf(false) }
    var edit by remember { mutableStateOf<FamilyMemberDto?>(null) }

    LazyColumn(Modifier.fillMaxSize().padding(horizontal = AppSpacing.l), verticalArrangement = Arrangement.spacedBy(AppSpacing.m)) {
        item { Spacer(Modifier.height(AppSpacing.s)) }
        item {
            Row(verticalAlignment = Alignment.CenterVertically) {
                TextButton(onClick = onBack) { Text("Назад") }
                Spacer(Modifier.weight(1f))
            }
            Text("Состав семьи", style = AppTypography.title(), color = AppColors.TerracottaDeep)
            Text("Участники и порции для расчёта меню и покупок", style = AppTypography.body(14), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.68f))
        }
        item { SecondaryActionButton("Добавить участника", onClick = { showAdd = true }) }

        if (state.loading && state.members.isEmpty()) item { LoadingBlock() }
        state.error?.let { item { ErrorBlock(it) { vm.refreshAll() } } }

        if (state.members.isEmpty() && !state.loading) {
            item { AppCard { EmptyState("Пока никого нет", "Добавьте участников семьи, чтобы меню считалось по порциям.") { Icon(Icons.Outlined.Person, null, tint = AppColors.Terracotta) } } }
        }

        items(state.members, key = { it.id }) { member ->
            val breakfast = member.portions.firstOrNull { it.mealType?.equals("Breakfast", true) == true }?.portionGrams ?: 0.0
            val lunch = member.portions.firstOrNull { it.mealType?.equals("Lunch", true) == true }?.portionGrams ?: 0.0
            val dinner = member.portions.firstOrNull { it.mealType?.equals("Dinner", true) == true }?.portionGrams ?: 0.0
            AppCard {
                Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                    Column(Modifier.weight(1f)) {
                        Text(member.name, style = AppTypography.heading(16))
                        Text("Завтрак ${Fmt.grams(breakfast)} · Обед ${Fmt.grams(lunch)} · Ужин ${Fmt.grams(dinner)}", style = AppTypography.caption(12), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.65f))
                        Text(if (member.isActive) "Активный" else "Не участвует", style = AppTypography.caption(11), color = if (member.isActive) AppColors.Sage else MaterialTheme.colorScheme.onSurface.copy(alpha = 0.5f))
                    }
                    Switch(checked = member.isActive, onCheckedChange = { vm.setMemberActive(member.id, it) })
                    IconButton(onClick = { edit = member }) { Icon(Icons.Outlined.Edit, contentDescription = "Редактировать") }
                    IconButton(onClick = { vm.deleteMember(member.id) }) { Icon(Icons.Outlined.Delete, contentDescription = "Удалить") }
                }
            }
        }
        item { Spacer(Modifier.height(20.dp)) }
    }

    if (showAdd) {
        MemberDialog(title = "Новый участник", initial = null, onDismiss = { showAdd = false }, onSave = { name, b, l, d -> vm.addMember(name, b, l, d); showAdd = false })
    }
    edit?.let { member ->
        MemberDialog(title = "Редактировать участника", initial = member, onDismiss = { edit = null }, onSave = { name, b, l, d -> vm.updateMember(member.id, name, b, l, d); edit = null })
    }
}

@Composable
private fun MemberDialog(title: String, initial: FamilyMemberDto?, onDismiss: () -> Unit, onSave: (String, Double, Double, Double) -> Unit) {
    fun grams(type: String): String = initial?.portions?.firstOrNull { it.mealType?.equals(type, true) == true }?.portionGrams?.let { Fmt.qty(it) } ?: when (type) { "Breakfast" -> "250"; "Lunch" -> "350"; else -> "300" }
    var name by rememberSaveable { mutableStateOf(initial?.name ?: "") }
    var breakfast by rememberSaveable { mutableStateOf(grams("Breakfast")) }
    var lunch by rememberSaveable { mutableStateOf(grams("Lunch")) }
    var dinner by rememberSaveable { mutableStateOf(grams("Dinner")) }
    AlertDialog(
        onDismissRequest = onDismiss,
        confirmButton = { TextButton(onClick = { val b = Fmt.parseDecimal(breakfast); val l = Fmt.parseDecimal(lunch); val d = Fmt.parseDecimal(dinner); if (name.isNotBlank() && b != null && l != null && d != null) onSave(name.trim(), b, l, d) }, enabled = name.isNotBlank()) { Text("Сохранить") } },
        dismissButton = { TextButton(onClick = onDismiss) { Text("Отмена") } },
        title = { Text(title) },
        text = {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                AppTextField(name, { name = it }, label = "Имя")
                AppTextField(breakfast, { breakfast = it }, label = "Завтрак, г", keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal))
                AppTextField(lunch, { lunch = it }, label = "Обед, г", keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal))
                AppTextField(dinner, { dinner = it }, label = "Ужин, г", keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal))
            }
        }
    )
}
