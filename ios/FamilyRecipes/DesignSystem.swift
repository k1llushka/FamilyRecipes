import SwiftUI
import UIKit

/// Central place for the FamilyRecipes look: terracotta accents on a warm cream canvas.
/// Every screen pulls colours, spacing and typography from here so the app stays consistent
/// and Light/Dark/System switching needs no per-screen work.
enum Theme {

    // MARK: Palette

    /// Warm cream used as the page background in light mode.
    static let cream = Color(red: 0.992, green: 0.973, blue: 0.953)
    /// Deep espresso used as the page background in dark mode.
    static let espresso = Color(red: 0.086, green: 0.071, blue: 0.063)

    /// Primary terracotta accent.
    static let terracotta = Color(red: 0.769, green: 0.325, blue: 0.180)
    static let terracottaSoft = Color(red: 0.906, green: 0.588, blue: 0.427)
    static let terracottaDeep = Color(red: 0.541, green: 0.204, blue: 0.098)

    /// Secondary sage accent used for "in stock" and success states.
    static let sage = Color(red: 0.353, green: 0.478, blue: 0.353)
    static let sageSoft = Color(red: 0.851, green: 0.898, blue: 0.831)

    static let amber = Color(red: 0.792, green: 0.573, blue: 0.208)
    static let danger = Color(red: 0.741, green: 0.239, blue: 0.239)

    /// Card surfaces: slightly lighter than the page in both schemes.
    static func card(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.129, green: 0.106, blue: 0.094)
            : Color.white
    }

    static func cardAlt(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.169, green: 0.141, blue: 0.125)
            : Color(red: 0.980, green: 0.961, blue: 0.941)
    }

    static func hairline(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color.white.opacity(0.10)
            : Color(red: 0.898, green: 0.867, blue: 0.835)
    }

    static func pageBackground(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? espresso : cream
    }

    // MARK: Metrics

    enum Spacing {
        static let xs: CGFloat = 4
        static let s: CGFloat = 8
        static let m: CGFloat = 14
        static let l: CGFloat = 20
        static let xl: CGFloat = 28
    }

    enum Radius {
        static let s: CGFloat = 10
        static let m: CGFloat = 16
        static let l: CGFloat = 22
    }

    // MARK: Typography

    static func title(_ size: CGFloat = 28) -> Font { .system(size: size, weight: .bold, design: .serif) }
    static func heading(_ size: CGFloat = 17) -> Font { .system(size: size, weight: .semibold, design: .rounded) }
    static func body(_ size: CGFloat = 15) -> Font { .system(size: size, weight: .regular, design: .rounded) }
    static func caption(_ size: CGFloat = 12) -> Font { .system(size: size, weight: .medium, design: .rounded) }
    static func number(_ size: CGFloat = 24) -> Font { .system(size: size, weight: .semibold, design: .rounded).monospacedDigit() }
}

// MARK: - Formatters

enum Fmt {
    private static let decimal: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.maximumFractionDigits = 2
        f.minimumFractionDigits = 0
        f.locale = Locale(identifier: "ru_RU")
        return f
    }()

    private static let money: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencySymbol = "₽"
        f.maximumFractionDigits = 2
        f.locale = Locale(identifier: "ru_RU")
        return f
    }()

    static func quantity(_ value: Decimal) -> String {
        decimal.string(from: value as NSDecimalNumber) ?? "\(value)"
    }

    static func quantity(_ value: Decimal, unit: String) -> String {
        "\(quantity(value)) \(unit)"
    }

    static func rubles(_ value: Decimal) -> String {
        money.string(from: value as NSDecimalNumber) ?? "\(value) ₽"
    }

    static func kcal(_ value: Decimal?) -> String {
        guard let value else { return "Нет данных" }
        return "\(Int((value as NSDecimalNumber).doubleValue.rounded())) ккал"
    }

    static func grams(_ value: Decimal?) -> String {
        guard let value else { return "Нет данных" }
        return "\(quantity(value)) г"
    }

    static func date(_ iso: String) -> String {
        let parser = DateFormatter()
        parser.locale = Locale(identifier: "en_US_POSIX")
        parser.dateFormat = "yyyy-MM-dd"
        guard let date = parser.date(from: iso) else { return iso }
        let out = DateFormatter()
        out.locale = Locale(identifier: "ru_RU")
        out.dateFormat = "d MMMM"
        return out.string(from: date)
    }

    static func weekday(_ iso: String) -> String {
        let parser = DateFormatter()
        parser.locale = Locale(identifier: "en_US_POSIX")
        parser.dateFormat = "yyyy-MM-dd"
        guard let date = parser.date(from: iso) else { return "" }
        let out = DateFormatter()
        out.locale = Locale(identifier: "ru_RU")
        out.dateFormat = "EEEE"
        return out.string(from: date).capitalized
    }

    static func range(_ start: String, _ end: String) -> String {
        start == end ? date(start) : "\(date(start)) – \(date(end))"
    }

    static func shortRange(_ start: String, _ end: String) -> String {
        let parser = DateFormatter()
        parser.locale = Locale(identifier: "en_US_POSIX")
        parser.dateFormat = "yyyy-MM-dd"
        let out = DateFormatter()
        out.locale = Locale(identifier: "ru_RU")
        out.dateFormat = "dd.MM"
        let a = parser.date(from: start).map { out.string(from: $0) } ?? start
        let b = parser.date(from: end).map { out.string(from: $0) } ?? end
        return "\(a)–\(b)"
    }

    static func parseDecimal(_ text: String) -> Decimal? {
        let cleaned = text
            .replacingOccurrences(of: ",", with: ".")
            .replacingOccurrences(of: " ", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return nil }
        return Decimal(string: cleaned)
    }
}

// MARK: - Building blocks

/// Page scaffold: warm background, consistent paddings, optional large title block.
struct Page<Content: View>: View {
    @Environment(\.colorScheme) private var scheme
    private let title: String
    private let subtitle: String?
    private let content: Content

    init(title: String, subtitle: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.subtitle = subtitle
        self.content = content()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.l) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(title)
                        .font(Theme.title())
                        .foregroundStyle(scheme == .dark ? Color.white : Theme.terracottaDeep)
                    if let subtitle, !subtitle.isEmpty {
                        Text(subtitle)
                            .font(Theme.body(14))
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.top, Theme.Spacing.s)

                content
            }
            .padding(.horizontal, Theme.Spacing.l)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .background(Theme.pageBackground(scheme).ignoresSafeArea())
        .scrollIndicators(.hidden)
    }
}

/// Rounded surface card with a soft border and no shadow (shadows read badly on cream).
struct Card<Content: View>: View {
    @Environment(\.colorScheme) private var scheme
    private let padding: CGFloat
    private let content: Content

    init(padding: CGFloat = Theme.Spacing.m, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            content
        }
        .padding(padding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card(scheme))
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.m, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.m, style: .continuous)
                .stroke(Theme.hairline(scheme), lineWidth: 1)
        )
    }
}

struct SectionTitle: View {
    private let text: String
    private let action: String?
    private let onAction: (() -> Void)?

    init(_ text: String, action: String? = nil, onAction: (() -> Void)? = nil) {
        self.text = text
        self.action = action
        self.onAction = onAction
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(text)
                .font(Theme.heading(16))
                .foregroundStyle(.primary)
            Spacer(minLength: Theme.Spacing.s)
            if let action, let onAction {
                Button(action, action: onAction)
                    .font(Theme.caption(13))
                    .foregroundStyle(Theme.terracotta)
            }
        }
    }
}

/// Compact status pill ("Готово", "Нужно купить", категория продукта…).
struct Pill: View {
    var text: String
    var color: Color = Theme.terracotta
    var filled: Bool = false

    var body: some View {
        Text(text)
            .font(Theme.caption(12))
            .foregroundStyle(filled ? Color.white : color)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(
                Capsule().fill(filled ? color : color.opacity(0.14))
            )
    }
}

struct StatTile: View {
    var value: String
    var label: String
    var tint: Color = Theme.terracotta

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(Theme.number(22))
                .foregroundStyle(tint)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(label)
                .font(Theme.caption(11))
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct EmptyStateView: View {
    private let icon: String
    private let title: String
    private let message: String
    private let actionTitle: String?
    private let onAction: (() -> Void)?

    init(icon: String, title: String, message: String, actionTitle: String? = nil, onAction: (() -> Void)? = nil) {
        self.icon = icon
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.onAction = onAction
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.s) {
            Image(systemName: icon)
                .font(.system(size: 34, weight: .light))
                .foregroundStyle(Theme.terracottaSoft)
            Text(title)
                .font(Theme.heading(16))
                .multilineTextAlignment(.center)
            Text(message)
                .font(Theme.body(14))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            if let actionTitle, let onAction {
                Button(actionTitle, action: onAction)
                    .font(Theme.caption(13))
                    .foregroundStyle(Theme.terracotta)
                    .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.l)
    }
}

/// Primary filled action button with the terracotta gradient.
struct PrimaryButtonStyle: ButtonStyle {
    var enabled: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.heading(15))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.s, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: enabled
                                ? [Theme.terracotta, Theme.terracottaDeep]
                                : [Color.gray.opacity(0.4), Color.gray.opacity(0.4)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(configuration.isPressed ? 0.99 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// Quiet bordered button for secondary actions.
struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.heading(14))
            .foregroundStyle(Theme.terracotta)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 11)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.s, style: .continuous)
                    .stroke(Theme.terracotta.opacity(0.45), lineWidth: 1.2)
            )
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// Inline row used across lists: leading icon bubble, title, subtitle, trailing accessory.
struct IconRow<Accessory: View>: View {
    @Environment(\.colorScheme) private var scheme
    private let icon: String
    private let tint: Color
    private let title: String
    private let subtitle: String?
    private let accessory: Accessory

    init(icon: String,
         tint: Color = Theme.terracotta,
         title: String,
         subtitle: String? = nil,
         @ViewBuilder accessory: () -> Accessory) {
        self.icon = icon
        self.tint = tint
        self.title = title
        self.subtitle = subtitle
        self.accessory = accessory()
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.m) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 34, height: 34)
                .background(Circle().fill(tint.opacity(scheme == .dark ? 0.22 : 0.12)))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Theme.body(15))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(Theme.caption(12))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: Theme.Spacing.s)
            accessory
        }
    }
}

extension IconRow where Accessory == EmptyView {
    init(icon: String, tint: Color = Theme.terracotta, title: String, subtitle: String? = nil) {
        self.init(icon: icon, tint: tint, title: title, subtitle: subtitle) { EmptyView() }
    }
}

/// Segmented control in the brand palette, used for filters.
struct FilterChips<T: Hashable>: View {
    var items: [T]
    var label: (T) -> String
    @Binding var selection: T?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Theme.Spacing.s) {
                chip(title: "Все", isSelected: selection == nil) { selection = nil }
                ForEach(items, id: \.self) { item in
                    chip(title: label(item), isSelected: selection == item) {
                        selection = (selection == item) ? nil : item
                    }
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func chip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Theme.caption(13))
                .foregroundStyle(isSelected ? Color.white : Color.primary)
                .padding(.horizontal, 13)
                .padding(.vertical, 7)
                .background(
                    Capsule().fill(isSelected ? Theme.terracotta : Color.primary.opacity(0.07))
                )
        }
        .buttonStyle(.plain)
    }
}

/// Small labelled text field used inside cards instead of Form rows.
struct LabeledField: View {
    @Environment(\.colorScheme) private var scheme
    var title: String
    var placeholder: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(Theme.caption(12))
                .foregroundStyle(.secondary)
            TextField(placeholder, text: $text)
                .font(Theme.body(15))
                .foregroundStyle(.primary)
                .keyboardType(keyboard)
                .textInputAutocapitalization(keyboard == .emailAddress ? .never : .sentences)
                .autocorrectionDisabled(keyboard == .emailAddress || keyboard == .URL)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: Theme.Radius.s, style: .continuous)
                        .fill(Theme.cardAlt(scheme))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Radius.s, style: .continuous)
                        .stroke(Theme.hairline(scheme), lineWidth: 1)
                )
        }
    }
}

/// Rounded numeric field with a unit suffix.
struct UnitField: View {
    @Environment(\.colorScheme) private var scheme
    var placeholder: String
    @Binding var text: String
    var unit: String

    var body: some View {
        HStack(spacing: 6) {
            TextField(placeholder, text: $text)
                .keyboardType(.decimalPad)
                .font(Theme.body(15))
                .foregroundStyle(.primary)
            if !unit.isEmpty {
                Text(unit)
                    .font(Theme.caption(12))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.s, style: .continuous)
                .fill(Theme.cardAlt(scheme))
        )
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.s, style: .continuous)
                .stroke(Theme.hairline(scheme), lineWidth: 1)
        )
    }
}

struct AppSheetModifier: ViewModifier {
    @EnvironmentObject private var model: AppModel
    @Environment(\.colorScheme) private var scheme

    func body(content: Content) -> some View {
        content
            .preferredColorScheme(model.preferredScheme)
            .presentationBackground(Theme.pageBackground(scheme))
    }
}

extension View {
    func appSheetStyle() -> some View {
        modifier(AppSheetModifier())
    }
}
