# iOS setup

The iOS client is SwiftUI, async/await and URLSession. It calls the shared FamilyRecipes API; it never connects to SQL Server. The project targets iOS 17 or newer.

## Build and run

On macOS with Xcode installed, open `ios/FamilyRecipes.xcodeproj`, select the `FamilyRecipes` scheme and an iPhone simulator, then build/run. Configure a reachable API URL in the sign-in screen. `http://localhost:5000/` is suitable for an iOS simulator when the API runs on the same Mac; a physical iPhone needs an address reachable on the network and HTTPS.

The current Windows environment has no `xcodebuild` or `swift`, so compilation, simulator launch, archive/signing and device checks are **Not run**. The Swift code must be built on macOS before any App Store or TestFlight submission.

## Authentication and session

The client supports register, login, logout, account loading, household selection and API calls with bearer credentials. Access/refresh credentials are stored in Keychain, refresh is serialized after 401, and the selected household is validated by the server when the refresh endpoint issues a new access token. The tenant id does not come from a recipe/menu/import payload.

## Current screens

SwiftUI tabs provide Home, Menu, Shopping, Dishes and Settings. Menu supports date range, server preview and confirmation. Settings stores the API URL in UserDefaults and exposes account/household controls, budget and nutrition preferences. The client uses system appearance for light/dark presentation.

This guide describes source-level capabilities; because the target could not be built here, API compatibility, navigation behavior, responsive layout, VoiceOver, Dynamic Type and runtime error handling on iOS are not independently verified. Before release, perform a clean Xcode build, run on small and large iPhones, and exercise login, household switch, menu, shopping and logout against a test API/database.
