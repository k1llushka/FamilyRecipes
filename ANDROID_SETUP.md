# Android setup

The Android app uses Kotlin, Jetpack Compose, Material 3, MVVM, Retrofit and Coroutines. It calls the same ASP.NET Core API as iOS; it has no SQL Server connection.

## Build

Open the project root in Android Studio or run from the project root:

```powershell
$env:JAVA_HOME='C:\Program Files\Android\Android Studio\jbr'
$env:Path="$env:JAVA_HOME\bin;$env:Path"
.\gradlew.bat :app:assembleRelease
```

The verified artifact from the current check is `android/app/build/outputs/apk/release/app-release.apk`. Android Release compilation, lint vital checks and packaging passed. This proves compilation/package creation only; no live API UI session was exercised in this check.

## Connect and sign in

At first launch, enter the API address, then sign in or create an account and initial household. The Android emulator default is `http://10.0.2.2:5000/`. A physical phone must use an API address reachable from the phone over HTTPS. Cleartext HTTP is permitted only for the emulator host.

The client stores access and refresh credentials in an AES-GCM encrypted SharedPreferences value, with the key held by Android Keystore. Authenticated Retrofit calls include the bearer token. A 401 triggers serialized refresh-token rotation; Settings provides logout. Household id is read from the server-issued token response and is never accepted as a write field from the UI.

Run the API against a local/disposable database and provide a Development signing key through environment configuration. See [README.md](README.md) and [API_DOCUMENTATION.md](API_DOCUMENTATION.md). Do not point migration/test commands at `FamilyRecipesDB`.

## Main areas

- Menu: day/week/month preview, confirmation, saved plans, dish replacement, locking and nutrition when available.
- Shopping: plan-based lists, pantry quantities, purchase marks, copy/share.
- Dishes: planning catalog and legacy recipes.
- Family: family members and meal portions.
- Settings: API URL/connection, budget, nutrition preferences and sign out.

All business calculations and tenant authorization remain on the server. HTTP API integration coverage runs from `FamilyRecipes.Api.Tests`; see the tenant test report for the actual SQL database used and the cases covered.
