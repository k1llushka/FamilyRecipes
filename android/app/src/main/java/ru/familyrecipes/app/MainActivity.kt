package ru.familyrecipes.app

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.CalendarMonth
import androidx.compose.material.icons.outlined.Home
import androidx.compose.material.icons.outlined.Kitchen
import androidx.compose.material.icons.outlined.RestaurantMenu
import androidx.compose.material.icons.outlined.ShoppingCart
import androidx.compose.material3.Icon
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.NavigationBarItemDefaults
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.lifecycle.viewmodel.compose.viewModel
import ru.familyrecipes.app.ui.screens.AuthScreen
import ru.familyrecipes.app.ui.screens.DishesScreen
import ru.familyrecipes.app.ui.screens.FamilyScreen
import ru.familyrecipes.app.ui.screens.HomeScreen
import ru.familyrecipes.app.ui.screens.MenuScreen
import ru.familyrecipes.app.ui.screens.PantryScreen
import ru.familyrecipes.app.ui.screens.SettingsScreen
import ru.familyrecipes.app.ui.screens.ShoppingScreen
import ru.familyrecipes.app.ui.theme.AppColors
import ru.familyrecipes.app.ui.theme.AppTypography
import ru.familyrecipes.app.ui.theme.FamilyRecipesTheme
import ru.familyrecipes.app.ui.theme.LocalAppThemeState

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            val vm: AppViewModel = viewModel()
            FamilyRecipesTheme(appearance = vm.state.appearance) {
                FamilyRecipesApp(vm)
            }
        }
    }
}

private data class TabItem(val label: String, val icon: androidx.compose.ui.graphics.vector.ImageVector)

@Composable
fun FamilyRecipesApp(vm: AppViewModel) {
    val state = vm.state
    val snackbar = remember { SnackbarHostState() }

    LaunchedEffect(state.toast) {
        val msg = state.toast ?: return@LaunchedEffect
        snackbar.showSnackbar(msg)
        vm.consumeToast()
    }
    LaunchedEffect(state.error) {
        val msg = state.error ?: return@LaunchedEffect
        snackbar.showSnackbar(msg)
        vm.clearError()
    }

    if (!state.isAuthenticated) {
        Scaffold(contentWindowInsets = WindowInsets.safeDrawing, snackbarHost = { SnackbarHost(snackbar) }) { padding ->
            Box(Modifier.fillMaxSize().padding(padding)) {
                AuthScreen(state = state, onLogin = vm::login, onRegister = vm::register)
            }
        }
        return
    }

    var tab by rememberSaveable { mutableIntStateOf(0) }
    var showSettings by rememberSaveable { mutableStateOf(false) }
    var showFamily by rememberSaveable { mutableStateOf(false) }
    val tabs = listOf(
        TabItem("Главная", Icons.Outlined.Home),
        TabItem("Меню", Icons.Outlined.CalendarMonth),
        TabItem("Покупки", Icons.Outlined.ShoppingCart),
        TabItem("Кладовая", Icons.Outlined.Kitchen),
        TabItem("Блюда", Icons.Outlined.RestaurantMenu),
    )
    val dark = LocalAppThemeState.current.dark

    Scaffold(
        contentWindowInsets = WindowInsets.safeDrawing,
        snackbarHost = { SnackbarHost(snackbar) },
        bottomBar = {
            NavigationBar(containerColor = AppColors.card(dark)) {
                tabs.forEachIndexed { index, item ->
                    NavigationBarItem(
                        selected = tab == index,
                        onClick = { tab = index; showSettings = false; showFamily = false },
                        icon = { Icon(item.icon, contentDescription = item.label) },
                        label = { Text(item.label, style = AppTypography.caption(11), maxLines = 1) },
                        colors = NavigationBarItemDefaults.colors(
                            selectedIconColor = AppColors.Terracotta,
                            selectedTextColor = AppColors.Terracotta,
                            indicatorColor = AppColors.Terracotta.copy(alpha = 0.14f)
                        )
                    )
                }
            }
        }
    ) { padding ->
        Column(Modifier.fillMaxSize().padding(padding)) {
            when {
                showSettings -> SettingsScreen(state = state, vm = vm, onClose = { showSettings = false })
                showFamily -> FamilyScreen(state = state, vm = vm, onBack = { showFamily = false })
                tab == 0 -> HomeScreen(
                    state = state, vm = vm,
                    onOpenMenu = { tab = 1 },
                    onOpenShopping = { tab = 2 },
                    onOpenPantry = { tab = 3 },
                    onOpenDishes = { tab = 4 },
                    onOpenSettings = { showSettings = true },
                    onOpenFamily = { showFamily = true }
                )
                tab == 1 -> MenuScreen(state = state, vm = vm)
                tab == 2 -> ShoppingScreen(state = state, vm = vm)
                tab == 3 -> PantryScreen(state = state, vm = vm)
                tab == 4 -> DishesScreen(state = state, vm = vm)
            }
        }
    }
}
