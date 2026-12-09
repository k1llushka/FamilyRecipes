import SwiftUI
import UIKit

// MARK: - Shopping tab

struct ShoppingView: View {
    @EnvironmentObject private var model: AppModel

    @State private var selectedPlanId: Int?
    @State private var listName = ""

    var body: some View {
        Page(title: "Покупки", subtitle: "Списки считаются из меню и остатков в кладовой") {
            // Build a list from a saved plan
            Card {
                VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                    Text("Новый список из плана")
                        .font(Theme.heading(16))

                    if model.plans.isEmpty {
                        Text("Сначала сохраните план меню на вкладке «Меню».")
                            .font(Theme.caption(12))
                            .foregroundStyle(.secondary)
                    } else {
                        Picker("План", selection: Binding(
                            get: { selectedPlanId ?? model.plans.first?.id ?? 0 },
                            set: { selectedPlanId = $0 }
                        )) {
                            ForEach(model.plans) { plan in
                                Text("\(plan.name) · \(Fmt.shortRange(plan.startDate, plan.endDate))").tag(plan.id)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(Theme.terracotta)

                        LabeledField(title: "Название списка", placeholder: "Покупки на неделю", text: $listName)

                        Button {
                            guard let plan = model.plans.first(where: { $0.id == (selectedPlanId ?? model.plans.first?.id ?? 0) }) else { return }
                            Task {
                                await model.createShoppingList(name: listName, plan: plan)
                                listName = ""
                            }
                        } label: {
                            Label("Рассчитать продукты", systemImage: "cart.badge.plus")
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        .disabled(model.isLoading)
                    }
                }
            }

            SectionTitle("Мои списки")
            if model.lists.isEmpty {
                Card {
                    EmptyStateView(icon: "cart", title: "Списков нет",
                                   message: "Сформируйте список из сохранённого меню — продукты и цены подтянутся автоматически.")
                }
            } else {
                ForEach(model.lists) { list in
                    NavigationLink {
                        ShoppingListView(listId: list.id)
                    } label: {
                        Card {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(list.name)
                                        .font(Theme.heading(16))
                                        .foregroundStyle(.primary)
                                    Spacer()
                                    Pill(text: list.status == "Completed" ? "Готово" : "В работе",
                                         color: list.status == "Completed" ? Theme.sage : Theme.terracotta)
                                }
                                Text(Fmt.range(list.startDate, list.endDate))
                                    .font(Theme.caption(12))
                                    .foregroundStyle(.secondary)

                                HStack(spacing: Theme.Spacing.m) {
                                    Text("Купить: \(list.itemsToBuy)")
                                        .font(Theme.caption(12))
                                        .foregroundStyle(Theme.terracotta)
                                    Text("Куплено: \(list.purchasedCount)")
                                        .font(Theme.caption(12))
                                        .foregroundStyle(Theme.sage)
                                    if let total = list.totalEstimatedCost {
                                        Spacer()
                                        Text(Fmt.rubles(total))
                                            .font(Theme.caption(12))
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .refreshable { await model.loadAll() }
    }
}

// MARK: - One list

struct ShoppingListView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.colorScheme) private var scheme

    let listId: Int

    @State private var showManualSheet = false
    @State private var editingItem: PlanningListItem?
    @State private var showCopied = false
    @State private var copiedText = ""

    private var list: PlanningList? { model.lists.first { $0.id == listId } }

    private var grouped: [(category: String, items: [PlanningListItem])] {
        let items = list?.items ?? []
        return Dictionary(grouping: items) { $0.category ?? "Без категории" }
            .map { (category: $0.key, items: $0.value.sorted { $0.name < $1.name }) }
            .sorted { lhs, rhs in
                if lhs.category == "Без категории" { return false }
                if rhs.category == "Без категории" { return true }
                return lhs.category < rhs.category
            }
    }

    var body: some View {
        Page(title: list?.name ?? "Список покупок",
             subtitle: list.map { Fmt.range($0.startDate, $0.endDate) }) {
            if let list {
                HStack(spacing: Theme.Spacing.m) {
                    StatTile(value: "\(list.itemsToBuy)", label: "осталось купить")
                    StatTile(value: "\(list.purchasedCount)", label: "куплено", tint: Theme.sage)
                    StatTile(value: list.totalEstimatedCost.map { Fmt.rubles($0) } ?? "—",
                             label: "оценка", tint: Theme.amber)
                }
                .padding(.vertical, Theme.Spacing.s)
                .padding(.horizontal, Theme.Spacing.m)
                .background(Theme.card(scheme), in: RoundedRectangle(cornerRadius: Theme.Radius.m, style: .continuous))

                HStack(spacing: Theme.Spacing.s) {
                    Button {
                        Task { await model.recalculate(listId: listId) }
                    } label: {
                        Label("Пересчитать", systemImage: "arrow.clockwise")
                    }
                    .buttonStyle(SecondaryButtonStyle())

                    Button {
                        Task {
                            if let text = await model.copyText(listId: listId) {
                                copiedText = text
                                showCopied = true
                            }
                        }
                    } label: {
                        Label("Текст", systemImage: "doc.on.doc")
                    }
                    .buttonStyle(SecondaryButtonStyle())

                    Button {
                        showManualSheet = true
                    } label: {
                        Label("Добавить", systemImage: "plus")
                    }
                    .buttonStyle(SecondaryButtonStyle())
                }

                if grouped.isEmpty {
                    Card {
                        EmptyStateView(icon: "basket", title: "Список пуст",
                                       message: "Пересчитайте список или добавьте позиции вручную.")
                    }
                }

                ForEach(grouped, id: \.category) { group in
                    SectionTitle(group.category)
                    Card {
                        ForEach(group.items) { item in
                            itemRow(item)
                            if item.id != group.items.last?.id {
                                Divider().overlay(Theme.hairline(scheme))
                            }
                        }
                    }
                }

                Button(role: .destructive) {
                    Task { await model.deleteList(listId) }
                } label: {
                    Label("Удалить список", systemImage: "trash")
                }
                .buttonStyle(SecondaryButtonStyle())
            } else {
                Card { ProgressView().frame(maxWidth: .infinity).padding() }
            }
        }
        .sheet(isPresented: $showManualSheet) {
            ManualItemSheet(listId: listId)
                .environmentObject(model)
                .presentationDetents([.medium])
        }
        .sheet(item: $editingItem) { item in
            ItemEditorSheet(listId: listId, item: item)
                .environmentObject(model)
                .presentationDetents([.medium])
        }
        .sheet(isPresented: $showCopied) {
            ShareTextView(text: copiedText)
        }
    }

    @ViewBuilder
    private func itemRow(_ item: PlanningListItem) -> some View {
        HStack(alignment: .top, spacing: Theme.Spacing.s) {
            Button {
                Task {
                    await model.updateItem(
                        item,
                        available: item.availableQuantity,
                        purchased: !item.isPurchased,
                        price: item.actualPrice,
                        note: item.note
                    )
                }
            } label: {
                Image(systemName: item.isPurchased ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20, weight: .regular))
                    .foregroundStyle(item.isPurchased ? Theme.sage : Color.secondary.opacity(0.5))
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 3) {
                Text(item.name)
                    .font(Theme.body(15))
                    .strikethrough(item.isPurchased, color: .secondary)
                    .foregroundStyle(item.isPurchased ? Color.secondary : Color.primary)
                HStack(spacing: 6) {
                    Text("нужно \(Fmt.quantity(item.requiredQuantity, unit: item.unit))")
                        .font(Theme.caption(11))
                        .foregroundStyle(.secondary)
                    if item.availableQuantity > 0 {
                        Text("· есть \(Fmt.quantity(item.availableQuantity, unit: item.unit))")
                            .font(Theme.caption(11))
                            .foregroundStyle(Theme.sage)
                    }
                    if item.purchaseQuantity > 0 {
                        Text("· купить \(Fmt.quantity(item.purchaseQuantity, unit: item.unit))")
                            .font(Theme.caption(11))
                            .foregroundStyle(Theme.terracotta)
                    }
                }
                if let note = item.note, !note.isEmpty {
                    Text(note)
                        .font(Theme.caption(11))
                        .foregroundStyle(Theme.amber)
                }
            }

            Spacer(minLength: 0)

            VStack(alignment: .trailing, spacing: 4) {
                if let actual = item.actualPrice {
                    Text(Fmt.rubles(actual))
                        .font(Theme.caption(12))
                        .foregroundStyle(Theme.sage)
                } else if let estimated = item.estimatedPrice {
                    Text(Fmt.rubles(estimated))
                        .font(Theme.caption(12))
                        .foregroundStyle(.secondary)
                }
                if item.isManual == true {
                    Pill(text: "вручную", color: Theme.amber)
                }
            }

            Button {
                editingItem = item
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Theme.terracotta)
                    .frame(width: 30, height: 30)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Sheets

struct ManualItemSheet: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss

    let listId: Int

    @State private var name = ""
    @State private var quantity = "1"
    @State private var unit = "шт"

    var body: some View {
        NavigationStack {
            VStack(spacing: Theme.Spacing.m) {
                LabeledField(title: "Продукт", placeholder: "Например, молоко", text: $name)
                HStack(spacing: Theme.Spacing.s) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Количество").font(Theme.caption(12)).foregroundStyle(.secondary)
                        UnitField(placeholder: "1", text: $quantity, unit: unit)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Единица").font(Theme.caption(12)).foregroundStyle(.secondary)
                        TextField("шт", text: $unit)
                            .font(Theme.body(15))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(RoundedRectangle(cornerRadius: Theme.Radius.s).fill(Color.primary.opacity(0.05)))
                    }
                    .frame(width: 110)
                }

                Button("Добавить в список") {
                    guard let value = Fmt.parseDecimal(quantity), value > 0 else {
                        model.error = "Введите положительное количество."
                        return
                    }
                    Task {
                        await model.addManualItem(listId: listId, name: name, quantity: value, unit: unit)
                        dismiss()
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(name.trimmed.isEmpty)

                Spacer()
            }
            .padding(Theme.Spacing.l)
            .navigationTitle("Своя позиция")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Отмена") { dismiss() } }
            }
        }
    }
}

struct ItemEditorSheet: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss

    let listId: Int
    let item: PlanningListItem

    @State private var available = ""
    @State private var price = ""
    @State private var note = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: Theme.Spacing.m) {
                HStack {
                    Text(item.name).font(Theme.heading(17))
                    Spacer()
                    Pill(text: Fmt.quantity(item.requiredQuantity, unit: item.unit), color: Theme.terracotta)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Есть в наличии").font(Theme.caption(12)).foregroundStyle(.secondary)
                    UnitField(placeholder: "0", text: $available, unit: item.unit)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Фактическая цена").font(Theme.caption(12)).foregroundStyle(.secondary)
                    UnitField(placeholder: "—", text: $price, unit: "₽")
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Комментарий").font(Theme.caption(12)).foregroundStyle(.secondary)
                    TextField("Например, безлактозное", text: $note, axis: .vertical)
                        .font(Theme.body(15))
                        .lineLimit(1...3)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(RoundedRectangle(cornerRadius: Theme.Radius.s).fill(Color.primary.opacity(0.05)))
                }

                Button("Сохранить") {
                    let availableValue = Fmt.parseDecimal(available) ?? item.availableQuantity
                    Task {
                        await model.updateItem(
                            item,
                            available: availableValue,
                            purchased: item.isPurchased,
                            price: Fmt.parseDecimal(price),
                            note: note
                        )
                        dismiss()
                    }
                }
                .buttonStyle(PrimaryButtonStyle())

                Button(role: .destructive) {
                    Task {
                        await model.deleteItem(item.id)
                        dismiss()
                    }
                } label: {
                    Label("Удалить позицию", systemImage: "trash")
                }
                .buttonStyle(SecondaryButtonStyle())

                Spacer()
            }
            .padding(Theme.Spacing.l)
            .navigationTitle("Позиция списка")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Закрыть") { dismiss() } }
            }
            .onAppear {
                available = Fmt.quantity(item.availableQuantity)
                price = item.actualPrice.map { Fmt.quantity($0) } ?? ""
                note = item.note ?? ""
            }
        }
    }
}

/// Shows the plain-text shopping list so it can be copied or shared.
struct ShareTextView: View {
    @Environment(\.dismiss) private var dismiss
    let text: String

    var body: some View {
        NavigationStack {
            ScrollView {
                Text(text)
                    .font(.system(.body, design: .monospaced))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Theme.Spacing.l)
            }
            .navigationTitle("Список покупок")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Закрыть") { dismiss() } }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        UIPasteboard.general.string = text
                    } label: {
                        Label("Копировать", systemImage: "doc.on.doc")
                    }
                }
            }
        }
    }
}
