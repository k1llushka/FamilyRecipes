import SwiftUI

// MARK: - Home

struct HomeView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.colorScheme) private var scheme

    private var today: String { Date().apiDate }
    private var todayEntries: [PlannedDish] {
        guard let plan = model.plans.first(where: { $0.startDate <= today && $0.endDate >= today }),
              let entries = plan.entries else { return [] }
        return entries.filter { $0.date == today }
    }
    private var nearestPlan: MenuPlanSummary? {
        model.plans.first { $0.endDate >= today } ?? model.plans.first
    }

    var body: some View {
        Page(title: greeting, subtitle: Fmt.date(today)) {
            HStack(spacing: Theme.Spacing.m) {
                StatTile(value: "\(model.activeMembers.count)", label: "в семье", tint: Theme.terracotta)
                StatTile(value: "\(model.readyDishes.count)", label: "готовых блюд", tint: Theme.sage)
                StatTile(value: "\(model.lists.reduce(0) { $0 + $1.itemsToBuy })", label: "к покупке", tint: Theme.amber)
            }
            .padding(.vertical, Theme.Spacing.s)
            .padding(.horizontal, Theme.Spacing.m)
            .background(Theme.card(scheme), in: RoundedRectangle(cornerRadius: Theme.Radius.m, style: .continuous))

            // Today's menu
            VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                SectionTitle("Сегодня на столе")

                if todayEntries.isEmpty {
                    Card {
                        EmptyStateView(
                            icon: "calendar.badge.plus",
                            title: "Меню на сегодня не составлено",
                            message: "Откройте вкладку «Меню», чтобы составить план на день или неделю."
                        )
                    }
                } else {
                    Card {
                        ForEach(todayEntries) { entry in
                            IconRow(
                                icon: mealIcon(entry.meal),
                                tint: mealTint(entry.meal),
                                title: entry.dish,
                                subtitle: "\(entry.meal) · \(Fmt.grams(entry.portionGramsPerPerson)) на человека"
                            ) {
                                if let kcal = entry.caloriesPer100Grams {
                                    Pill(text: Fmt.kcal(kcal * entry.portionGramsPerPerson / 100), color: Theme.amber)
                                }
                            }
                            if entry.id != todayEntries.last?.id {
                                Divider().overlay(Theme.hairline(scheme))
                            }
                        }
                    }
                }
            }

            // Nearest plan
            if let plan = nearestPlan {
                VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                    SectionTitle("Ближайший план")
                    NavigationLink {
                        MenuPlanDetailView(planId: plan.id)
                    } label: {
                        Card {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(plan.name)
                                        .font(Theme.heading(16))
                                        .foregroundStyle(.primary)
                                    Text(Fmt.range(plan.startDate, plan.endDate))
                                        .font(Theme.caption(12))
                                        .foregroundStyle(.secondary)
                                    Text("\(plan.entryCount ?? plan.entries?.count ?? 0) приёмов пищи")
                                        .font(Theme.caption(12))
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(.tertiary)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }

            // Quick actions
            VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                SectionTitle("Быстрые действия")
                Card {
                    NavigationLink {
                        FamilyView()
                    } label: {
                        IconRow(icon: "person.2.fill", title: "Состав семьи",
                                subtitle: "\(model.activeMembers.count) активных участников") {
                            Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(.tertiary)
                        }
                    }
                    .buttonStyle(.plain)
                    Divider().overlay(Theme.hairline(scheme))
                    NavigationLink {
                        DishesView()
                    } label: {
                        IconRow(icon: "book.closed.fill", title: "Каталог блюд",
                                subtitle: "\(model.dishes.count) блюд, \(model.readyDishes.count) готовы") {
                            Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(.tertiary)
                        }
                    }
                    .buttonStyle(.plain)
                    Divider().overlay(Theme.hairline(scheme))
                    NavigationLink {
                        SettingsView()
                    } label: {
                        IconRow(icon: "gearshape.fill", title: "Настройки",
                                subtitle: model.isOwner ? "Владелец семьи" : "Участник") {
                            Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(.tertiary)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }

            if let budget = model.budget?.monthlyBudget {
                VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                    SectionTitle("Бюджет")
                    Card {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(Fmt.rubles(budget))
                                    .font(Theme.number(22))
                                    .foregroundStyle(Theme.terracotta)
                                Text("месячный лимит")
                                    .font(Theme.caption(12))
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            NavigationLink {
                                BudgetView()
                            } label: {
                                Pill(text: "Подробнее", color: Theme.terracotta)
                            }
                        }
                    }
                }
            }
        }
        .refreshable { await model.loadAll() }
        .navigationBarTitleDisplayMode(.inline)
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        let name = model.displayName.split(separator: " ").first.map(String.init) ?? ""
        let greeting: String
        switch hour {
        case 5..<12: greeting = "Доброе утро"
        case 12..<18: greeting = "Добрый день"
        case 18..<23: greeting = "Добрый вечер"
        default: greeting = "Доброй ночи"
        }
        return name.isEmpty ? greeting : "\(greeting), \(name)"
    }

    private func mealIcon(_ meal: String) -> String {
        switch meal.lowercased() {
        case let m where m.contains("завтрак"): return "sunrise.fill"
        case let m where m.contains("обед"): return "sun.max.fill"
        case let m where m.contains("ужин"): return "moon.stars.fill"
        default: return "fork.knife"
        }
    }

    private func mealTint(_ meal: String) -> Color {
        switch meal.lowercased() {
        case let m where m.contains("завтрак"): return Theme.amber
        case let m where m.contains("обед"): return Theme.terracotta
        default: return Theme.sage
        }
    }
}

// MARK: - Family

struct FamilyView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.colorScheme) private var scheme

    @State private var editing: FamilyMember?
    @State private var showEditor = false

    var body: some View {
        Page(title: "Состав семьи", subtitle: "Порции задаются для каждого приёма пищи") {
            Card {
                HStack(spacing: Theme.Spacing.m) {
                    StatTile(value: "\(model.activeMembers.count)", label: "активных")
                    StatTile(value: "\(model.members.count - model.activeMembers.count)", label: "в архиве", tint: Theme.amber)
                }
            }

            SectionTitle("Участники", action: "Добавить") {
                editing = nil
                showEditor = true
            }

            if model.members.isEmpty {
                Card {
                    EmptyStateView(icon: "person.crop.circle.badge.plus",
                                   title: "Пока никого нет",
                                   message: "Добавьте участников, чтобы рассчитывать порции и меню.")
                }
            } else {
                ForEach(model.members) { member in
                    Card {
                        HStack(alignment: .top) {
                            Image(systemName: member.isActive ? "person.fill.checkmark" : "person.fill.xmark")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(member.isActive ? Theme.sage : Color.secondary)
                                .frame(width: 34, height: 34)
                                .background(Circle().fill((member.isActive ? Theme.sage : Color.secondary).opacity(0.12)))

                            VStack(alignment: .leading, spacing: 6) {
                                Text(member.name)
                                    .font(Theme.heading(16))
                                HStack(spacing: 6) {
                                    ForEach(["Breakfast", "Lunch", "Dinner"], id: \.self) { key in
                                        if let grams = member.grams(for: key) {
                                            Pill(text: "\(shortMeal(key)) \(Fmt.quantity(grams)) г",
                                                 color: key == "Breakfast" ? Theme.amber : (key == "Lunch" ? Theme.terracotta : Theme.sage))
                                        }
                                    }
                                }
                                if let overrides = member.dishPortions, !overrides.isEmpty {
                                    Text("Персональные порции: \(overrides.count)")
                                        .font(Theme.caption(11))
                                        .foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                        }

                        HStack(spacing: Theme.Spacing.s) {
                            Button(member.isActive ? "В архив" : "Активировать") {
                                Task { await model.setMemberActive(member.id, active: !member.isActive) }
                            }
                            .buttonStyle(SecondaryButtonStyle())

                            Button("Изменить") {
                                editing = member
                                showEditor = true
                            }
                            .buttonStyle(SecondaryButtonStyle())

                            Button(role: .destructive) {
                                Task { await model.deleteMember(member.id) }
                            } label: {
                                Image(systemName: "trash")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(Theme.danger)
                                    .frame(width: 44, height: 42)
                                    .background(
                                        RoundedRectangle(cornerRadius: Theme.Radius.s, style: .continuous)
                                            .stroke(Theme.danger.opacity(0.35), lineWidth: 1.2)
                                    )
                            }
                        }
                        .padding(.top, 2)
                    }
                }
            }

            NavigationLink {
                HouseholdMembersView()
            } label: {
                Card {
                    IconRow(icon: "person.3.fill", title: "Аккаунты семьи",
                            subtitle: "Приглашения и роли") {
                        Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(.tertiary)
                    }
                }
            }
            .buttonStyle(.plain)
        }
        .sheet(isPresented: $showEditor) {
            MemberEditor(member: editing)
                .environmentObject(model)
                .presentationDetents([.medium, .large])
        }
    }

    private func shortMeal(_ key: String) -> String {
        switch key {
        case "Breakfast": return "З"
        case "Lunch": return "О"
        default: return "У"
        }
    }
}

struct MemberEditor: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss

    let member: FamilyMember?

    @State private var name = ""
    @State private var breakfast = ""
    @State private var lunch = ""
    @State private var dinner = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.m) {
                    LabeledField(title: "Имя", placeholder: "Например, Аня", text: $name)
                    HStack(spacing: Theme.Spacing.s) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Завтрак").font(Theme.caption(12)).foregroundStyle(.secondary)
                            UnitField(placeholder: "250", text: $breakfast, unit: "г")
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Обед").font(Theme.caption(12)).foregroundStyle(.secondary)
                            UnitField(placeholder: "350", text: $lunch, unit: "г")
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Ужин").font(Theme.caption(12)).foregroundStyle(.secondary)
                            UnitField(placeholder: "300", text: $dinner, unit: "г")
                        }
                    }

                    Button(member == nil ? "Добавить участника" : "Сохранить изменения") {
                        let b = Fmt.parseDecimal(breakfast) ?? 0
                        let l = Fmt.parseDecimal(lunch) ?? 0
                        let d = Fmt.parseDecimal(dinner) ?? 0
                        guard b > 0, l > 0, d > 0 else {
                            model.error = "Укажите положительные порции для завтрака, обеда и ужина."
                            return
                        }
                        Task {
                            if let member {
                                await model.updateMember(id: member.id, name: name, breakfast: b, lunch: l, dinner: d)
                            } else {
                                await model.addMember(name: name, breakfast: b, lunch: l, dinner: d)
                            }
                            dismiss()
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.top, Theme.Spacing.s)
                }
                .padding(Theme.Spacing.l)
            }
            .background(Theme.pageBackground(.light).ignoresSafeArea())
            .navigationTitle(member == nil ? "Новый участник" : "Изменить участника")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
            }
            .onAppear {
                if let member {
                    name = member.name
                    breakfast = member.grams(for: "Breakfast").map { Fmt.quantity($0) } ?? ""
                    lunch = member.grams(for: "Lunch").map { Fmt.quantity($0) } ?? ""
                    dinner = member.grams(for: "Dinner").map { Fmt.quantity($0) } ?? ""
                }
            }
        }
    }
}

struct HouseholdMembersView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.colorScheme) private var scheme

    @State private var inviteEmail = ""
    @State private var joinCode = ""

    var body: some View {
        Page(title: "Аккаунты семьи", subtitle: "Кто имеет доступ к общему меню") {
            if model.isOwner {
                Card {
                    LabeledField(title: "Пригласить по email", placeholder: "member@example.com",
                                 text: $inviteEmail, keyboard: .emailAddress)
                    Button("Создать приглашение") {
                        Task {
                            await model.invite(email: inviteEmail)
                            inviteEmail = ""
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())

                    if let token = model.lastInviteToken {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Код приглашения")
                                .font(Theme.caption(12))
                                .foregroundStyle(.secondary)
                            Text(token)
                                .font(.system(.caption, design: .monospaced))
                                .textSelection(.enabled)
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Theme.cardAlt(scheme), in: RoundedRectangle(cornerRadius: Theme.Radius.s))
                            Text("Передайте код участнику: он введёт его в разделе «Присоединиться».")
                                .font(Theme.caption(11))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            SectionTitle("Участники")
            if model.householdMembers.isEmpty {
                Card {
                    EmptyStateView(icon: "person.2", title: "Список пуст",
                                   message: "Обновите экран, чтобы загрузить участников.")
                }
            } else {
                ForEach(model.householdMembers) { member in
                    Card {
                        IconRow(icon: member.role == "Owner" ? "crown.field" : "person.fill",
                                tint: member.role == "Owner" ? Theme.amber : Theme.sage,
                                title: member.displayName,
                                subtitle: member.email) {
                            Pill(text: member.role == "Owner" ? "Владелец" : "Участник",
                                 color: member.role == "Owner" ? Theme.amber : Theme.sage)
                        }
                    }
                }
            }

            Card {
                LabeledField(title: "Присоединиться к семье", placeholder: "Код приглашения",
                             text: $joinCode)
                Button("Принять приглашение") {
                    Task {
                        await model.acceptInvite(token: joinCode.trimmed)
                        joinCode = ""
                    }
                }
                .buttonStyle(SecondaryButtonStyle())
            }
        }
        .task { await model.loadHouseholdMembers() }
    }
}
