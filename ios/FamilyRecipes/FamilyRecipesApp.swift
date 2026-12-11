import SwiftUI

@main
struct FamilyRecipesApp: App {
    @StateObject private var model = AppModel()

    var body: some Scene {
        WindowGroup {
            RootScreen()
                .environmentObject(model)
                .tint(Theme.terracotta)
                .preferredColorScheme(preferredScheme)
                .task { await model.bootstrap() }
        }
    }

    /// Appearance comes from Settings; nil means "follow the system".
    private var preferredScheme: ColorScheme? {
        switch model.appearance {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }
}

// MARK: - Root

struct RootScreen: View {
    @EnvironmentObject private var model: AppModel
    @State private var presentedError: String?

    var body: some View {
        Group {
            if model.isAuthenticated {
                RootTabs()
            } else {
                AuthenticationView()
            }
        }
        .animation(.easeInOut(duration: 0.25), value: model.isAuthenticated)
        .overlay(alignment: .bottom) { ToastOverlay() }
        .onChange(of: model.error) { _, error in
            guard let error else { return }
            Task { @MainActor in
                await Task.yield()
                presentedError = error
            }
        }
        .alert("Не удалось выполнить", isPresented: Binding(
            get: { presentedError != nil },
            set: { isPresented in
                if !isPresented {
                    presentedError = nil
                    clearModelErrorAfterUpdate()
                }
            }
        )) {
            Button("Понятно", role: .cancel) {
                presentedError = nil
                clearModelErrorAfterUpdate()
            }
        } message: {
            Text(presentedError ?? "")
        }
        .overlay {
            if let message = model.busyMessage {
                BusyOverlay(message: message)
            }
        }
    }

    /// Alert bindings can be written while SwiftUI is updating the view tree.
    /// Defer the published model change until that update has finished.
    private func clearModelErrorAfterUpdate() {
        Task { @MainActor in
            await Task.yield()
            model.error = nil
        }
    }


}

struct BusyOverlay: View {
    var message: String

    var body: some View {
        ZStack {
            Color.black.opacity(0.28).ignoresSafeArea()
            VStack(spacing: Theme.Spacing.m) {
                ProgressView()
                    .controlSize(.large)
                    .tint(Theme.terracotta)
                Text(message)
                    .font(Theme.body(14))
                    .foregroundStyle(.primary)
            }
            .padding(.horizontal, Theme.Spacing.xl)
            .padding(.vertical, Theme.Spacing.l)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: Theme.Radius.m, style: .continuous))
        }
        .transition(.opacity)
    }
}

struct ToastOverlay: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        Group {
            if let toast = model.toast {
                HStack(spacing: Theme.Spacing.s) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Theme.sage)
                    Text(toast)
                        .font(Theme.body(14))
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                }
                .padding(.horizontal, Theme.Spacing.m)
                .padding(.vertical, Theme.Spacing.s + 2)
                .background(.regularMaterial, in: Capsule())
                .overlay(Capsule().stroke(Theme.hairline(.light), lineWidth: 1))
                .padding(.bottom, 96)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: model.toast)
    }
}

// MARK: - Auth

struct AuthenticationView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.colorScheme) private var scheme

    @State private var isRegistering = false
    @State private var email = ""
    @State private var password = ""
    @State private var displayName = ""
    @State private var householdName = ""

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.l) {
                Spacer(minLength: 40)

                VStack(spacing: Theme.Spacing.s) {
                    ZStack {
                        Circle()
                            .fill(LinearGradient(
                                colors: [Theme.terracotta, Theme.terracottaDeep],
                                startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 74, height: 74)
                        Image(systemName: "fork.knife")
                            .font(.system(size: 30, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    Text("Семейные рецепты")
                        .font(Theme.title(30))
                        .foregroundStyle(scheme == .dark ? .white : Theme.terracottaDeep)
                    Text(isRegistering
                         ? "Создайте семью и планируйте питание вместе"
                         : "Меню, покупки и кладовая — в одном месте")
                        .font(Theme.body(14))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }

                Card(padding: Theme.Spacing.l) {
                    VStack(spacing: Theme.Spacing.m) {
                        LabeledField(title: "Email", placeholder: "you@example.com", text: $email, keyboard: .emailAddress)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Пароль")
                                .font(Theme.caption(12))
                                .foregroundStyle(.secondary)
                            SecureField("Минимум 8 символов", text: $password)
                                .font(Theme.body(15))
                                .textContentType(isRegistering ? .newPassword : .password)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .background(
                                    RoundedRectangle(cornerRadius: Theme.Radius.s, style: .continuous)
                                        .fill(Color.primary.opacity(0.05))
                                )
                        }

                        if isRegistering {
                            LabeledField(title: "Ваше имя", placeholder: "Как к вам обращаться", text: $displayName)
                            LabeledField(title: "Название семьи", placeholder: "Например, «Наша семья»", text: $householdName)
                        }

                        Button {
                            Task {
                                if isRegistering {
                                    await model.register(email: email, password: password,
                                                         displayName: displayName, householdName: householdName)
                                } else {
                                    await model.login(email: email, password: password)
                                }
                            }
                        } label: {
                            Text(isRegistering ? "Создать аккаунт" : "Войти")
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        .disabled(model.isLoading)

                        Button(isRegistering ? "У меня уже есть аккаунт" : "Создать новый аккаунт") {
                            withAnimation(.easeInOut(duration: 0.2)) { isRegistering.toggle() }
                        }
                        .font(Theme.caption(13))
                        .foregroundStyle(Theme.terracotta)
                    }
                }

                Text("Данные хранятся на вашем сервере FamilyRecipes.")
                    .font(Theme.caption(11))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                Spacer(minLength: 20)
            }
            .padding(.horizontal, Theme.Spacing.l)
        }
        .background(Theme.pageBackground(scheme).ignoresSafeArea())
    }
}

// MARK: - Tabs

struct RootTabs: View {
    var body: some View {
        TabView {
            NavigationStack { HomeView() }
                .tabItem { Label("Главная", systemImage: "house.fill") }

            NavigationStack { MenuView() }
                .tabItem { Label("Меню", systemImage: "calendar") }

            NavigationStack { ShoppingView() }
                .tabItem { Label("Покупки", systemImage: "cart.fill") }

            NavigationStack { PantryView() }
                .tabItem { Label("Кладовая", systemImage: "shippingbox.fill") }

            NavigationStack { DishesView() }
                .tabItem { Label("Блюда", systemImage: "fork.knife") }
        }
    }
}
