package ru.familyrecipes.app.ui.screens

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Visibility
import androidx.compose.material.icons.outlined.VisibilityOff
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import ru.familyrecipes.app.UiState
import ru.familyrecipes.app.data.ApiClient
import ru.familyrecipes.app.ui.components.AppCard
import ru.familyrecipes.app.ui.components.AppTextField
import ru.familyrecipes.app.ui.components.AppTopBrand
import ru.familyrecipes.app.ui.components.PrimaryActionButton
import ru.familyrecipes.app.ui.components.SecondaryActionButton
import ru.familyrecipes.app.ui.theme.AppSpacing
import ru.familyrecipes.app.ui.theme.AppTypography

@Composable
fun AuthScreen(
    state: UiState,
    onLogin: (String, String) -> Unit,
    onRegister: (String, String, String, String) -> Unit
) {
    var isRegister by rememberSaveable { mutableStateOf(false) }
    var email by rememberSaveable { mutableStateOf("") }
    var password by rememberSaveable { mutableStateOf("") }
    var name by rememberSaveable { mutableStateOf("") }
    var household by rememberSaveable { mutableStateOf("") }
    var showPassword by rememberSaveable { mutableStateOf(false) }
    var localError by rememberSaveable { mutableStateOf<String?>(null) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(horizontal = AppSpacing.l, vertical = 28.dp)
            .imePadding(),
        verticalArrangement = Arrangement.spacedBy(AppSpacing.l),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        Spacer(Modifier.height(24.dp))
        AppTopBrand()
        Text(
            if (isRegister) "Создайте семью и планируйте питание вместе" else "Войдите, чтобы видеть меню, покупки и кладовую",
            style = AppTypography.body(14),
            textAlign = TextAlign.Center,
            color = androidx.compose.material3.MaterialTheme.colorScheme.onSurface.copy(alpha = 0.7f)
        )

        AppCard {
            Column(verticalArrangement = Arrangement.spacedBy(AppSpacing.m)) {
                AppTextField(email, { email = it }, label = "Email", placeholder = "you@example.com")
                AppTextField(
                    value = password,
                    onValueChange = { password = it },
                    label = "Пароль",
                    placeholder = "Минимум 8 символов",
                    isPassword = !showPassword,
                    trailing = {
                        IconButton(onClick = { showPassword = !showPassword }) {
                            Icon(if (showPassword) Icons.Outlined.VisibilityOff else Icons.Outlined.Visibility, contentDescription = if (showPassword) "Скрыть пароль" else "Показать пароль")
                        }
                    }
                )
                if (isRegister) {
                    AppTextField(name, { name = it }, label = "Ваше имя", placeholder = "Как к вам обращаться")
                    AppTextField(household, { household = it }, label = "Название семьи", placeholder = "Например, Наша семья")
                }

                val err = localError ?: state.error
                if (!err.isNullOrBlank()) {
                    Text(err, style = AppTypography.body(13), color = androidx.compose.material3.MaterialTheme.colorScheme.error)
                }

                PrimaryActionButton(
                    text = if (isRegister) "Создать аккаунт" else "Войти",
                    loading = state.saving,
                    onClick = {
                        localError = null
                        val e = email.trim()
                        when {
                            !e.contains("@") -> localError = "Введите корректный email."
                            password.length < 8 -> localError = "Пароль должен быть не короче 8 символов."
                            isRegister && name.isBlank() -> localError = "Введите ваше имя."
                            isRegister && household.isBlank() -> localError = "Введите название семьи."
                            isRegister -> onRegister(e, password, name, household)
                            else -> onLogin(e, password)
                        }
                    }
                )
                TextButton(onClick = { isRegister = !isRegister; localError = null }) {
                    Text(if (isRegister) "У меня уже есть аккаунт" else "Создать новый аккаунт")
                }
            }
        }

        val context = LocalContext.current
        Text("Сервер: ${ApiClient.baseUrl(context)}", style = AppTypography.caption(11), color = androidx.compose.material3.MaterialTheme.colorScheme.onSurface.copy(alpha = 0.6f), textAlign = TextAlign.Center)
    }
}
