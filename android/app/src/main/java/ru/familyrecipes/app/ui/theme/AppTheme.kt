package ru.familyrecipes.app.ui.theme

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.graphics.Color

private val LightColors = lightColorScheme(
    primary = AppColors.Terracotta,
    onPrimary = Color.White,
    secondary = AppColors.Sage,
    onSecondary = Color.White,
    background = AppColors.Cream,
    onBackground = AppColors.TerracottaDeep,
    surface = AppColors.White,
    onSurface = Color(0xFF2A211D),
    error = AppColors.Danger,
    outline = Color(0xFFE5DDD7)
)

private val DarkColors = darkColorScheme(
    primary = AppColors.TerracottaSoft,
    onPrimary = Color(0xFF2A120A),
    secondary = AppColors.SageSoft,
    onSecondary = Color(0xFF1D2A1D),
    background = AppColors.Espresso,
    onBackground = Color.White,
    surface = Color(0xFF211B18),
    onSurface = Color(0xFFF6EFEA),
    error = Color(0xFFFF8A80),
    outline = Color.White.copy(alpha = 0.12f)
)

data class AppThemeState(val dark: Boolean)

val LocalAppThemeState = staticCompositionLocalOf { AppThemeState(false) }

@Composable
fun FamilyRecipesTheme(
    appearance: String = "system",
    content: @Composable () -> Unit
) {
    val dark = when (appearance) {
        "light" -> false
        "dark" -> true
        else -> isSystemInDarkTheme()
    }
    CompositionLocalProvider(LocalAppThemeState provides AppThemeState(dark)) {
        MaterialTheme(
            colorScheme = if (dark) DarkColors else LightColors,
            content = content
        )
    }
}
