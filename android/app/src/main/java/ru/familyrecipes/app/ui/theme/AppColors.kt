package ru.familyrecipes.app.ui.theme

import androidx.compose.ui.graphics.Color

object AppColors {
    val Cream = Color(0xFFFDF8F3)
    val Espresso = Color(0xFF161210)

    val Terracotta = Color(0xFFC4532E)
    val TerracottaSoft = Color(0xFFE7966D)
    val TerracottaDeep = Color(0xFF8A3419)

    val Sage = Color(0xFF5A7A5A)
    val SageSoft = Color(0xFFD9E5D4)

    val Amber = Color(0xFFCA9235)
    val Danger = Color(0xFFBD3D3D)

    val White = Color(0xFFFFFFFF)

    fun card(isDark: Boolean) = if (isDark) Color(0xFF211B18) else White
    fun cardAlt(isDark: Boolean) = if (isDark) Color(0xFF2B2420) else Color(0xFFFAF5F0)
    fun hairline(isDark: Boolean) = if (isDark) Color.White.copy(alpha = 0.10f) else Color(0xFFE5DDD7)
    fun pageBackground(isDark: Boolean) = if (isDark) Espresso else Cream
    fun titleColor(isDark: Boolean) = if (isDark) Color.White else TerracottaDeep
}
