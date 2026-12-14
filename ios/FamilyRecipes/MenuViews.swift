import SwiftUI

// MARK: - Menu tab

struct MenuView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.colorScheme) private var scheme

    @State private var start = Calendar.current.startOfDay(for: Date())
    @State private var days = 7
    @State private var planName = "Меню семьи"

    private var end: Date {
        Calendar.current.date(byAdding: .day, value: max(0, days - 1), to: start) ?? start
    }

    var body: some View {
        Page(title: "Меню", subtitle: "Составьте план — продукты посчитаются сами") {
            Card {
                VStack(alignment: .leading, spacing: Theme.Spacing.m) {
                    DatePicker("Начало", selection: $start, displayedComponents: .date)
                        .font(Theme.body(15))

                    Picker("Длительность", selection: $days) {
                        Text("День").tag(1)
                        Text("Неделя").tag(7)
                        Text("Месяц").tag(31)
                    }
                    .pickerStyle(.segmented)

                    Text("Период: \(Fmt.range(start.apiDate, end.apiDate))")
                        .font(Theme.caption(12))
                        .foregroundStyle(.secondary)
                }
            }

            Button {
                Task { await model.generate(from: start, to: end) }
            } label: {
                Label("Составить меню", systemImage: "wand.and.stars")
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(model.isLoading)

            if let preview = model.preview {
                previewCard(preview, isRegeneration: false)
            }

            if let regeneration = model.regeneratePreview {
                Card {
                    VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                        HStack {
                            Image(systemName: "arrow.triangle.2.circlepath")
                                .foregroundStyle(Theme.amber)
                            Text("Новый вариант меню")
                                .font(Theme.heading(16))
                            Spacer()
                            Pill(text: "\(regeneration.entries.count) позиций", color: Theme.amber)
                        }
                        Text("Старый план не изменится, пока вы не подтвердите замену.")
                            .font(Theme.caption(12))
                            .foregroundStyle(.secondary)
                        ForEach(regeneration.entries.byDate, id: \.date) { day in
                            Text("\(Fmt.date(day.date)) · \(day.entries.count) приёмов")
                                .font(Theme.caption(12))
                                .foregroundStyle(.secondary)
                        }
                        HStack(spacing: Theme.Spacing.s) {
                            Button("Применить") {
                                if let plan = model.selectedPlan {
                                    Task { await model.confirmRegeneration(planId: plan.id) }
                                }
                            }
                            .buttonStyle(PrimaryButtonStyle())

                            Button("Отменить") {
                                model.regeneratePreview = nil
                            }
                            .buttonStyle(SecondaryButtonStyle())
                        }
                    }
                }
            }

            SectionTitle("Сохранённые планы")
            if model.plans.isEmpty {
                Card {
                    EmptyStateView(icon: "calendar", title: "Планов пока нет",
                                   message: "Сгенерируйте меню и сохраните его, чтобы считать продукты.")
                }
            } else {
                ForEach(model.plans) { plan in
                    NavigationLink {
                        MenuPlanDetailView(planId: plan.id)
                    } label: {
                        Card {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(plan.name)
                                        .font(Theme.heading(16))
                                        .foregroundStyle(.primary)
                                    Text(Fmt.range(plan.startDate, plan.endDate))
                                        .font(Theme.caption(12))
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 4) {
                                    Pill(text: "\(plan.entryCount ?? plan.entries?.count ?? 0) приёмов",
                                         color: Theme.terracotta)
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(.tertiary)
                                }
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .onAppear { updateDefaultPlanName() }
        .onChange(of: start) { _, _ in
            model.preview = nil
            updateDefaultPlanName()
        }
        .onChange(of: days) { _, _ in
            model.preview = nil
            updateDefaultPlanName()
        }
        .refreshable { await model.loadAll() }
    }

    private func updateDefaultPlanName() {
        planName = "Меню на \(Fmt.shortRange(start.apiDate, end.apiDate))"
    }

    @ViewBuilder
    private func previewCard(_ preview: MenuPreview, isRegeneration: Bool) -> some View {
        Card {
            VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                HStack {
                    Text("Предложение")
                        .font(Theme.heading(16))
                    Spacer()
                    Pill(text: "\(preview.entries.count) позиций", color: Theme.sage)
                }

                if let warnings = preview.warnings, !warnings.isEmpty {
                    ForEach(warnings, id: \.self) { warning in
                        HStack(alignment: .top, spacing: 6) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.system(size: 11))
                                .foregroundStyle(Theme.amber)
                            Text(warning)
                                .font(Theme.caption(12))
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                ForEach(preview.entries.byDate, id: \.date) { day in
                    VStack(alignment: .leading, spacing: 6) {
                        Text("\(Fmt.weekday(day.date)) · \(Fmt.date(day.date))")
                            .font(Theme.caption(12))
                            .foregroundStyle(Theme.terracotta)
                        ForEach(day.entries) { entry in
                            HStack(alignment: .top, spacing: 6) {
                                Text(entry.meal)
                                    .font(Theme.caption(11))
                                    .foregroundStyle(.secondary)
                                    .frame(width: 58, alignment: .leading)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(entry.dish)
                                        .font(Theme.body(14))
                                    Text("\(Fmt.grams(entry.portionGramsPerPerson)) / чел · \(Fmt.quantity(entry.plannedServings)) порц.")
                                        .font(Theme.caption(11))
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                    .padding(.top, 4)
                }

                if !isRegeneration {
                    Divider().overlay(Theme.hairline(scheme))
                    LabeledField(title: "Название плана", placeholder: "Меню на неделю", text: $planName)
                    Button {
                        Task { await model.savePreview(name: planName) }
                    } label: {
                        Label("Подтвердить и сохранить", systemImage: "checkmark.circle.fill")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(planName.trimmed.isEmpty)
                }
            }
        }
    }
}

// MARK: - Plan detail

struct MenuPlanDetailView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.colorScheme) private var scheme

    let planId: Int

    @State private var nutrition: NutritionSummary?
    @State private var showDeleteConfirm = false
    @State private var replacingEntry: PlannedDish?

    private var plan: MenuPlanDetail? {
        model.selectedPlan?.id == planId ? model.selectedPlan : nil
    }

    var body: some View {
        Page(title: plan?.name ?? "План меню",
             subtitle: plan.map { Fmt.range($0.startDate, $0.endDate) }) {
            if let plan {
                HStack(spacing: Theme.Spacing.m) {
                    StatTile(value: "\(plan.entryCount ?? plan.entries.count)", label: "приёмов пищи")
                    StatTile(value: "\(Set(plan.entries.map(\.date)).count)", label: "дней", tint: Theme.sage)
                    StatTile(value: nutrition.map { Fmt.kcal($0.total.calories) } ?? "—",
                             label: "ккал всего", tint: Theme.amber)
                }
                .padding(.vertical, Theme.Spacing.s)
                .padding(.horizontal, Theme.Spacing.m)
                .background(Theme.card(scheme), in: RoundedRectangle(cornerRadius: Theme.Radius.m, style: .continuous))

                HStack(spacing: Theme.Spacing.s) {
                    Button {
                        Task { await model.regeneratePreview(planId: planId) }
                    } label: {
                        Label("Пересобрать", systemImage: "arrow.triangle.2.circlepath")
                    }
                    .buttonStyle(SecondaryButtonStyle())

                    Button {
                        Task { await model.loadPlan(planId) }
                    } label: {
                        Label("Обновить", systemImage: "arrow.clockwise")
                    }
                    .buttonStyle(SecondaryButtonStyle())
                }

                ForEach(plan.entries.byDate, id: \.date) { day in
                    VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                        SectionTitle("\(Fmt.weekday(day.date)) · \(Fmt.date(day.date))")

                        ForEach(day.entries) { entry in
                            Card {
                                HStack(alignment: .top, spacing: Theme.Spacing.s) {
                                    VStack(alignment: .leading, spacing: 3) {
                                        HStack(spacing: 6) {
                                            Text(entry.meal)
                                                .font(Theme.caption(11))
                                                .foregroundStyle(Theme.terracotta)
                                            if entry.isLocked == true {
                                                Image(systemName: "lock.fill")
                                                    .font(.system(size: 9))
                                                    .foregroundStyle(Theme.amber)
                                            }
                                            if entry.isReheated == true {
                                                Pill(text: "разогрев", color: Theme.sage)
                                            }
                                        }
                                        Text(entry.dish)
                                            .font(Theme.heading(15))
                                        Text("\(Fmt.grams(entry.portionGramsPerPerson)) на человека · \(Fmt.quantity(entry.plannedServings)) порц.")
                                            .font(Theme.caption(11))
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer(minLength: 0)
                                    HStack(spacing: 8) {
                                        Button {
                                            replacingEntry = entry
                                        } label: {
                                            Text("Заменить")
                                                .font(Theme.caption(11))
                                                .foregroundStyle(Theme.terracotta)
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 4)
                                                .background(
                                                    Capsule().stroke(Theme.terracotta.opacity(0.4), lineWidth: 1)
                                                )
                                        }
                                        .buttonStyle(.plain)

                                        if let entryId = entry.entryId {
                                            Button {
                                                Task {
                                                    await model.setEntryLocked(
                                                        planId: planId, entryId: entryId,
                                                        locked: !(entry.isLocked ?? false)
                                                    )
                                                }
                                            } label: {
                                                Image(systemName: entry.isLocked == true ? "lock.fill" : "lock.open")
                                                    .font(.system(size: 13, weight: .semibold))
                                                    .foregroundStyle(entry.isLocked == true ? Theme.amber : Color.secondary)
                                                    .frame(width: 32, height: 32)
                                                    .background(Circle().fill(Color.primary.opacity(0.06)))
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                }

                                if let ingredients = entry.ingredients, !ingredients.isEmpty {
                                    DisclosureGroup {
                                        VStack(alignment: .leading, spacing: 4) {
                                            ForEach(ingredients) { ingredient in
                                                HStack {
                                                    Text(ingredient.name)
                                                        .font(Theme.body(13))
                                                    Spacer()
                                                    Text(Fmt.quantity(ingredient.quantity, unit: ingredient.unit))
                                                        .font(Theme.caption(12))
                                                        .foregroundStyle(.secondary)
                                                }
                                            }
                                        }
                                        .padding(.top, 4)
                                    } label: {
                                        Text("Состав · \(ingredients.count)")
                                            .font(Theme.caption(12))
                                            .foregroundStyle(Theme.terracotta)
                                    }
                                }

                                if let steps = entry.steps, !steps.isEmpty {
                                    DisclosureGroup {
                                        VStack(alignment: .leading, spacing: 6) {
                                            ForEach(steps) { step in
                                                HStack(alignment: .top, spacing: 6) {
                                                    Text("\(step.stepNumber).")
                                                        .font(Theme.caption(12))
                                                        .foregroundStyle(Theme.terracotta)
                                                    Text(step.instruction)
                                                        .font(Theme.body(13))
                                                }
                                            }
                                        }
                                        .padding(.top, 4)
                                    } label: {
                                        Text("Приготовление · \(steps.count) шагов")
                                            .font(Theme.caption(12))
                                            .foregroundStyle(Theme.terracotta)
                                    }
                                }
                            }
                        }
                    }
                }

                Card {
                    VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                        Text("Продукты на этот план")
                            .font(Theme.heading(16))
                        Text("Список покупок считается из ингредиентов всех блюд с учётом кладовой.")
                            .font(Theme.caption(12))
                            .foregroundStyle(.secondary)
                        Button {
                            Task {
                                await model.createShoppingList(name: "", plan: MenuPlanSummary(
                                    id: plan.id, name: plan.name, startDate: plan.startDate,
                                    endDate: plan.endDate, status: plan.status, createdAt: nil,
                                    entryCount: plan.entryCount, entries: nil
                                ))
                            }
                        } label: {
                            Label("Сформировать список покупок", systemImage: "cart.badge.plus")
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    }
                }

                Button(role: .destructive) {
                    showDeleteConfirm = true
                } label: {
                    Label("Удалить план", systemImage: "trash")
                }
                .buttonStyle(SecondaryButtonStyle())
                .confirmationDialog("Удалить план «\(plan.name)»?", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
                    Button("Удалить", role: .destructive) {
                        Task {
                            await model.deletePlan(planId)
                            model.selectedPlan = nil
                        }
                    }
                    Button("Отмена", role: .cancel) {}
                }
            } else {
                Card {
                    ProgressView().frame(maxWidth: .infinity).padding()
                }
            }
        }
        .task {
            await model.loadPlan(planId)
            nutrition = await model.nutrition(planId: planId)
        }
        .sheet(item: $replacingEntry) { entry in
            if let entryId = entry.entryId {
                ReplaceDishSheet(
                    planId: planId,
                    entryId: entryId,
                    currentDishName: entry.dish,
                    categoryName: entry.category
                )
                .environmentObject(model)
            }
        }
    }
}

// MARK: - Replace Dish Sheet

struct ReplaceDishSheet: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    let planId: Int
    let entryId: Int
    let currentDishName: String
    let categoryName: String?

    @State private var search = ""

    private var availableDishes: [Dish] {
        model.dishes.filter { dish in
            guard dish.isReady else { return false }
            if let categoryName, !categoryName.isEmpty {
                if (dish.category ?? "").caseInsensitiveCompare(categoryName) != .orderedSame {
                    return false
                }
            }
            if !search.trimmed.isEmpty {
                return dish.name.lowercased().contains(search.trimmed.lowercased())
            }
            return true
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: Theme.Spacing.m) {
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                    TextField("Поиск блюда для замены", text: $search)
                        .font(Theme.body(15))
                        .autocorrectionDisabled()
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(Theme.cardAlt(scheme), in: RoundedRectangle(cornerRadius: Theme.Radius.s))
                .padding(.horizontal, Theme.Spacing.l)

                if availableDishes.isEmpty {
                    Card {
                        EmptyStateView(
                            icon: "fork.knife",
                            title: "Нет подходящих блюд",
                            message: "В категории «\(categoryName ?? "Общая")» больше нет готовых блюд."
                        )
                    }
                    .padding(.horizontal, Theme.Spacing.l)
                } else {
                    List(availableDishes) { dish in
                        Button {
                            Task {
                                await model.replaceEntryDish(planId: planId, entryId: entryId, dishId: dish.id)
                                dismiss()
                            }
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(dish.name)
                                        .font(Theme.heading(15))
                                        .foregroundStyle(.primary)
                                    if let kcal = dish.caloriesPer100Grams {
                                        Text("\(Fmt.kcal(kcal)) на 100 г")
                                            .font(Theme.caption(11))
                                            .foregroundStyle(Theme.amber)
                                    }
                                }
                                Spacer()
                                if dish.name == currentDishName {
                                    Pill(text: "Текущее", color: Theme.sage)
                                } else {
                                    Pill(text: "Выбрать", color: Theme.terracotta)
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .background(Theme.pageBackground(scheme).ignoresSafeArea())
            .navigationTitle("Замена блюда")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
            }
        }
        .appSheetStyle()
    }
}
