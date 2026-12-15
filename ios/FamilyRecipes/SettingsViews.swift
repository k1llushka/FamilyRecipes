import SwiftUI
import UniformTypeIdentifiers

// MARK: - Settings

struct SettingsView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.colorScheme) private var scheme

    @State private var nameDraft = ""
    @State private var monthlyBudget = ""
    @State private var weeklyBudget = ""
    @State private var currency = "RUB"
    @State private var caloriesEnabled = false
    @State private var macrosEnabled = false
    @State private var dailyCalories = ""
    @State private var proteinTarget = ""
    @State private var fatTarget = ""
    @State private var carbTarget = ""

    var body: some View {
        Page(title: "Настройки", subtitle: "Профиль, бюджет и правила") {
            // Account
            Card {
                VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                    HStack(spacing: Theme.Spacing.m) {
                        ZStack {
                            Circle().fill(Theme.terracotta.opacity(0.15)).frame(width: 46, height: 46)
                            Text(initials)
                                .font(Theme.heading(17))
                                .foregroundStyle(Theme.terracotta)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(model.displayName)
                                .font(Theme.heading(16))
                            Text(model.email)
                                .font(Theme.caption(12))
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Pill(text: model.isOwner ? "Владелец" : "Участник",
                             color: model.isOwner ? Theme.amber : Theme.sage)
                    }

                    LabeledField(title: "Отображаемое имя", placeholder: "Как вас зовут", text: $nameDraft)
                    Button("Сохранить имя") {
                        Task { await model.updateProfile(displayName: nameDraft) }
                    }
                    .buttonStyle(SecondaryButtonStyle())
                    .disabled(nameDraft.trimmed.isEmpty || nameDraft == model.displayName)
                }
            }

            // Households
            if model.households.count > 1 {
                Card {
                    VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                        Text("Домохозяйство").font(Theme.heading(15))
                        ForEach(model.households) { household in
                            Button {
                                Task { await model.switchHousehold(to: household.id) }
                            } label: {
                                HStack {
                                    Image(systemName: model.selectedHouseholdId == household.id
                                          ? "largecircle.fill.circle" : "circle")
                                        .foregroundStyle(Theme.terracotta)
                                    Text(household.name)
                                        .font(Theme.body(15))
                                        .foregroundStyle(.primary)
                                    Spacer()
                                    Text(household.role)
                                        .font(Theme.caption(11))
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            // Appearance
            Card {
                VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                    Text("Оформление").font(Theme.heading(15))
                    Picker("Тема", selection: Binding(
                        get: { model.appearance },
                        set: { model.appearance = $0 }
                    )) {
                        Text("Системная").tag("system")
                        Text("Светлая").tag("light")
                        Text("Тёмная").tag("dark")
                    }
                    .pickerStyle(.segmented)
                }
            }

            // Budget
            Card {
                VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                    Text("Бюджет").font(Theme.heading(15))
                    HStack(spacing: Theme.Spacing.s) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("В месяц").font(Theme.caption(12)).foregroundStyle(.secondary)
                            UnitField(placeholder: "30000", text: $monthlyBudget, unit: currency)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text("В неделю").font(Theme.caption(12)).foregroundStyle(.secondary)
                            UnitField(placeholder: "7000", text: $weeklyBudget, unit: currency)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Валюта").font(Theme.caption(12)).foregroundStyle(.secondary)
                            TextField("RUB", text: $currency)
                                .font(Theme.body(15))
                                .textInputAutocapitalization(.characters)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .background(RoundedRectangle(cornerRadius: Theme.Radius.s).fill(Color.primary.opacity(0.05)))
                        }
                        .frame(width: 84)
                    }
                    Button("Сохранить бюджет") {
                        Task {
                            await model.saveBudget(
                                monthly: Fmt.parseDecimal(monthlyBudget),
                                weekly: Fmt.parseDecimal(weeklyBudget),
                                currency: currency.trimmed.isEmpty ? "RUB" : currency.trimmed
                            )
                        }
                    }
                    .buttonStyle(SecondaryButtonStyle())
                }
            }

            // Nutrition
            Card {
                VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                    Text("Питание").font(Theme.heading(15))
                    Toggle("Показывать калории", isOn: $caloriesEnabled).tint(Theme.terracotta)
                    Toggle("Показывать БЖУ", isOn: $macrosEnabled).tint(Theme.terracotta)

                    if caloriesEnabled || macrosEnabled {
                        HStack(spacing: Theme.Spacing.s) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("ккал/день").font(Theme.caption(11)).foregroundStyle(.secondary)
                                UnitField(placeholder: "2000", text: $dailyCalories, unit: "")
                            }
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Белки").font(Theme.caption(11)).foregroundStyle(.secondary)
                                UnitField(placeholder: "90", text: $proteinTarget, unit: "г")
                            }
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Жиры").font(Theme.caption(11)).foregroundStyle(.secondary)
                                UnitField(placeholder: "70", text: $fatTarget, unit: "г")
                            }
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Углеводы").font(Theme.caption(11)).foregroundStyle(.secondary)
                                UnitField(placeholder: "250", text: $carbTarget, unit: "г")
                            }
                        }
                    }

                    Button("Сохранить питание") {
                        Task {
                            await model.saveNutrition(NutritionWrite(
                                isCaloriesEnabled: caloriesEnabled,
                                isMacrosEnabled: macrosEnabled,
                                dailyCalorieTarget: Fmt.parseDecimal(dailyCalories),
                                proteinTarget: Fmt.parseDecimal(proteinTarget),
                                fatTarget: Fmt.parseDecimal(fatTarget),
                                carbohydratesTarget: Fmt.parseDecimal(carbTarget)
                            ))
                        }
                    }
                    .buttonStyle(SecondaryButtonStyle())

                    Text("КБЖУ считается только по блюдам, у которых указана калорийность.")
                        .font(Theme.caption(11))
                        .foregroundStyle(.secondary)
                }
            }

            // Navigation
            Card {
                VStack(spacing: 0) {
                    NavigationLink { MenuRulesView() } label: {
                        IconRow(icon: "slider.horizontal.3", title: "Правила меню",
                                subtitle: "Повторяемость и длительность готовки") {
                            chevron
                        }
                    }
                    .buttonStyle(.plain)
                    Divider().overlay(Theme.hairline(scheme))
                    NavigationLink { BudgetView() } label: {
                        IconRow(icon: "chart.pie.fill", title: "Бюджет и расходы",
                                subtitle: "Сводка по категориям") {
                            chevron
                        }
                    }
                    .buttonStyle(.plain)
                    Divider().overlay(Theme.hairline(scheme))
                    NavigationLink { ImportView() } label: {
                        IconRow(icon: "square.and.arrow.down.fill", title: "Импорт из Excel",
                                subtitle: "Меню и закупки из книги .xlsx") {
                            chevron
                        }
                    }
                    .buttonStyle(.plain)
                    Divider().overlay(Theme.hairline(scheme))
                    NavigationLink { FamilyView() } label: {
                        IconRow(icon: "person.2.fill", title: "Состав семьи",
                                subtitle: "\(model.activeMembers.count) активных") {
                            chevron
                        }
                    }
                    .buttonStyle(.plain)
                }
            }

            Button(role: .destructive) {
                Task { await model.logout() }
            } label: {
                Label("Выйти из аккаунта", systemImage: "rectangle.portrait.and.arrow.right")
            }
            .buttonStyle(SecondaryButtonStyle())

            Text("Семейные рецепты · версия 1.0")
                .font(Theme.caption(11))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
                .padding(.top, Theme.Spacing.s)
        }
        .task {
            await model.loadSettings()
            nameDraft = model.displayName
            monthlyBudget = model.budget?.monthlyBudget.map { Fmt.quantity($0) } ?? ""
            weeklyBudget = model.budget?.weeklyBudget.map { Fmt.quantity($0) } ?? ""
            currency = model.budget?.currency ?? "RUB"
            caloriesEnabled = model.nutrition?.isCaloriesEnabled ?? false
            macrosEnabled = model.nutrition?.isMacrosEnabled ?? false
            dailyCalories = model.nutrition?.dailyCalorieTarget.map { Fmt.quantity($0) } ?? ""
            proteinTarget = model.nutrition?.proteinTarget.map { Fmt.quantity($0) } ?? ""
            fatTarget = model.nutrition?.fatTarget.map { Fmt.quantity($0) } ?? ""
            carbTarget = model.nutrition?.carbohydratesTarget.map { Fmt.quantity($0) } ?? ""
        }
    }

    private var initials: String {
        let parts = model.displayName.split(separator: " ").prefix(2)
        let letters = parts.compactMap { $0.first }.map(String.init).joined()
        return letters.isEmpty ? "?" : letters.uppercased()
    }

    private var chevron: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(.tertiary)
    }
}

// MARK: - Budget

struct BudgetView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.colorScheme) private var scheme

    @State private var from = Calendar.current.startOfDay(for: Date())
    @State private var to = Calendar.current.startOfDay(for: Date())

    var body: some View {
        Page(title: "Бюджет", subtitle: "Расходы по спискам покупок") {
            Card {
                HStack(spacing: Theme.Spacing.s) {
                    DatePicker("С", selection: $from, displayedComponents: .date)
                        .labelsHidden()
                    DatePicker("По", selection: $to, displayedComponents: .date)
                        .labelsHidden()
                    Button {
                        Task { await model.loadBudgetSummary(from: from.apiDate, to: to.apiDate) }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Theme.terracotta)
                    }
                }
                .font(Theme.body(14))
            }

            if let summary = model.budgetSummary {
                HStack(spacing: Theme.Spacing.m) {
                    StatTile(value: Fmt.rubles(summary.actualCost), label: "потрачено", tint: Theme.sage)
                    StatTile(value: summary.estimatedCost.map { Fmt.rubles($0) } ?? "—",
                             label: "оценка", tint: Theme.terracotta)
                    StatTile(value: summary.monthlyBudget.map { Fmt.rubles($0) } ?? "—",
                             label: "лимит", tint: Theme.amber)
                }
                .padding(.vertical, Theme.Spacing.s)
                .padding(.horizontal, Theme.Spacing.m)
                .background(Theme.card(scheme), in: RoundedRectangle(cornerRadius: Theme.Radius.m, style: .continuous))

                if let monthly = summary.monthlyBudget, monthly > 0 {
                    Card {
                        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                            Text("Использование лимита").font(Theme.heading(15))
                            GeometryReader { geo in
                                let total = Double(truncating: monthly as NSDecimalNumber)
                                let actualVal = Double(truncating: summary.actualCost as NSDecimalNumber)
                                let estVal = summary.estimatedCost.map { Double(truncating: $0 as NSDecimalNumber) } ?? actualVal
                                let usedRatio = min(1.0, max(0.0, estVal / max(1.0, total)))
                                ZStack(alignment: .leading) {
                                    Capsule().fill(Color.primary.opacity(0.08))
                                    Capsule()
                                        .fill(usedRatio >= 1.0 ? Theme.danger : Theme.sage)
                                        .frame(width: max(6, geo.size.width * usedRatio))
                                }
                            }
                            .frame(height: 10)

                            HStack {
                                Text("Остаток: \(Fmt.rubles(summary.remainingBudget ?? 0))")
                                    .font(Theme.caption(12))
                                    .foregroundStyle((summary.remainingBudget ?? 0) < 0 ? Theme.danger : Theme.sage)
                                Spacer()
                                Text("\(Int(min(100, max(0, (Double(truncating: summary.actualCost as NSDecimalNumber) / Double(truncating: monthly as NSDecimalNumber)) * 100))))%")
                                    .font(Theme.caption(12))
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }

                if summary.isOverBudget {
                    Card {
                        HStack(spacing: Theme.Spacing.s) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(Theme.danger)
                            Text("Прогноз превышает месячный бюджет.")
                                .font(Theme.body(14))
                        }
                    }
                }

                if summary.unknownPriceItems > 0 {
                    Card {
                        Text("У \(summary.unknownPriceItems) позиций нет цены — итоговая оценка может быть неточной.")
                            .font(Theme.caption(12))
                            .foregroundStyle(.secondary)
                    }
                }

                SectionTitle("По категориям")
                if summary.categories.isEmpty {
                    Card {
                        EmptyStateView(icon: "chart.bar", title: "Нет данных за период",
                                       message: "Сформируйте список покупок, чтобы увидеть расходы.")
                    }
                } else {
                    ForEach(summary.categories) { row in
                        Card {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(row.category)
                                        .font(Theme.body(15))
                                    Spacer()
                                    Text(Fmt.rubles(row.actualCost > 0 ? row.actualCost : row.estimatedCost))
                                        .font(Theme.caption(12))
                                        .foregroundStyle(row.actualCost > 0 ? Theme.sage : Theme.terracotta)
                                }
                                GeometryReader { geometry in
                                    let maxValue = summary.categories.map { max($0.actualCost, $0.estimatedCost) }.max() ?? 1
                                    let ratio = maxValue > 0 ? Double(truncating: (max(row.actualCost, row.estimatedCost) / maxValue) as NSDecimalNumber) : 0
                                    ZStack(alignment: .leading) {
                                        Capsule().fill(Color.primary.opacity(0.07))
                                        Capsule()
                                            .fill(Theme.terracotta.opacity(0.75))
                                            .frame(width: max(4, geometry.size.width * ratio))
                                    }
                                }
                                .frame(height: 7)
                            }
                        }
                    }
                }
            } else {
                Card {
                    EmptyStateView(icon: "chart.pie", title: "Сводка не загружена",
                                   message: "Нажмите «Обновить», чтобы построить отчёт за период.")
                }
            }
        }
        .task {
            to = Calendar.current.date(byAdding: .day, value: 30, to: from) ?? from
            await model.loadBudgetSummary(from: from.apiDate, to: to.apiDate)
        }
    }
}

// MARK: - Excel import

struct ImportView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.colorScheme) private var scheme

    @State private var showPicker = false

    var body: some View {
        Page(title: "Импорт из Excel", subtitle: "Загрузите книгу .xlsx с меню и закупками") {
            Card {
                VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                    Text("Поддерживаются листы расписания, салатов и списка покупок.")
                        .font(Theme.body(14))
                        .foregroundStyle(.secondary)
                    Button {
                        showPicker = true
                    } label: {
                        Label("Выбрать файл .xlsx", systemImage: "doc.badge.plus")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(model.isLoading)
                }
            }

            if let result = model.lastImport {
                Card {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Image(systemName: "checkmark.seal.fill").foregroundStyle(Theme.sage)
                            Text(result.alreadyImported ? "Книга уже импортирована" : "Импорт завершён")
                                .font(Theme.heading(15))
                        }
                        VStack(alignment: .leading, spacing: 3) {
                            row("Строк расписания", result.scheduleRows)
                            row("Составов блюд", result.compositionRows)
                            row("Закупок", result.shoppingRows)
                            row("Недельных позиций", result.weeklyRows)
                            row("Незавершённых блюд", result.draftDishesCount)
                        }
                    }
                }
            }

            SectionTitle("История импортов", action: "Обновить") {
                Task { await model.loadImportHistory() }
            }

            if model.importHistory.isEmpty {
                Card {
                    EmptyStateView(icon: "clock.arrow.circlepath", title: "Импортов ещё не было",
                                   message: "Загруженные книги появятся здесь.")
                }
            } else {
                ForEach(model.importHistory) { batch in
                    Card {
                        IconRow(icon: "doc.text.fill", tint: Theme.sage,
                                title: batch.sourceFile,
                                subtitle: batch.importedAt.map { String($0.prefix(16)).replacingOccurrences(of: "T", with: " ") })
                    }
                }
            }
        }
        .fileImporter(
            isPresented: $showPicker,
            allowedContentTypes: [.init(filenameExtension: "xlsx") ?? .data],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                guard let url = urls.first else { return }
                let accessing = url.startAccessingSecurityScopedResource()
                defer { if accessing { url.stopAccessingSecurityScopedResource() } }
                do {
                    let data = try Data(contentsOf: url)
                    Task { await model.importExcel(fileName: url.lastPathComponent, data: data) }
                } catch {
                    model.error = "Не удалось прочитать файл: \(error.localizedDescription)"
                }
            case .failure(let error):
                model.error = error.localizedDescription
            }
        }
        .task { await model.loadImportHistory() }
    }

    private func row(_ title: String, _ value: Int) -> some View {
        HStack {
            Text(title).font(Theme.caption(12)).foregroundStyle(.secondary)
            Spacer()
            Text(String(value))
                .font(Theme.caption(12))
                .foregroundStyle(.primary)
        }
    }
}
