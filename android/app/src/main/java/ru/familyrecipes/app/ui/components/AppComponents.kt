package ru.familyrecipes.app.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.OutlinedTextFieldDefaults
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.unit.dp
import ru.familyrecipes.app.ui.theme.AppColors
import ru.familyrecipes.app.ui.theme.AppRadius
import ru.familyrecipes.app.ui.theme.AppSpacing
import ru.familyrecipes.app.ui.theme.AppTypography
import ru.familyrecipes.app.ui.theme.LocalAppThemeState

@Composable
fun AppPage(
    title: String,
    subtitle: String? = null,
    modifier: Modifier = Modifier,
    contentPadding: PaddingValues = PaddingValues(horizontal = AppSpacing.l, vertical = AppSpacing.l),
    content: @Composable ColumnScope.() -> Unit
) {
    val dark = LocalAppThemeState.current.dark
    Column(
        modifier
            .fillMaxSize()
            .background(AppColors.pageBackground(dark))
            .padding(contentPadding),
        verticalArrangement = Arrangement.spacedBy(AppSpacing.m)
    ) {
        Text(title, style = AppTypography.title(), color = AppColors.titleColor(dark))
        if (!subtitle.isNullOrBlank()) {
            Text(subtitle, style = AppTypography.body(14), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.7f))
        }
        content()
    }
}

@Composable
fun AppCard(
    modifier: Modifier = Modifier,
    padding: PaddingValues = PaddingValues(AppSpacing.m),
    onClick: (() -> Unit)? = null,
    content: @Composable ColumnScope.() -> Unit
) {
    val dark = LocalAppThemeState.current.dark
    val shape = RoundedCornerShape(AppRadius.m)
    val colors = CardDefaults.cardColors(containerColor = AppColors.card(dark))
    val border = androidx.compose.foundation.BorderStroke(1.dp, AppColors.hairline(dark))
    if (onClick != null) {
        Card(onClick = onClick, modifier = modifier.fillMaxWidth(), shape = shape, colors = colors, border = border) {
            Column(Modifier.padding(padding), verticalArrangement = Arrangement.spacedBy(AppSpacing.s), content = content)
        }
    } else {
        Card(modifier = modifier.fillMaxWidth(), shape = shape, colors = colors, border = border) {
            Column(Modifier.padding(padding), verticalArrangement = Arrangement.spacedBy(AppSpacing.s), content = content)
        }
    }
}

@Composable
fun SectionTitle(title: String, action: String? = null, onAction: (() -> Unit)? = null) {
    Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
        Text(title, style = AppTypography.heading(16), modifier = Modifier.weight(1f))
        if (action != null && onAction != null) {
            Text(action, style = AppTypography.caption(13), color = AppColors.Terracotta, modifier = Modifier.clickable(onClick = onAction))
        }
    }
}

@Composable
fun Pill(text: String, tint: Color = AppColors.Terracotta, filled: Boolean = false) {
    val bg = if (filled) tint else tint.copy(alpha = 0.12f)
    val fg = if (filled) Color.White else tint
    Box(
        Modifier
            .clip(RoundedCornerShape(999.dp))
            .background(bg)
            .padding(horizontal = 10.dp, vertical = 5.dp)
    ) {
        Text(text, style = AppTypography.caption(11), color = fg)
    }
}

@Composable
fun PrimaryActionButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
    loading: Boolean = false
) {
    Button(
        onClick = onClick,
        enabled = enabled && !loading,
        modifier = modifier.fillMaxWidth().height(48.dp),
        shape = RoundedCornerShape(AppRadius.s),
        colors = ButtonDefaults.buttonColors(containerColor = AppColors.Terracotta, contentColor = Color.White)
    ) {
        if (loading) {
            CircularProgressIndicator(Modifier.size(18.dp), strokeWidth = 2.dp, color = Color.White)
            Spacer(Modifier.width(8.dp))
        }
        Text(text, style = AppTypography.heading(15))
    }
}

@Composable
fun SecondaryActionButton(text: String, onClick: () -> Unit, modifier: Modifier = Modifier, enabled: Boolean = true) {
    OutlinedButton(
        onClick = onClick,
        enabled = enabled,
        modifier = modifier.height(42.dp),
        shape = RoundedCornerShape(AppRadius.s),
        border = androidx.compose.foundation.BorderStroke(1.dp, AppColors.Terracotta.copy(alpha = 0.35f)),
        colors = ButtonDefaults.outlinedButtonColors(contentColor = AppColors.Terracotta)
    ) { Text(text, style = AppTypography.caption(13)) }
}

@Composable
fun AppTextField(
    value: String,
    onValueChange: (String) -> Unit,
    label: String,
    modifier: Modifier = Modifier,
    placeholder: String = "",
    singleLine: Boolean = true,
    minLines: Int = 1,
    keyboardOptions: KeyboardOptions = KeyboardOptions.Default,
    isPassword: Boolean = false,
    trailing: @Composable (() -> Unit)? = null
) {
    val dark = LocalAppThemeState.current.dark
    Column(modifier, verticalArrangement = Arrangement.spacedBy(4.dp)) {
        Text(label, style = AppTypography.caption(12), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.7f))
        OutlinedTextField(
            value = value,
            onValueChange = onValueChange,
            modifier = Modifier.fillMaxWidth(),
            placeholder = { if (placeholder.isNotBlank()) Text(placeholder) },
            singleLine = singleLine,
            minLines = minLines,
            keyboardOptions = keyboardOptions,
            visualTransformation = if (isPassword) PasswordVisualTransformation() else VisualTransformation.None,
            trailingIcon = trailing,
            shape = RoundedCornerShape(AppRadius.s),
            colors = OutlinedTextFieldDefaults.colors(
                focusedBorderColor = AppColors.Terracotta.copy(alpha = 0.6f),
                unfocusedBorderColor = AppColors.hairline(dark),
                focusedContainerColor = AppColors.cardAlt(dark),
                unfocusedContainerColor = AppColors.cardAlt(dark)
            )
        )
    }
}

@Composable
fun StatTile(value: String, label: String, tint: Color = AppColors.Terracotta, modifier: Modifier = Modifier) {
    Column(modifier, horizontalAlignment = Alignment.CenterHorizontally) {
        Text(value, style = AppTypography.number(22), color = tint)
        Text(label, style = AppTypography.caption(11), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.65f))
    }
}

@Composable
fun IconBadge(icon: @Composable () -> Unit, tint: Color) {
    Box(
        Modifier.size(38.dp).clip(CircleShape).background(tint.copy(alpha = 0.14f)),
        contentAlignment = Alignment.Center
    ) { icon() }
}

@Composable
fun EmptyState(title: String, message: String, icon: @Composable () -> Unit) {
    Column(Modifier.fillMaxWidth().padding(vertical = AppSpacing.l), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(AppSpacing.s)) {
        Box(Modifier.size(52.dp).clip(CircleShape).background(AppColors.Terracotta.copy(alpha = 0.1f)), contentAlignment = Alignment.Center) { icon() }
        Text(title, style = AppTypography.heading(16))
        Text(message, style = AppTypography.body(13), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.68f))
    }
}

@Composable
fun LoadingBlock(message: String = "Загрузка…") {
    Row(Modifier.fillMaxWidth().padding(AppSpacing.l), horizontalArrangement = Arrangement.Center, verticalAlignment = Alignment.CenterVertically) {
        CircularProgressIndicator(Modifier.size(20.dp), strokeWidth = 2.dp, color = AppColors.Terracotta)
        Spacer(Modifier.width(10.dp))
        Text(message, style = AppTypography.body(14), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.7f))
    }
}

@Composable
fun ErrorBlock(message: String, onRetry: () -> Unit) {
    AppCard {
        Text(message, style = AppTypography.body(14), color = MaterialTheme.colorScheme.error)
        SecondaryActionButton("Повторить", onRetry)
    }
}

@Composable
fun AppTopBrand() {
    val dark = LocalAppThemeState.current.dark
    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
        Box(
            Modifier.size(58.dp).clip(CircleShape).background(Brush.linearGradient(listOf(AppColors.Terracotta, AppColors.TerracottaDeep))),
            contentAlignment = Alignment.Center
        ) { Text("FR", style = AppTypography.heading(18), color = Color.White) }
        Column {
            Text("Семейные рецепты", style = AppTypography.title(28), color = AppColors.titleColor(dark))
            Text("Меню, покупки и кладовая — в одном месте", style = AppTypography.body(13), color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.68f))
        }
    }
}
