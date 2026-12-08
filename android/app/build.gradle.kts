import java.util.Properties

plugins {
    id("com.android.application")
}

// The release signing key stays out of the repository: its location and
// passwords are read from a local `keystore.properties` when there is one.
val keystoreFile = rootProject.file("keystore.properties")
val keystore = Properties().apply {
    if (keystoreFile.exists()) keystoreFile.inputStream().use(::load)
}

// The version of the app; `bump2version` rewrites this line.
val appVersion = "1.0.2"

android {
    namespace = "com.moy.contador"
    compileSdk = 36

    defaultConfig {
        applicationId = "com.moy.contador"
        minSdk = 29
        targetSdk = 36
        // Android wants a number that only grows: 1.2.3 becomes 10203.
        versionCode = appVersion.split(".").fold(0) { code, part -> code * 100 + part.toInt() }
        versionName = appVersion
    }

    signingConfigs {
        if (keystoreFile.exists()) {
            create("release") {
                storeFile = file(keystore.getProperty("storeFile"))
                storePassword = keystore.getProperty("storePassword")
                keyAlias = keystore.getProperty("keyAlias")
                keyPassword = keystore.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("release")
        }
    }
}
