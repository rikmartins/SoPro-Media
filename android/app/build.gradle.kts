import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Chave de assinatura de release: android/key.properties (local, criado pelo
// tool/setup_android_signing.ps1) ou gerado pelo CI a partir dos secrets.
// Nunca vai para o repositório (ver android/.gitignore).
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

android {
    namespace = "com.iptvapp.lostthegame"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Nunca mudar depois da primeira release: o Android só atualiza uma
        // app com o mesmo applicationId e a mesma chave de assinatura.
        applicationId = "com.iptvapp.lostthegame"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Versão completa (GitHub), em duas variantes com o mesmo applicationId
    // (é a mesma app, com a mesma chave): "mobile" para telemóveis/tablets e
    // "tv" para Android TV, que só muda o manifest (src/tv). A app sabe qual
    // é pelo `appFlavor` e o atualizador descarrega sempre a mesma variante.
    //
    // "play" é a versão da Play Store: outra app (outro applicationId), um só
    // pacote para telemóveis e TVs, e sem o que as regras da loja não deixam
    // (atualizador próprio e VPN; ver src/play).
    //   flutter run --flavor mobile
    //   flutter build apk --flavor tv
    //   flutter build appbundle --flavor play
    flavorDimensions += "device"
    productFlavors {
        create("mobile") {
            dimension = "device"
        }
        create("tv") {
            dimension = "device"
        }
        create("play") {
            dimension = "device"
            // Também nunca muda depois da primeira publicação na Play Store.
            applicationId = "com.sopromedia.app"
        }
    }

    sourceSets {
        // O código nativo da VPN (IKEv2) só entra na versão completa; a da
        // Play Store tem um VpnBridge vazio em src/play/kotlin.
        getByName("mobile").java.srcDir("src/full/kotlin")
        getByName("tv").java.srcDir("src/full/kotlin")
        // O banner do launcher da TV é o mesmo nas duas versões.
        getByName("play").res.srcDir("src/tv/res")
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            create("release") {
                storeFile = rootProject.file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                // Chave criada com openssl (não há keytool sem JDK).
                storeType = "pkcs12"
            }
        }
    }

    // Se outra biblioteca nativa também trouxer a libc++ do NDK (o libVLC
    // traz), fica uma.
    packaging {
        jniLibs {
            pickFirsts += "lib/**/libc++_shared.so"
        }
    }

    buildTypes {
        release {
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
            // Sem key.properties (máquina de desenvolvimento) assina com a
            // chave de debug para o `flutter run --release` funcionar. O
            // workflow de release recusa-se a compilar sem a chave real: o
            // Android só aceita atualizações assinadas com a mesma chave.
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}

// APKs do GitHub (mobile e tv), descarregados pelo atualizador da app:
// * Só ARM: o CI compila o Flutter só para ARM (--target-platform), por isso
//   as bibliotecas x86 do libmpv, do VLC e do WireGuard eram peso morto (um
//   `ndk.abiFilters` no flavor não chega: o plugin do Flutter junta-lhe o
//   x86_64).
// * Bibliotecas nativas comprimidas: o libVLC sozinho tem ~40 MB por
//   arquitetura. O APK fica com cerca de metade; o Android extrai-as ao
//   instalar. A Play Store (flavor play) trata disto sozinha.
androidComponents {
    onVariants(selector().all()) { variant ->
        if (variant.flavorName != "play") {
            variant.packaging.jniLibs.excludes.addAll(listOf("lib/x86/**", "lib/x86_64/**"))
            variant.packaging.jniLibs.useLegacyPackaging.set(true)
        }
    }
}

dependencies {
    // O leitor VLC (ver VlcBridge.kt).
    implementation("org.videolan.android:libvlc-all:3.6.3")
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
