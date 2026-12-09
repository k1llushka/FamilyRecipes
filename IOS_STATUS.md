# IOS_STATUS — FamilyRecipes (SwiftUI)

Состояние iOS-клиента на 2026-12-09. Приложение переработано, а не написано с нуля:
сохранён каркас проекта, но UI, модели и сетевой слой переписаны под реальный API.

## 1. Состав проекта

`ios/FamilyRecipes/` — 11 Swift-файлов, ~4970 строк:

| Файл | Строк | Назначение |
|---|---:|---|
| `FamilyRecipesApp.swift` | 227 | `@main`, `RootScreen`, `BusyOverlay`, `ToastOverlay`, `AuthenticationView`, 5 табов |
| `DesignSystem.swift` | 517 | Палитра терракота/крем/espresso, `Theme`, `Fmt`, `Page`, `Card`, `Pill`, `StatTile`, `EmptyStateView`, кнопочные стили, `FilterChips`, `LabeledField` |
| `Models.swift` | 555 | DTO под реальные ответы API + хелперы дат/группировки |
| `APIClient.swift` | 831 | `ServerConfig`, Keychain, `AppModel`, все запросы, 401-refresh, busy/toast |
| `HomeViews.swift` | 453 | Главная, семья, редактор участника, участники домохозяйства |
| `MenuViews.swift` | 377 | Меню: период, генерация, preview, перегенерация, детали плана, КБЖУ |
| `MenuRulesView.swift` | 94 | Правила генерации по приёмам пищи |
| `ShoppingViews.swift` | 460 | Покупки: списки, группировка, чекбоксы, ручная позиция, copy-text |
| `PantryViews.swift` | 292 | Кладовая: фильтры, срок годности, поиск по каталогу |
| `DishesViews.swift` | 700 | Блюда: поиск, фильтры, детали, редактор, Open Food Facts |
| `SettingsViews.swift` | 462 | Профиль, домохозяйства, тема, бюджет, питание, импорт Excel, выход |

`ios/FamilyRecipes.xcodeproj/project.pbxproj` перегенерирован: 11 файлов в Sources,
deployment target 17.0, bundle id `ru.familyrecipes.ios`, `developmentRegion = ru`,
удалены ссылки на отсутствующие `AppIcon`/`AccentColor`. `Info.plist` содержит
`APIBaseURL`, `CFBundleDisplayName`, ATS-исключение для `localhost` и
`NSLocalNetworkUsageDescription`; plist валиден.

## 2. Что реализовано

- **Тема**: единый `Theme` (светлая/тёмная), переключатель в настройках, хранится в
  `UserDefaults` через `@Published` в `AppModel`.
- **Главная**: приветствие, статистика, меню на сегодня, ближайший план, быстрые
  действия, бюджет.
- **Меню**: генерация на период, preview без сохранения, сохранение плана (уникальное имя
  на сервере), перегенерация, детали плана с КБЖУ по дням, блокировка позиций, создание
  списка покупок из плана, удаление.
- **Покупки**: списки по категориям, чекбоксы, редактирование количества/цены/заметки,
  ручная позиция с авто-категорией, пересчёт с сохранением ручных строк, копирование
  текста списка.
- **Кладовая**: добавление/редактирование/удаление, фильтр по категориям, подсветка
  сроков годности, поиск по каталогу ингредиентов.
- **Блюда**: список с поиском и чипами категорий, фильтр «только готовые», детали с
  ингредиентами/шагами/КБЖУ, редактор (ингредиенты, шаги, статус), поиск по Open Food
  Facts и подстановка КБЖУ.
- **Настройки**: профиль, список домохозяйств и переключение, тема, бюджет, цели по
  питанию, бюджетная сводка по категориям, импорт `.xlsx` через `fileImporter`, выход.
- **Сеть**: `APIBaseURL` из `Info.plist` (DEBUG-override через `UserDefaults`), JWT в
  Keychain, авто-refresh по 401, единый busy-оверлей и toast, реальные коды ошибок
  показываются пользователю (без маскировки таймаутами).

## 3. Соответствие API

DTO сверены с живым сервером (см. `TEST_REPORT.md` §4): 25/25 обязательных контракта,
21/21 write-маршрут, 16/16 прочих сценариев. Маршруты и методы совпадают с серверными:

- блюда: `POST /api/dishes`, `PUT /api/dishes/{id}/recipe`, `PUT /api/dishes/{id}/status`
  (тело — голая строка), `DELETE /api/dishes/{id}`;
- семья: `PATCH /api/family-members/{id}/active` (тело — голый `bool`);
- меню: `PATCH /api/menu-plans/{planId}/entries/{entryId}/lock` (голый `bool`),
  `POST .../replace`, `POST /{planId}/regenerate(-preview)`;
- покупки: `POST /api/planning/shopping-lists`, ручные позиции, `PATCH items/{id}`,
  `POST .../recalculate`, `GET .../copy-text`.

## 4. Известные ограничения

- **Swift не компилировался**: на Windows нет Xcode. Выполнен только статический аудит
  (скобки, дубли типов, разрешимость ссылок `model.*` и Capitalised-идентификаторов).
  Ожидаемые доработки при первой сборке на macOS — мелкие правки типов/импортов.
- Кладовая: `ingredient` в ответе — объект `{id,name,defaultUnit,…}`; `category` берётся
  из `ingredient.category`, если сервер её отдаёт, иначе `nil`.
- Open Food Facts вызывается напрямую с устройства (`world.openfoodfacts.org`); при
  отсутствии сети показывается ошибка, кэша нет.

## 5. Как собрать и запустить

1. Открыть `ios/FamilyRecipes.xcodeproj` в Xcode 15+ (iOS 17).
2. Указать `APIBaseURL` в `ios/FamilyRecipes/Info.plist` — адрес вашего API. Для
   симулятора подойдёт `http://localhost:5000/`, для устройства — `http://<IP-хоста>:5000/`
   в той же сети (ATS разрешает локальную сеть; для публичного HTTPS-домена правки не
   нужны).
3. Выбрать симулятор/устройство и запустить. Вход — существующим пользователем или
   регистрация нового домохозяйства.

## 6. Постоянный HTTPS-хостинг

Текущий `docker-compose.yml` публикует API на `:5000` по HTTP и предназначен для
локальной сети. Для постоянного HTTPS:

1. **Контейнер + reverse-proxy.** `Dockerfile` уже многоступенчатый (SDK → publish →
   aspnet:10.0). Поставить перед ним Caddy или nginx с TLS:
   - Caddy: `example.com { reverse_proxy api:80 }` — сертификат Let's Encrypt выдаётся
     автоматически.
   - nginx: `proxy_pass http://api:80;` + `certbot`.
2. **Секреты.** Задать `Auth__SigningKey` (≥32 байт, из секрет-хранилища) и
   `ConnectionStrings__FamilyRecipes`. При `ASPNETCORE_ENVIRONMENT != Development`
   приложение само откажется стартовать с дефолтным/коротким ключом.
3. **База.** SQL Server должен быть доступен контейнеру (`host.docker.internal` для
   локального или отдельный SQL-контейнер/управляемый инстанс).
4. **HTTPS-редирект** уже включён вне Development (`app.UseHttpsRedirection()`), поэтому
   за proxy достаточно передавать `X-Forwarded-Proto`.
5. **CORS** для мобильного клиента не требуется (нативные запросы), но политика
   настраивается через `Android:Origin`.

Для курсовой достаточно продемонстрировать запуск через `docker compose up -d --build`
и доступ к Swagger; публичный домен — опционально.
