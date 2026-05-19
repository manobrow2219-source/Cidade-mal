plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.cidade_perfeita_launcher"

    compileSdk = 34

    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    defaultConfig {

        applicationId = "com.example.cidade_perfeita_launcher"

        minSdk = flutter.minSdkVersion

        targetSdk = 34

        versionCode = flutter.versionCode

        versionName = flutter.versionName

        multiDexEnabled = true
    }

    buildTypes {

        release {

            signingConfig = signingConfigs.getByName("debug")

            isMinifyEnabled = false
        }
    }

    packaging {
        jniLibs {
            useLegacyPackaging = true
        }
    }
}

flutter {
    source = "../.."
}

dependencies {

    implementation("androidx.multidex:multidex:2.0.1")

}
