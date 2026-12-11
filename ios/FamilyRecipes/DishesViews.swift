import SwiftUI

// MARK: - Dishes tab

struct DishesView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.colorScheme) private var scheme

    @State private var query = ""
    @State private var categoryFilter: Int?
    @State private var statusFilter = 0 // 0: Все, 1: Готовые, 2: Черновики, 3: Архив
    @State private var showEditor = false
    @State private var editingDish: Dish?

    // Multi-selection
    @State private var isSelecting = false
    @State private var selectedDishIds: Set<Int> = []
    @State private var showDeleteSelectedConfirm = false
    @State private var showClearAllConfirm = false

    private var filtered: [Dish] {
        model.dishes.filter { dish in
            switch statusFilter {
            case 1:
                if !dish.isReady { return false }
            case 2:
                if dish.status != "NeedsCompletion" { return false }
            case 3:
                if dish.status != "Inactive" { return false }
            default:
                if dish.status == "Inactive" { return false }
            }
            if let categoryFilter, dish.categoryId != categoryFilter { return false }
            if !query.trimmed.isEmpty {
                let needle = query.trimmed.lowercased()
                let haystack = [dish.name, dish.description ?? "", dish.category ?? ""]
                    .joined(separator: " ")
                    .lowercased()
                if !haystack.contains(needle) { return false }
            }
            return true
        }
    }

    private var grouped: [(category: String, items: [Dish])] {
        Dictionary(grouping: filtered) { $0.category ?? "Без категории" }
            .map { (category: $0.key, items: $0.value.sorted { $0.name < $1.name }) }
            .sorted { $0.category < $1.category }
    }

    var body: some View {
        Page(title: "Блюда", subtitle: "\(model.dishes.count) в каталоге · \(model.readyDishes.count) готовы") {
            HStack(spacing: Theme.Spacing.s) {
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    TextField("Поиск блюда или продукта", text: $query)
                        .font(Theme.body(15))
                        .autocorrectionDisabled()
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(Theme.cardAlt(scheme), in: RoundedRectangle(cornerRadius: Theme.Radius.s, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Radius.s, style: .continuous)
                        .stroke(Theme.hairline(scheme), lineWidth: 1)
                )
            }

            Picker("Статус", selection: $statusFilter) {
                Text("Все").tag(0)
                Text("Готовые").tag(1)
                Text("Черновики").tag(2)
                Text("Архив").tag(3)
            }
            .pickerStyle(.segmented)

            FilterChips(
                items: model.categories.map(\.id),
                label: { id in model.categories.first { $0.id == id }?.name ?? "" },
                selection: $categoryFilter
            )

            HStack(spacing: Theme.Spacing.s) {
                Button {
                    editingDish = nil
                    showEditor = true
                } label: {
                    Label("Добавить блюдо", systemImage: "plus.circle.fill")
                }
                .buttonStyle(PrimaryButtonStyle())

                Button {
                    isSelecting.toggle()
                    if !isSelecting { selectedDishIds.removeAll() }
                } label: {
                    Text(isSelecting ? "Готово" : "Выбрать")
                }
                .buttonStyle(SecondaryButtonStyle())
                .frame(width: 100)
            }

            if isSelecting {
                Card {
                    VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                        HStack {
                            Text("Выбрано: \(selectedDishIds.count)")
                                .font(Theme.heading(15))
                            Spacer()
                            Button(selectedDishIds.count == filtered.count ? "Снять всё" : "Выбрать все") {
                                if selectedDishIds.count == filtered.count {
                                    selectedDishIds.removeAll()
                                } else {
                                    selectedDishIds = Set(filtered.map(\.id))
                                }
                            }
                            .font(Theme.caption(13))
                            .foregroundStyle(Theme.terracotta)
                        }

                        HStack(spacing: Theme.Spacing.s) {
                            Button("Удалить выбранные") {
                                showDeleteSelectedConfirm = true
                            }
                            .buttonStyle(PrimaryButtonStyle())
                            .disabled(selectedDishIds.isEmpty)

                            Button("Очистить всё") {
                                showClearAllConfirm = true
                            }
                            .buttonStyle(SecondaryButtonStyle())
                            .tint(Theme.danger)
                        }
                    }
                }
                .confirmationDialog("Удалить выбранные блюда (\(selectedDishIds.count) шт.)?",
                                    isPresented: $showDeleteSelectedConfirm, titleVisibility: .visible) {
                    Button("Удалить / В архив", role: .destructive) {
                        let ids = Array(selectedDishIds)
                        Task {
                            await model.bulkDeleteDishes(ids: ids)
                            selectedDishIds.removeAll()
                            isSelecting = false
                        }
                    }
                    Button("Отмена", role: .cancel) {}
                }
                .confirmationDialog("Очистить весь каталог блюд? Используемые в меню блюда уйдут в архив, остальные будут удалены.",
                                    isPresented: $showClearAllConfirm, titleVisibility: .visible) {
                    Button("Очистить каталог", role: .destructive) {
                        Task {
                            await model.clearAllDishes()
                            selectedDishIds.removeAll()
                            isSelecting = false
                        }
                    }
                    Button("Отмена", role: .cancel) {}
                }
            }

            if grouped.isEmpty {
                Card {
                    EmptyStateView(
                        icon: "fork.knife",
                        title: "Ничего не найдено",
                        message: "Измените фильтры или добавьте новое блюдо."
                    )
                }
            }

            ForEach(grouped, id: \.category) { group in
                SectionTitle(group.category)
                ForEach(group.items) { dish in
                    if isSelecting {
                        Card {
                            HStack(spacing: Theme.Spacing.m) {
                                Button {
                                    if selectedDishIds.contains(dish.id) {
                                        selectedDishIds.remove(dish.id)
                                    } else {
                                        selectedDishIds.insert(dish.id)
                                    }
                                } label: {
                                    Image(systemName: selectedDishIds.contains(dish.id) ? "checkmark.circle.fill" : "circle")
                                        .font(.system(size: 22))
                                        .foregroundStyle(selectedDishIds.contains(dish.id) ? Theme.terracotta : Color.secondary)
                                }
                                .buttonStyle(.plain)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(dish.name)
                                        .font(Theme.heading(16))
                                        .foregroundStyle(.primary)
                                    Text(Fmt.grams(dish.defaultPortionGrams))
                                        .font(Theme.caption(11))
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Pill(
                                    text: dish.status == "Inactive" ? "Архив" : (dish.isReady ? "Готово" : "Черновик"),
                                    color: dish.status == "Inactive" ? Color.gray : (dish.isReady ? Theme.sage : Theme.amber)
                                )
                            }
                        }
                    } else {
                        NavigationLink {
                            DishDetailView(dish: dish)
                        } label: {
                            Card {
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack(alignment: .top) {
                                        Text(dish.name)
                                            .font(Theme.heading(16))
                                            .foregroundStyle(.primary)
                                        Spacer(minLength: Theme.Spacing.s)
                                        Pill(
                                            text: dish.status == "Inactive" ? "Архив" : (dish.isReady ? "Готово" : "Черновик"),
                                            color: dish.status == "Inactive" ? Color.gray : (dish.isReady ? Theme.sage : Theme.amber)
                                        )
                                    }
                                    HStack(spacing: Theme.Spacing.m) {
                                        if let portion = dish.defaultPortionGrams {
                                            Label(Fmt.grams(portion), systemImage: "scalemass")
                                        }
                                        if let time = dish.cookingTime, time > 0 {
                                            Label("\(time) мин", systemImage: "clock")
                                        }
                                        if dish.ingredientCount > 0 {
                                            Label("\(dish.ingredientCount)", systemImage: "list.bullet")
                                        }
                                        if let kcal = dish.caloriesPer100Grams {
                                            Label(Fmt.kcal(kcal), systemImage: "flame")
                                        }
                                    }
                                    .font(Theme.caption(11))
                                    .foregroundStyle(.secondary)
                                    .labelStyle(.titleAndIcon)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .sheet(isPresented: $showEditor) {
            DishEditor(dish: editingDish)
                .environmentObject(model)
                .appSheetStyle()
        }
        .refreshable { await model.loadAll() }
    }
}

// MARK: - Dish detail

struct DishDetailView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.colorScheme) private var scheme

    let dish: Dish

    @State private var showEditor = false
    @State private var showDeleteConfirm = false

    private var current: Dish { model.dishes.first { $0.id == dish.id } ?? dish }

    var body: some View {
        Page(title: current.name, subtitle: current.category) {
            HStack(spacing: Theme.Spacing.m) {
                StatTile(
                    value: current.status == "Inactive" ? "Архив" : (current.isReady ? "Готово" : "Черновик"),
                    label: "статус",
                    tint: current.status == "Inactive" ? Color.gray : (current.isReady ? Theme.sage : Theme.amber)
                )
                StatTile(value: Fmt.grams(current.defaultPortionGrams), label: "порция")
                StatTile(value: Fmt.kcal(current.caloriesPer100Grams), label: "на 100 г", tint: Theme.amber)
            }
            .padding(.vertical, Theme.Spacing.s)
            .padding(.horizontal, Theme.Spacing.m)
            .background(Theme.card(scheme), in: RoundedRectangle(cornerRadius: Theme.Radius.m, style: .continuous))

            if let description = current.description, !description.isEmpty {
                Card {
                    Text(description)
                        .font(Theme.body(14))
                        .foregroundStyle(.secondary)
                }
            }

            Card {
                VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                    Text("Пищевая ценность на 100 г")
                        .font(Theme.heading(15))
                    if current.caloriesPer100Grams != nil || current.proteinPer100Grams != nil || current.fatPer100Grams != nil || current.carbohydratesPer100Grams != nil {
                        HStack(spacing: Theme.Spacing.m) {
                            StatTile(value: Fmt.kcal(current.caloriesPer100Grams), label: "ккал", tint: Theme.amber)
                            StatTile(value: Fmt.grams(current.proteinPer100Grams), label: "белки", tint: Theme.sage)
                            StatTile(value: Fmt.grams(current.fatPer100Grams), label: "жиры", tint: Theme.terracotta)
                            StatTile(value: Fmt.grams(current.carbohydratesPer100Grams), label: "углеводы", tint: Theme.terracottaSoft)
                        }
                    } else {
                        Text("Нет данных")
                            .font(Theme.body(14))
                            .foregroundStyle(.secondary)
                    }
                }
            }

            if let ingredients = current.ingredients, !ingredients.isEmpty {
                SectionTitle("Ингредиенты · \(ingredients.count)")
                Card {
                    ForEach(ingredients) { ingredient in
                        HStack {
                            VStack(alignment: .leading, spacing: 1) {
                                Text(ingredient.name)
                                    .font(Theme.body(14))
                                if let category = ingredient.category, !category.isEmpty {
                                    Text(category)
                                        .font(Theme.caption(10))
                                        .foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            Text(Fmt.quantity(ingredient.quantity, unit: ingredient.unit))
                                .font(Theme.caption(12))
                                .foregroundStyle(.secondary)
                        }
                        if ingredient.id != ingredients.last?.id {
                            Divider().overlay(Theme.hairline(scheme))
                        }
                    }
                }
            }

            if let steps = current.steps, !steps.isEmpty {
                SectionTitle("Приготовление · \(steps.count) шагов")
                Card {
                    ForEach(steps) { step in
                        HStack(alignment: .top, spacing: Theme.Spacing.s) {
                            Text("\(step.stepNumber)")
                                .font(Theme.caption(11))
                                .foregroundStyle(.white)
                                .frame(width: 22, height: 22)
                                .background(Circle().fill(Theme.terracotta))
                            Text(step.instruction)
                                .font(Theme.body(14))
                        }
                        if step.id != steps.last?.id {
                            Divider().overlay(Theme.hairline(scheme))
                        }
                    }
                }
            }

            if let source = current.source, !source.isEmpty {
                Card {
                    IconRow(icon: "doc.text", tint: Theme.sage, title: "Источник", subtitle: source)
                }
            }

            HStack(spacing: Theme.Spacing.s) {
                Button {
                    showEditor = true
                } label: {
                    Label("Изменить", systemImage: "pencil")
                }
                .buttonStyle(SecondaryButtonStyle())

                if current.status == "Inactive" {
                    Button {
                        Task { await model.setDishStatus(current.id, status: "Ready") }
                    } label: {
                        Label("Восстановить", systemImage: "arrow.uturn.backward.circle")
                    }
                    .buttonStyle(SecondaryButtonStyle())
                } else {
                    Button {
                        Task { await model.setDishStatus(current.id, status: "Inactive") }
                    } label: {
                        Label("В архив", systemImage: "archivebox")
                    }
                    .buttonStyle(SecondaryButtonStyle())
                }
            }

            Button(role: .destructive) {
                showDeleteConfirm = true
            } label: {
                Label("Удалить блюдо", systemImage: "trash")
            }
            .buttonStyle(SecondaryButtonStyle())
            .confirmationDialog("Удалить «\(current.name)»?", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
                Button("Удалить", role: .destructive) {
                    Task { await model.deleteDish(current.id) }
                }
                Button("Отмена", role: .cancel) {}
            }
        }
        .sheet(isPresented: $showEditor) {
            DishEditor(dish: current)
                .environmentObject(model)
                .appSheetStyle()
        }
    }
}

// MARK: - Editor

struct DishEditor: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    let dish: Dish?

    @State private var name = ""
    @State private var categoryId = 0
    @State private var description = ""
    @State private var cookingTime = ""
    @State private var portionGrams = ""
    @State private var calories = ""
    @State private var protein = ""
    @State private var fat = ""
    @State private var carbs = ""
    @State private var ingredients: [DishIngredientWrite] = []
    @State private var steps: [String] = [""]
    @State private var newIngredient = ""
    @State private var newQuantity = "100"
    @State private var newUnit = "г"
    @State private var showOFF = false
    @State private var status = "NeedsCompletion"

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.m) {
                    Card {
                        VStack(spacing: Theme.Spacing.m) {
                            LabeledField(title: "Название", placeholder: "Например, гречка с грибами", text: $name)

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Категория").font(Theme.caption(12)).foregroundStyle(.secondary)
                                Picker("Категория", selection: $categoryId) {
                                    ForEach(model.categories) { category in
                                        Text(category.name).tag(category.id)
                                    }
                                }
                                .pickerStyle(.menu)
                                .tint(Theme.terracotta)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }

                            LabeledField(title: "Описание", placeholder: "Пара слов о блюде", text: $description)

                            HStack(spacing: Theme.Spacing.s) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Время, мин").font(Theme.caption(12)).foregroundStyle(.secondary)
                                    UnitField(placeholder: "30", text: $cookingTime, unit: "мин")
                                }
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Выход порции").font(Theme.caption(12)).foregroundStyle(.secondary)
                                    UnitField(placeholder: "250", text: $portionGrams, unit: "г")
                                }
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Статус").font(Theme.caption(12)).foregroundStyle(.secondary)
                                Picker("Статус", selection: $status) {
                                    Text("Черновик").tag("NeedsCompletion")
                                    Text("Готово").tag("Ready")
                                    Text("Архив").tag("Inactive")
                                }
                                .pickerStyle(.segmented)
                            }
                        }
                    }

                    Card {
                        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                            Text("КБЖУ на 100 г")
                                .font(Theme.heading(15))
                            HStack(spacing: Theme.Spacing.s) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("ккал").font(Theme.caption(11)).foregroundStyle(.secondary)
                                    UnitField(placeholder: "0", text: $calories, unit: "")
                                }
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Б").font(Theme.caption(11)).foregroundStyle(.secondary)
                                    UnitField(placeholder: "0", text: $protein, unit: "")
                                }
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Ж").font(Theme.caption(11)).foregroundStyle(.secondary)
                                    UnitField(placeholder: "0", text: $fat, unit: "")
                                }
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("У").font(Theme.caption(11)).foregroundStyle(.secondary)
                                    UnitField(placeholder: "0", text: $carbs, unit: "")
                                }
                            }
                            Text("Оставьте пустым, если данных нет — тогда блюдо не попадёт в расчёт КБЖУ.")
                                .font(Theme.caption(11))
                                .foregroundStyle(.secondary)
                        }
                    }

                    Card {
                        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                            HStack {
                                Text("Ингредиенты").font(Theme.heading(15))
                                Spacer()
                                Button {
                                    showOFF = true
                                } label: {
                                    Label("Из Open Food Facts", systemImage: "barcode.viewfinder")
                                        .font(Theme.caption(12))
                                }
                                .foregroundStyle(Theme.terracotta)
                            }

                            ForEach(Array(ingredients.enumerated()), id: \.offset) { index, ingredient in
                                HStack {
                                    Text(ingredient.name).font(Theme.body(14))
                                    Spacer()
                                    Text(Fmt.quantity(ingredient.quantity, unit: ingredient.unit))
                                        .font(Theme.caption(12))
                                        .foregroundStyle(.secondary)
                                    Button {
                                        ingredients.remove(at: index)
                                    } label: {
                                        Image(systemName: "minus.circle.fill")
                                            .foregroundStyle(Theme.danger.opacity(0.7))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }

                            HStack(spacing: Theme.Spacing.s) {
                                TextField("Продукт", text: $newIngredient)
                                    .font(Theme.body(14))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 8)
                                    .background(RoundedRectangle(cornerRadius: Theme.Radius.s).fill(Theme.cardAlt(scheme)))
                                TextField("100", text: $newQuantity)
                                    .keyboardType(.decimalPad)
                                    .frame(width: 54)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 8)
                                    .background(RoundedRectangle(cornerRadius: Theme.Radius.s).fill(Theme.cardAlt(scheme)))
                                TextField("г", text: $newUnit)
                                    .frame(width: 40)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 8)
                                    .background(RoundedRectangle(cornerRadius: Theme.Radius.s).fill(Theme.cardAlt(scheme)))
                                Button {
                                    addIngredient()
                                } label: {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.system(size: 22))
                                        .foregroundStyle(Theme.terracotta)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    Card {
                        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                            Text("Приготовление").font(Theme.heading(15))
                            ForEach(Array(steps.enumerated()), id: \.offset) { index, _ in
                                HStack(alignment: .top, spacing: Theme.Spacing.s) {
                                    Text("\(index + 1)")
                                        .font(Theme.caption(11))
                                        .foregroundStyle(.white)
                                        .frame(width: 22, height: 22)
                                        .background(Circle().fill(Theme.terracotta))
                                    TextField("Шаг \(index + 1)", text: Binding(
                                        get: { steps[index] },
                                        set: { steps[index] = $0 }
                                    ), axis: .vertical)
                                    .font(Theme.body(14))
                                    .lineLimit(1...4)
                                }
                            }
                            Button {
                                steps.append("")
                            } label: {
                                Label("Добавить шаг", systemImage: "plus")
                                    .font(Theme.caption(12))
                            }
                            .foregroundStyle(Theme.terracotta)
                        }
                    }

                    Button {
                        save()
                    } label: {
                        Label(dish == nil ? "Создать блюдо" : "Сохранить", systemImage: "checkmark.circle.fill")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(name.trimmed.isEmpty || categoryId == 0)
                }
                .padding(Theme.Spacing.l)
            }
            .background(Theme.pageBackground(scheme).ignoresSafeArea())
            .navigationTitle(dish == nil ? "Новое блюдо" : "Редактирование")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Отмена") { dismiss() } }
            }
            .sheet(isPresented: $showOFF) {
                OpenFoodFactsSearchView { product in
                    if let product {
                        ingredients.append(DishIngredientWrite(
                            name: product.displayName,
                            quantity: 100,
                            unit: "г"
                        ))
                        if let nutriments = product.nutriments {
                            if let kcal = nutriments.energyKcal, calories.isEmpty {
                                calories = String(Int(kcal.rounded()))
                            }
                            if let p = nutriments.proteins, protein.isEmpty { protein = String(format: "%.1f", p) }
                            if let f = nutriments.fat, fat.isEmpty { fat = String(format: "%.1f", f) }
                            if let c = nutriments.carbohydrates, carbs.isEmpty { carbs = String(format: "%.1f", c) }
                        }
                    }
                    showOFF = false
                }
                .environmentObject(model)
                .appSheetStyle()
            }
            .onAppear(perform: load)
        }
    }

    private func addIngredient() {
        guard !newIngredient.trimmed.isEmpty else { return }
        let quantity = Fmt.parseDecimal(newQuantity) ?? 0
        guard quantity > 0 else {
            model.error = "Количество ингредиента должно быть положительным."
            return
        }
        ingredients.append(DishIngredientWrite(name: newIngredient.trimmed,
                                               quantity: quantity,
                                               unit: newUnit.trimmed.isEmpty ? "г" : newUnit.trimmed))
        newIngredient = ""
        newQuantity = "100"
    }

    private func load() {
        guard let dish else {
            categoryId = model.categories.first?.id ?? 0
            return
        }
        name = dish.name
        categoryId = dish.categoryId
        description = dish.description ?? ""
        cookingTime = dish.cookingTime.map(String.init) ?? ""
        portionGrams = dish.defaultPortionGrams.map { Fmt.quantity($0) } ?? ""
        calories = dish.caloriesPer100Grams.map { Fmt.quantity($0) } ?? ""
        protein = dish.proteinPer100Grams.map { Fmt.quantity($0) } ?? ""
        fat = dish.fatPer100Grams.map { Fmt.quantity($0) } ?? ""
        carbs = dish.carbohydratesPer100Grams.map { Fmt.quantity($0) } ?? ""
        ingredients = (dish.ingredients ?? []).map {
            DishIngredientWrite(name: $0.name, quantity: $0.quantity, unit: $0.unit)
        }
        steps = (dish.steps ?? []).map(\.instruction)
        if steps.isEmpty { steps = [""] }
        status = dish.status ?? "NeedsCompletion"
    }

    private func save() {
        let cleanedSteps = steps.map(\.trimmed).filter { !$0.isEmpty }
        let input = DishWrite(
            name: name.trimmed,
            categoryId: categoryId,
            description: description.trimmed.isEmpty ? nil : description.trimmed,
            cookingTime: Int(cookingTime.trimmed),
            defaultPortionGrams: Fmt.parseDecimal(portionGrams),
            source: dish?.source,
            ingredients: ingredients,
            steps: cleanedSteps,
            status: status,
            caloriesPer100Grams: Fmt.parseDecimal(calories),
            proteinPer100Grams: Fmt.parseDecimal(protein),
            fatPer100Grams: Fmt.parseDecimal(fat),
            carbohydratesPer100Grams: Fmt.parseDecimal(carbs)
        )
        Task {
            await model.saveDish(input, id: dish?.id)
            dismiss()
        }
    }
}

// MARK: - Open Food Facts

struct OpenFoodFactsSearchView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    /// Called with the picked product (nil when cancelled).
    let onPick: (OpenFoodFactsProduct?) -> Void

    @State private var query = ""
    @State private var results: [OpenFoodFactsProduct] = []
    @State private var isSearching = false
    @State private var message: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: Theme.Spacing.m) {
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                    TextField("Название или штрихкод", text: $query)
                        .font(Theme.body(15))
                        .autocorrectionDisabled()
                        .onSubmit { Task { await search() } }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(Theme.cardAlt(scheme), in: RoundedRectangle(cornerRadius: Theme.Radius.s))
                .padding(.horizontal, Theme.Spacing.l)

                Button {
                    Task { await search() }
                } label: {
                    Label("Искать в Open Food Facts", systemImage: "barcode.viewfinder")
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal, Theme.Spacing.l)
                .disabled(query.trimmed.isEmpty || isSearching)

                if isSearching {
                    ProgressView().padding()
                }

                if let message {
                    Text(message)
                        .font(Theme.caption(12))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, Theme.Spacing.l)
                }

                List(results) { product in
                    Button {
                        onPick(product)
                    } label: {
                        HStack(alignment: .top, spacing: Theme.Spacing.s) {
                            AsyncImage(url: product.imageUrl.flatMap(URL.init(string:))) { image in
                                image.resizable().scaledToFill()
                            } placeholder: {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.primary.opacity(0.06))
                                    .overlay(Image(systemName: "photo").foregroundStyle(.tertiary))
                            }
                            .frame(width: 48, height: 48)
                            .clipShape(RoundedRectangle(cornerRadius: 8))

                            VStack(alignment: .leading, spacing: 2) {
                                Text(product.displayName)
                                    .font(Theme.body(15))
                                    .foregroundStyle(.primary)
                                    .lineLimit(2)
                                if let brands = product.brands, !brands.isEmpty {
                                    Text(brands)
                                        .font(Theme.caption(11))
                                        .foregroundStyle(.secondary)
                                }
                                if let nutriments = product.nutriments, let kcal = nutriments.energyKcal {
                                    Text("\(Int(kcal.rounded())) ккал · Б \(nutriments.proteins ?? 0) · Ж \(nutriments.fat ?? 0) · У \(nutriments.carbohydrates ?? 0)")
                                        .font(Theme.caption(10))
                                        .foregroundStyle(Theme.amber)
                                }
                            }
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .background(Theme.pageBackground(scheme).ignoresSafeArea())
            .navigationTitle("Open Food Facts")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { onPick(nil) }
                }
            }
        }
    }

    private func search() async {
        let text = query.trimmed
        guard !text.isEmpty else { return }
        isSearching = true
        message = nil
        defer { isSearching = false }
        do {
            results = try await OpenFoodFactsService.search(text)
            if results.isEmpty {
                message = "Ничего не нашлось. Попробуйте другой запрос."
            }
        } catch {
            // A network failure is reported as-is instead of looking like "no results".
            message = error.localizedDescription
        }
    }
}

enum OpenFoodFactsService {
    struct Response: Codable {
        let products: [OpenFoodFactsProduct]?
    }

    static func search(_ query: String) async throws -> [OpenFoodFactsProduct] {
        var components = URLComponents(string: "https://world.openfoodfacts.org/cgi/search.pl")!
        components.queryItems = [
            URLQueryItem(name: "search_terms", value: query),
            URLQueryItem(name: "search_simple", value: "1"),
            URLQueryItem(name: "action", value: "process"),
            URLQueryItem(name: "json", value: "1"),
            URLQueryItem(name: "page_size", value: "20"),
            URLQueryItem(name: "fields", value: "code,product_name,brands,image_front_url,categories,ingredients_text,nutriments")
        ]
        guard let url = components.url else {
            throw HTTPFailure(status: 0, message: "Некорректный запрос к Open Food Facts.")
        }
        var request = URLRequest(url: url)
        request.timeoutInterval = 25
        request.setValue("FamilyRecipes/1.0 (iOS)", forHTTPHeaderField: "User-Agent")
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw HTTPFailure(status: (response as? HTTPURLResponse)?.statusCode ?? 0,
                              message: "Open Food Facts недоступен. Проверьте соединение и повторите.")
        }
        let decoded = try JSONDecoder().decode(Response.self, from: data)
        return (decoded.products ?? []).filter {
            !($0.productName?.trimmed.isEmpty ?? true)
        }
    }
}
