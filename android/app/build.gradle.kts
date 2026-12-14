plugins { id("com.android.application"); id("org.jetbrains.kotlin.plugin.compose"); kotlin("plugin.serialization") }
android { namespace="ru.familyrecipes.app"; compileSdk=35
    defaultConfig { applicationId="ru.familyrecipes.app"; minSdk=26; targetSdk=35; versionCode=1; versionName="1.0" }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    buildFeatures { compose=true }
}
dependencies {
    implementation("androidx.core:core-ktx:1.15.0"); implementation("androidx.activity:activity-compose:1.10.0")
    implementation(platform("androidx.compose:compose-bom:2025.01.00")); implementation("androidx.compose.ui:ui"); implementation("androidx.compose.ui:ui-tooling-preview"); implementation("androidx.compose.material3:material3"); implementation("androidx.compose.material:material-icons-extended"); implementation("androidx.navigation:navigation-compose:2.8.5")
    implementation("androidx.lifecycle:lifecycle-viewmodel-compose:2.8.7"); implementation("androidx.lifecycle:lifecycle-runtime-compose:2.8.7"); implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.9.0"); implementation("org.jetbrains.kotlinx:kotlinx-serialization-json:1.7.3")
    implementation("com.squareup.retrofit2:retrofit:2.11.0"); implementation("com.squareup.retrofit2:converter-kotlinx-serialization:2.11.0"); implementation("com.squareup.okhttp3:okhttp:4.12.0"); implementation("io.coil-kt:coil-compose:2.7.0"); implementation("io.coil-kt:coil-svg:2.7.0"); implementation("androidx.datastore:datastore-preferences:1.1.2")
}
