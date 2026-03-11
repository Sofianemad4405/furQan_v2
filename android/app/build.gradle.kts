import java.util.Properties
import java.io.FileInputStream

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")

if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.sofiiiaaan.furqan"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.sofiiiaaan.furqan"
        minSdk = flutter.minSdkVersion  // Android 6.0 (Marshmallow)
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }
    
    // Optimize APK packaging
    packagingOptions {
        resources {
            excludes += listOf(
                "META-INF/NOTICE",
                "META-INF/LICENSE",
                "META-INF/DEPENDENCIES",
                "META-INF/*.kotlin_module"
            )
        }
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = file(keystoreProperties["storeFile"] as String)
            storePassword = keystoreProperties["storePassword"] as String
        }
    }

    buildTypes {
        getByName("release") {
            signingConfig = signingConfigs.getByName("release")
            
            // ENABLE CODE SHRINKING & OBFUSCATION (R8)
            // Reduces APK size by ~30-40% by removing unused code
            isMinifyEnabled = true
            
            // ENABLE RESOURCE SHRINKING
            // Removes unused resources (images, layouts, etc.)
            isShrinkResources = true
            
            // Proguard rules protect audio libraries from being stripped
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
            
            // Additional compression settings
            isCrunchPngs = true  // Compress PNG files aggressively
            isZipAlignEnabled = true  // Optimize APK for faster loading
        }
    }

    // Fonts are delivered via an install-time Play Asset Delivery pack.
    // This keeps them out of the base APK module, reducing the base size by ~200MB.
    assetPacks += listOf(":uthmanifonts")

    // During debug builds (flutter run), asset packs are NOT included because
    // debug builds produce APKs, not AABs. Include the fonts as regular assets
    // for debug only so the platform channel can still read them.
    sourceSets {
        getByName("debug") {
            assets.srcDirs("../uthmanifonts/src/main/assets")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    implementation("androidx.appcompat:appcompat:1.4.0")
    implementation("androidx.core:core-ktx:1.12.0")
}
