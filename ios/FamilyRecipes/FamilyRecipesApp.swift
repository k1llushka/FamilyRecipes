import SwiftUI
import UniformTypeIdentifiers

@main struct FamilyRecipesApp: App {
    @StateObject private var model = AppModel()
    var body: some Scene { WindowGroup { RootScreen().environmentObject(model).task { await model.bootstrap() }.tint(.brown) } }
}

struct RootScreen: View {
    @EnvironmentObject private var model: AppModel
    var body: some View {
        Group {
            if model.isAuthenticated { RootTabs() }
            else { AuthenticationView() }
        }
        .animation(.default, value: model.isAuthenticated)
    }
}

struct AuthenticationView: View {
    @EnvironmentObject private var model: AppModel
    @State private var isRegistering = false
    @State private var email = ""
    @State private var password = ""
    @State private var displayName = ""
    @State private var householdName = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Подключение") {
                    TextField("Адрес API", text: $model.apiBaseURL)
                        .keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled()
                    Text("Укажите адрес сервера, доступный с этого устройства.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                Section(isRegistering ? "Создать аккаунт и семью" : "Вход") {
                    TextField("Email", text: $email).textInputAutocapitalization(.never).keyboardType(.emailAddress).autocorrectionDisabled()
                    SecureField("Пароль", text: $password)
                    if isRegistering {
                        TextField("Ваше имя", text: $displayName)
                        TextField("Название семьи", text: $householdName)
                    }
                    Button(isRegistering ? "Зарегистрироваться" : "Войти") {
                        Task {
                            if isRegistering { await model.register(email: email, password: password, displayName: displayName, householdName: householdName) }
                            else { await model.login(email: email, password: password) }
                        }
                    }.disabled(model.isLoading)
                    if model.isLoading { ProgressView() }
                }
                Section { Button(isRegistering ? "У меня уже есть аккаунт" : "Создать новый аккаунт") { isRegistering.toggle() } }
            }
            .navigationTitle("Семейные рецепты")
            .errorAlert()
        }
    }
}

struct RootTabs: View {
    var body: some View {
        TabView {
            NavigationStack { HomeView() }.tabItem { Label("Главная",systemImage:"house") }
            NavigationStack { MenuView() }.tabItem { Label("Меню",systemImage:"calendar") }
            NavigationStack { ShoppingView() }.tabItem { Label("Покупки",systemImage:"cart") }
            NavigationStack { DishesView() }.tabItem { Label("Блюда",systemImage:"fork.knife") }
            NavigationStack { SettingsView() }.tabItem { Label("Настройки",systemImage:"gearshape") }
        }
    }
}

struct HomeView: View {
    @EnvironmentObject private var model:AppModel
    var body:some View { List {
        Section("Сегодня") { if let plan=model.plans.first { Text("План: \(plan.name)") } else { ContentUnavailableView("Меню не создано",systemImage:"calendar.badge.plus",description:Text("Составьте план на день или неделю.")) };NavigationLink("Перейти к меню",destination:MenuView()) }
        Section("Семья") { Text("Активных членов: \(model.members.filter(\.isActive).count)");NavigationLink("Состав семьи",destination:FamilyView()) }
        Section("Блюда") { Text("В каталоге: \(model.dishes.count)");NavigationLink("Открыть каталог",destination:DishesView()) }
        Section("Покупки и бюджет") { Text("Списков: \(model.lists.count)");if let budget=model.budget?.monthlyBudget { Text("Бюджет: \(budget) \(model.budget?.currency ?? "RUB")") };NavigationLink("Открыть покупки",destination:ShoppingView()) }
    }.navigationTitle("Семейные рецепты").refreshable { await model.loadHome() }.overlay { if model.isLoading { ProgressView() } }.errorAlert() }
}

struct MenuView: View {
    @EnvironmentObject private var model:AppModel
    @State private var start=Calendar.current.startOfDay(for:Date());@State private var length=7;@State private var planName="Меню семьи"
    private var end:Date { Calendar.current.date(byAdding:.day,value:length-1,to:start) ?? start }
    var body:some View { List {
        Section("Период") { DatePicker("Начало",selection:$start,displayedComponents:.date);Picker("Длительность",selection:$length){Text("День").tag(1);Text("Неделя").tag(7);Text("Месяц").tag(31)}.pickerStyle(.segmented);Text("По \(end.formatted(date:.abbreviated,time:.omitted))") }
        Section { Button("Составить меню") { Task { await model.generate(from:start,to:end) } }.disabled(model.isLoading)
            if let plan=model.plans.first { Button("Пересоздать последний план") { Task { await model.regenerate(planId: plan.id) } }.disabled(model.isLoading) } }
        if let preview=model.preview { Section("Предложение · \(preview.entries.count) позиций") { ForEach(Dictionary(grouping:preview.entries,by:\.date).keys.sorted(),id:\.self) { day in VStack(alignment:.leading,spacing:6){Text(day).font(.headline);ForEach(preview.entries.filter{$0.date==day}){entry in Text("\(entry.meal): \(entry.dish) · \(entry.portionGramsPerPerson.formatted()) г/чел.")}}.padding(.vertical,4) } };Section { TextField("Название плана",text:$planName);Button("Подтвердить и сохранить") { Task { await model.savePreview(name:planName) } }.disabled(planName.trimmingCharacters(in:.whitespaces).isEmpty) } }
        Section("Сохранённые планы") { ForEach(model.plans){plan in VStack(alignment:.leading){Text(plan.name).font(.headline);Text("\(plan.startDate) — \(plan.endDate)").foregroundStyle(.secondary)} } }
    }.navigationTitle("Меню").onChange(of:start){_,_ in model.preview=nil}.onChange(of:length){_,_ in model.preview=nil}.errorAlert() }
}

struct FamilyView:View {
    @EnvironmentObject private var model:AppModel
    @State private var name="";@State private var breakfast="";@State private var lunch="";@State private var dinner=""
    var body:some View { Form { Section("Состав семьи") { ForEach(model.members){ member in VStack(alignment:.leading){ Text(member.name).font(.headline); Text(member.isActive ? "Активен" : "Неактивен").foregroundStyle(.secondary) } } };Section("Добавить или изменить") { TextField("Имя",text:$name);grams("Завтрак, г",$breakfast);grams("Обед, г",$lunch);grams("Ужин, г",$dinner);Button("Сохранить члена семьи"){guard let b=Decimal(string:breakfast.replacingOccurrences(of:",",with:".")),let l=Decimal(string:lunch.replacingOccurrences(of:",",with:".")),let d=Decimal(string:dinner.replacingOccurrences(of:",",with:".")),!name.trimmingCharacters(in:.whitespaces).isEmpty else{model.error="Введите имя и положительные граммовки.";return};Task{if let existing=model.members.first(where:{$0.name==name}) { await model.updateMember(id:existing.id,name:name,breakfast:b,lunch:l,dinner:d) } else { await model.addMember(name:name,breakfast:b,lunch:l,dinner:d)};name=""}}.disabled(name.trimmingCharacters(in:.whitespaces).isEmpty) } }.navigationTitle("Состав семьи").errorAlert() }
    private func grams(_ title:String,_ value:Binding<String>)->some View { TextField(title,text:value).keyboardType(.decimalPad) }
}

struct DishesView:View {
    @EnvironmentObject private var model:AppModel
    var body:some View { List { ForEach(model.categories){category in Section(category.name){ForEach(model.dishes.filter{$0.categoryId==category.id}){dish in VStack(alignment:.leading,spacing:4){Text(dish.name).font(.headline);Text("Базовая порция: \(dish.defaultPortionGrams.formatted()) г").foregroundStyle(.secondary);if let time=dish.cookingTime{Text("\(time) мин")};if let calories=dish.caloriesPer100Grams{Text("\(calories.formatted()) ккал / 100 г")}else{Text("Калорийность не указана").foregroundStyle(.secondary)}}}}} }.navigationTitle("Блюда").refreshable{await model.loadHome()}.errorAlert() }
}

struct ShoppingView:View {
    @EnvironmentObject private var model:AppModel
    @State private var selectedPlan=0;@State private var name="Покупки на неделю"
    var body:some View { List {
        Section("Сформировать список из меню") { if model.plans.isEmpty { ContentUnavailableView("Нет сохранённого меню",systemImage:"calendar") } else { Picker("План",selection:$selectedPlan){ForEach(model.plans){Text($0.name).tag($0.id)}};TextField("Название списка",text:$name);Button("Рассчитать продукты") { guard let plan=model.plans.first(where:{$0.id==selectedPlan}) else{return};Task{await model.createShoppingList(name:name,planId:plan.id,from:plan.startDate,to:plan.endDate)} }.disabled(model.plans.isEmpty) } }
        Section("Списки") { ForEach(model.lists){list in VStack(alignment:.leading){Text(list.name).font(.headline);Text("\(list.startDate) — \(list.endDate)");if let total=list.totalEstimatedCost{Text("Оценка: \(total)")}else{Text("Стоимость не задана").foregroundStyle(.secondary)}}} }
    }.navigationTitle("Покупки").refreshable{await model.loadHome()}.errorAlert() }
}

struct SettingsView:View {
    @EnvironmentObject private var model:AppModel
    @State private var budgetText="";@State private var currency="RUB";@State private var calories=false;@State private var macros=false
    var body:some View { Form { Section("Аккаунт") { Text(model.displayName);Text(model.email).foregroundStyle(.secondary);if model.households.count>1 { Picker("Домохозяйство",selection:Binding(get:{model.selectedHouseholdId ?? 0},set:{value in Task{await model.switchHousehold(to:value)}})) { ForEach(model.households){household in Text("\(household.name) · \(household.role)").tag(household.id)} } };Button("Выйти",role:.destructive){Task{await model.logout()}} };Section("Сервер") { TextField("URL API",text:$model.apiBaseURL).keyboardType(.URL).textInputAutocapitalization(.never);Text("Android и iOS используют общий сервер и базу данных.").font(.footnote).foregroundStyle(.secondary) };Section("Бюджет") { TextField("Месячный бюджет",text:$budgetText).keyboardType(.decimalPad);TextField("Валюта",text:$currency).textInputAutocapitalization(.characters);Button("Сохранить бюджет"){Task{await model.saveBudget(Decimal(string:budgetText),currency:currency)}} };Section("Питание") { Toggle("Показывать калории",isOn:$calories);Toggle("Показывать БЖУ",isOn:$macros);Button("Сохранить настройки питания"){Task{await model.saveNutrition(calories,macros)}};Text("Значения питания показываются только при наличии достоверных данных.").font(.footnote).foregroundStyle(.secondary) } }.navigationTitle("Настройки").task{await model.loadSettings();if let value=model.budget?.monthlyBudget{budgetText="\(value)"};currency=model.budget?.currency ?? "RUB";calories=model.nutrition?.isCaloriesEnabled ?? false;macros=model.nutrition?.isMacrosEnabled ?? false}.errorAlert() }
}

private struct ErrorAlertModifier:ViewModifier {
    @EnvironmentObject var model:AppModel
    func body(content:Content)->some View { content.alert("Семейные рецепты",isPresented:Binding(get:{model.error != nil},set:{if !$0{model.error=nil}})){Button("OK",role:.cancel){model.error=nil}} message:{Text(model.error ?? "")} }
}
private extension View { func errorAlert()->some View { modifier(ErrorAlertModifier()) } }
