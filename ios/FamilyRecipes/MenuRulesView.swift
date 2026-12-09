import SwiftUI

// MARK: - Rules

struct MenuRulesView: View {
    @EnvironmentObject private var model: AppModel

    @State private var drafts: [Int: RuleDraft] = [:]

    struct RuleDraft {
        var duration: Int
        var monthly: Int
        var active: Bool
    }

    var body: some View {
        Page(title: "Правила меню", subtitle: "Как часто блюда повторяются и на сколько готовятся") {
            Text("Длительность — на сколько дней хватает одной партии. Лимит — сколько раз блюдо появляется за месяц.")
                .font(Theme.caption(12))
                .foregroundStyle(.secondary)

            ForEach(model.rules) { rule in
                let draft = drafts[rule.mealTypeId] ?? RuleDraft(
                    duration: rule.preparationDurationDays,
                    monthly: rule.maxMonthlyOccurrences,
                    active: rule.isActive
                )

                Card {
                    VStack(alignment: .leading, spacing: Theme.Spacing.s) {
                        HStack {
                            Text(rule.name)
                                .font(Theme.heading(16))
                            Spacer()
                            if rule.isHouseholdOverride {
                                Pill(text: "своё правило", color: Theme.sage)
                            }
                            Toggle("", isOn: Binding(
                                get: { drafts[rule.mealTypeId]?.active ?? rule.isActive },
                                set: { value in
                                    var next = drafts[rule.mealTypeId] ?? draft
                                    next.active = value
                                    drafts[rule.mealTypeId] = next
                                }
                            ))
                            .labelsHidden()
                            .tint(Theme.terracotta)
                        }

                        Stepper {
                            Text("Готовим на \(draft.duration) дн.")
                                .font(Theme.body(14))
                        } onIncrement: {
                            var next = draft
                            next.duration = min(31, next.duration + 1)
                            drafts[rule.mealTypeId] = next
                        } onDecrement: {
                            var next = draft
                            next.duration = max(1, next.duration - 1)
                            drafts[rule.mealTypeId] = next
                        }

                        Stepper {
                            Text("Не чаще \(draft.monthly) раз в месяц")
                                .font(Theme.body(14))
                        } onIncrement: {
                            var next = draft
                            next.monthly = min(31, next.monthly + 1)
                            drafts[rule.mealTypeId] = next
                        } onDecrement: {
                            var next = draft
                            next.monthly = max(1, next.monthly - 1)
                            drafts[rule.mealTypeId] = next
                        }

                        Button("Сохранить правило") {
                            Task {
                                await model.updateRule(
                                    rule,
                                    duration: draft.duration,
                                    monthly: draft.monthly,
                                    active: draft.active
                                )
                                drafts[rule.mealTypeId] = nil
                            }
                        }
                        .buttonStyle(SecondaryButtonStyle())
                    }
                }
            }
        }
        .task { await model.loadAll() }
    }
}
