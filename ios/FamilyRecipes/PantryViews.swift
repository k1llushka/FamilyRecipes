import SwiftUI

// MARK: - Pantry tab

struct PantryView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.colorScheme) private var scheme

    @State private var query = ""
    @State private var categoryFilter: String?
    @State private var showAdd = false
    @State private var editing: PantryItem?

    private var categories: [String] {
        Array(Set(model.pantry.compactMap(\.category))).sorted()
    }

    private var filtered: [PantryItem] {
        model.pantry.filter { item in
            if let categoryFilter, item.category != categoryFilter { return false }
            if !query.trimmed.isEmpty {
                return item.name.lowercased().contains(query.trimmed.lowercased())
            }
            return true
        }
    }

    private var grouped: [(category: String, items: [PantryItem])] {
        Dictionary(grouping: filtered) { $0.category ?? "Без категории" }
            .map { (category: $0.key, items: $0.value.sorted { $0.name < $1.name }) }
            .sorted { lhs, rhs in
                if lhs.category == "Без категории" { return false }
                if rhs.category == "Без категории" { return true }
                return lhs.category < rhs.category
            }
    }

    var body: some View {
        Page(title: "Кладовая", subtitle: "Что уже есть дома — это вычитается из покупок") {
            HStack(spacing: Theme.Spacing.m) {
                StatTile(value: "\(model.pantry.count)", label: "позиций")
                StatTile(value: "\(categories.count)", label: "категорий", tint: Theme.sage)
                StatTile(value: "\(model.pantry.filter { isExpiringSoon($0) }.count)", label: "скоро истекает", tint: Theme.amber)
            }
            .padding(.vertical, Theme.Spacing.s)
            .padding(.horizontal, Theme.Spacing.m)
            .background(Theme.card(scheme), in: RoundedRectangle(cornerRadius: Theme.Radius.m, style: .continuous))

            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Найти продукт", text: $query)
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

            if !categories.isEmpty {
                FilterChips(items: categories, label: { $0 }, selection: $categoryFilter)
            }

            Button {
                showAdd = true
            } label: {
                Label("Добавить продукт", systemImage: "plus.circle.fill")
            }
            .buttonStyle(PrimaryButtonStyle())

            if grouped.isEmpty {
                Card {
                    EmptyStateView(icon: "shippingbox",
                                   title: model.pantry.isEmpty ? "Кладовая пуста" : "Ничего не найдено",
                                   message: model.pantry.isEmpty
                                        ? "Добавьте продукты, которые уже есть дома: они уменьшат список покупок."
                                        : "Измените фильтр или поисковый запрос.")
                }
            }

            ForEach(grouped, id: \.category) { group in
                SectionTitle(group.category)
                Card {
                    ForEach(group.items) { item in
                        HStack(spacing: Theme.Spacing.s) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.name)
                                    .font(Theme.body(15))
                                HStack(spacing: 6) {
                                    Text(Fmt.quantity(item.quantity, unit: item.unit))
                                        .font(Theme.caption(12))
                                        .foregroundStyle(Theme.terracotta)
                                    if let expiration = item.expirationDate {
                                        Text("· до \(Fmt.date(expiration))")
                                            .font(Theme.caption(11))
                                            .foregroundStyle(isExpiringSoon(item) ? Theme.amber : .secondary)
                                    }
                                }
                            }
                            Spacer()
                            Button {
                                editing = item
                            } label: {
                                Image(systemName: "slider.horizontal.3")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(Theme.terracotta)
                                    .frame(width: 30, height: 30)
                            }
                            .buttonStyle(.plain)
                            Button {
                                Task { await model.deletePantry(id: item.id) }
                            } label: {
                                Image(systemName: "trash")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(Theme.danger.opacity(0.8))
                                    .frame(width: 30, height: 30)
                            }
                            .buttonStyle(.plain)
                        }
                        if item.id != group.items.last?.id {
                            Divider().overlay(Theme.hairline(scheme))
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showAdd) {
            PantryEditor(item: nil)
                .environmentObject(model)
                .appSheetStyle()
                .presentationDetents([.medium, .large])
        }
        .sheet(item: $editing) { item in
            PantryEditor(item: item)
                .environmentObject(model)
                .appSheetStyle()
                .presentationDetents([.medium, .large])
        }
        .refreshable { await model.loadAll() }
    }

    private func isExpiringSoon(_ item: PantryItem) -> Bool {
        guard let raw = item.expirationDate, let date = Date.fromApi(raw) else { return false }
        let days = Calendar.current.dateComponents([.day], from: Date(), to: date).day ?? 99
        return days <= 3
    }
}

// MARK: - Editor

struct PantryEditor: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    let item: PantryItem?

    @State private var ingredientId: Int?
    @State private var ingredientQuery = ""
    @State private var quantity = ""
    @State private var unit = "г"
    @State private var hasExpiration = false
    @State private var expiration = Date()

    private var suggestions: [CatalogIngredient] {
        let needle = ingredientQuery.trimmed.lowercased()
        guard !needle.isEmpty else { return Array(model.catalog.prefix(8)) }
        return model.catalog.filter { $0.name.lowercased().contains(needle) }.prefix(8).map { $0 }
    }

    private var selectedIngredient: CatalogIngredient? {
        model.catalog.first { $0.id == ingredientId }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.m) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                        LabeledField(title: "Продукт", placeholder: "Начните вводить название", text: $ingredientQuery)

                        if selectedIngredient == nil {
                            VStack(spacing: 0) {
                                ForEach(suggestions) { ingredient in
                                    Button {
                                        ingredientId = ingredient.id
                                        ingredientQuery = ingredient.name
                                        unit = ingredient.defaultUnit
                                    } label: {
                                        HStack {
                                            Text(ingredient.name)
                                                .font(Theme.body(14))
                                                .foregroundStyle(.primary)
                                            Spacer()
                                            if let category = ingredient.category {
                                                Text(category)
                                                    .font(Theme.caption(10))
                                                    .foregroundStyle(.secondary)
                                            }
                                        }
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 9)
                                    }
                                    .buttonStyle(.plain)
                                    Divider().overlay(Theme.hairline(scheme))
                                }
                            }
                            .background(Theme.cardAlt(scheme), in: RoundedRectangle(cornerRadius: Theme.Radius.s))
                        } else if let selected = selectedIngredient {
                            HStack {
                                Pill(text: selected.name, color: Theme.sage, filled: true)
                                Spacer()
                                Button("Сменить") {
                                    ingredientId = nil
                                    ingredientQuery = ""
                                }
                                .font(Theme.caption(12))
                                .foregroundStyle(Theme.terracotta)
                            }
                        }
                    }

                    HStack(spacing: Theme.Spacing.s) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Количество").font(Theme.caption(12)).foregroundStyle(.secondary)
                            UnitField(placeholder: "1", text: $quantity, unit: unit)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Единица").font(Theme.caption(12)).foregroundStyle(.secondary)
                            TextField("г", text: $unit)
                                .font(Theme.body(15))
                                .foregroundStyle(.primary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .background(RoundedRectangle(cornerRadius: Theme.Radius.s).fill(Theme.cardAlt(scheme)))
                                .overlay(RoundedRectangle(cornerRadius: Theme.Radius.s).stroke(Theme.hairline(scheme), lineWidth: 1))
                        }
                        .frame(width: 100)
                    }

                    Toggle(isOn: $hasExpiration) {
                        Text("Указать срок годности")
                            .font(Theme.body(14))
                    }
                    .tint(Theme.terracotta)

                    if hasExpiration {
                        DatePicker("Годен до", selection: $expiration, displayedComponents: .date)
                            .font(Theme.body(14))
                    }

                    Button(item == nil ? "Добавить в кладовую" : "Сохранить") {
                        guard let ingredientId else {
                            model.error = "Выберите продукт из подсказок."
                            return
                        }
                        guard let value = Fmt.parseDecimal(quantity), value > 0 else {
                            model.error = "Введите положительное количество."
                            return
                        }
                        let expirationValue = hasExpiration ? expiration.apiDate : nil
                        Task {
                            if let item {
                                await model.updatePantry(id: item.id, ingredientId: ingredientId,
                                                         quantity: value, unit: unit, expiration: expirationValue)
                            } else {
                                await model.addPantry(ingredientId: ingredientId,
                                                      quantity: value, unit: unit, expiration: expirationValue)
                            }
                            dismiss()
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(ingredientId == nil)
                }
                .padding(Theme.Spacing.l)
            }
            .background(Theme.pageBackground(scheme).ignoresSafeArea())
            .navigationTitle(item == nil ? "Новый продукт" : "Изменить продукт")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Отмена") { dismiss() } }
            }
            .onAppear {
                guard let item else { return }
                ingredientId = item.ingredientId
                ingredientQuery = item.name
                quantity = Fmt.quantity(item.quantity)
                unit = item.unit
                if let raw = item.expirationDate, let date = Date.fromApi(raw) {
                    hasExpiration = true
                    expiration = date
                }
            }
        }
    }
}
