import java.util.Base64
import java.util.Properties
import java.util.zip.ZipFile

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing. Release builds are signed with the release key only, never the debug key.
// The keystore and its passwords live outside every repository, in a key.properties file
// (storeFile, storePassword, keyAlias, keyPassword) found at WFE_ANDROID_KEY_PROPERTIES, else
// -PwfeKeyProperties=<path>, else ~/.config/btlabs/android/key.properties. Without a usable one,
// checkReleaseSigning stops every release build; debug builds never read it.
val releaseKeyProperties: File = file(
    System.getenv("WFE_ANDROID_KEY_PROPERTIES")
        ?: (findProperty("wfeKeyProperties") as String?)
        ?: "${System.getProperty("user.home")}/.config/btlabs/android/key.properties",
)
val releaseKey: Properties? = releaseKeyProperties.takeIf { it.isFile }
    ?.let { f -> Properties().apply { f.inputStream().use { load(it) } } }

// Why the release key cannot be used, or null when it can.
val releaseSigningProblem: String? = run {
    val props = releaseKey ?: return@run "$releaseKeyProperties is missing"
    val missing = listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
        .filter { props.getProperty(it).isNullOrBlank() }
    if (missing.isNotEmpty()) return@run "$releaseKeyProperties lacks ${missing.joinToString()}"
    val store = file(props.getProperty("storeFile"))
    // app/android is the Gradle root; the repository is two levels up.
    val repo = rootProject.projectDir.canonicalFile.parentFile.parentFile
    when {
        !store.isFile -> "the keystore named in $releaseKeyProperties is missing"
        store.canonicalPath.startsWith(repo.path + File.separator) ->
            "the keystore is inside the repository; keep it outside"
        store.name == "debug.keystore" || props.getProperty("keyAlias") == "androiddebugkey" ->
            "$releaseKeyProperties names the debug key"
        else -> null
    }
}

// Flutter hands its --dart-define values to Gradle as `dart-defines` (base64, comma separated).
val dartDefines: List<String> = (project.findProperty("dart-defines") as String?).orEmpty()
    .split(",")
    .filter { it.isNotEmpty() }
    .map { String(Base64.getDecoder().decode(it)) }

// The build without Tor (lib/src/tor_build.dart, https://docs.btlabs.uk/developers/build/variants/). With WFE_TOR=false
// (or 0, off) no tor is packed, even when tools/fetch-tor.sh left one in src/main/tor-jniLibs.
val torBuilt = dartDefines.none { it in setOf("WFE_TOR=false", "WFE_TOR=0", "WFE_TOR=off") }

// Where the build is distributed (lib/src/dist_build.dart, https://docs.btlabs.uk/developers/build/variants/): web (unset, our
// own download page), play (Google Play) or fdroid (F-Droid, IzzyOnDroid). Only web has the
// in-app updater and its install permissions (src/updater/). msstore is the Windows build only.
val dist: String = dartDefines.lastOrNull { it.startsWith("WFE_DIST=") }?.removePrefix("WFE_DIST=") ?: "web"
if (dist !in setOf("web", "play", "fdroid")) {
    throw GradleException("WFE_DIST=$dist: use web, play or fdroid on Android (https://docs.btlabs.uk/developers/build/variants/).")
}
val distUpdates = dist == "web"

// A build with Tor packs tor for every ABI it builds, whatever started Gradle (tools/rel, the
// shared test builds, a plain `flutter build apk`): it is fetched here (tools/fetch-tor.sh,
// pinned hashes), F-Droid's comes from source (tools/build-tor-android.sh, run before). The build fails when one is still missing, when LEPIC was built without its tor
// feature, or when the finished APK or bundle has no libtor.so.
val torJniLibs: File = file("src/main/tor-jniLibs")
val abiOf = mapOf("android-arm64" to "arm64-v8a", "android-x64" to "x86_64",
    "android-arm" to "armeabi-v7a", "android-x86" to "x86")
val torAbis: List<String> = (project.findProperty("target-platform") as String?)
    ?.split(",")?.mapNotNull { abiOf[it.trim()] }?.takeIf { it.isNotEmpty() }
    ?.let { abis -> if (dist == "play") abis.filter { it == "arm64-v8a" } else abis }
    ?: listOf("arm64-v8a", "x86_64")

// F-Droid builds the release APK unsigned and signs it itself: WFE_ANDROID_UNSIGNED=1 (the recipe
// sets it) leaves the fdroid release unsigned and skips the release key check. -PwfeUnsigned=true
// (or ORG_GRADLE_PROJECT_wfeUnsigned=true, which tool/build_android_release.sh sets for the release
// signer, docs/RELEASING.md "Signer") leaves any release unsigned, for the signer to sign. Every
// other build is still signed with the release key or stops.
val testBuild = findProperty("wfeTestBuild") == "true"
val unsignedRelease = (dist == "fdroid" && System.getenv("WFE_ANDROID_UNSIGNED") == "1") ||
    findProperty("wfeUnsigned") == "true"
// Every build reads QR codes with the free scanner (camera + flutter_zxing): Google ML Kit
// (mobile_scanner) must never come back through pubspec.yaml.
if (rootProject.findProject(":mobile_scanner") != null) { // dist-prep: names only
    throw GradleException(
        "The Google ML Kit scanner is in pubspec.yaml: no build may carry ML Kit or Play " +
            "services (https://docs.btlabs.uk/developers/build/variants/).",
    )
}

android {
    namespace = "uk.btlabs.btwallet"
    // 37, not Flutter's default 36: flutter_local_notifications (desktop system notifications)
    // and its androidx.core 1.19 compile against it and need core library desugaring. compileSdk
    // only picks the API the code compiles against; targetSdk and minSdk stay Flutter's.
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // BT Wallet from 26.10.25; the namespace and the Kotlin package are the same. Its own app
        // beside the builds before it (uk.btlabs.epiccash.mobile up to 26.10.24, the developer's
        // com.blacktyger.epicwallet before that; the change authorised by the owner on 2026-11-02):
        // installing it never replaces them, and its data starts empty (app/README.md, "App ids
        // and data folders"; docs/install-contract.md).
        applicationId = "uk.btlabs.btwallet"
        // -PwfeTestBuild=true: a test build that installs beside the store app (id
        // uk.btlabs.btwallet.test, label "BT Wallet test", own data) and is signed with the debug
        // key. Never for a release.
        if (testBuild) applicationId = "uk.btlabs.btwallet.test"
        manifestPlaceholders["appLabel"] = if (testBuild) "BT Wallet test" else "BT Wallet"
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
        // The Play bundle is arm64 only, like the APK. Flutter compiles the app for the
        // --target-platform alone, but plugins (flutter_zxing, CameraX) and tor bring their own other
        // ABIs: Play would serve those phones a split without libflutter.so. The Flutter plugin
        // has already set its own list here (armeabi-v7a, arm64-v8a, x86_64), hence the clear.
        if (dist == "play") ndk { abiFilters.clear(); abiFilters += "arm64-v8a" }
    }

    // tools/fetch-tor.sh android puts the Tor Project's tor here as <abi>/libtor.so. It is an
    // executable, and Android only runs files from the app's native library folder, so the
    // libraries are extracted at install (extractNativeLibs) instead of being mapped from the APK.
    // The APKs without Tor (web, fdroid) pack them the same way: compressed, the website's APK
    // is about half the size (51.6 MB uncompressed in 26.10.20). The Play bundle keeps them
    // uncompressed without Tor: Play compresses per device itself.
    if (torBuilt) sourceSets["main"].jniLibs.srcDir("src/main/tor-jniLibs")
    packaging {
        jniLibs {
            useLegacyPackaging = torBuilt || dist != "play"
        }
    }

    signingConfigs {
        create("release") {
            if (releaseSigningProblem == null) {
                val props = releaseKey!!
                storeFile = file(props.getProperty("storeFile"))
                storePassword = props.getProperty("storePassword")
                keyAlias = props.getProperty("keyAlias")
                keyPassword = props.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            if (testBuild) signingConfig = signingConfigs.getByName("debug")
            else if (!unsignedRelease) signingConfig = signingConfigs.getByName("release")
        }
    }
}

// The in-app updater follows WFE_DIST: its Kotlin (or a stub that answers nothing), in the main
// Kotlin source set, which AGP's built-in Kotlin compiles, and its manifest, merged into every variant.
android.sourceSets["main"].kotlin.srcDir(if (distUpdates) "src/updater/kotlin" else "src/noupdater/kotlin")
androidComponents {
    onVariants { variant ->
        if (distUpdates) variant.sources.manifests.addStaticManifestFile("src/updater/AndroidManifest.xml")
        // -PwfeTestBuild=true only: Impeller off (src/wfeTest/AndroidManifest.xml); no other build gets it.
        if (testBuild) variant.sources.manifests.addStaticManifestFile("src/wfeTest/AndroidManifest.xml")
    }
}

val checkReleaseSigning by tasks.registering {
    val problem = if (unsignedRelease || testBuild) null else releaseSigningProblem
    doLast {
        if (problem != null) {
            throw GradleException(
                "Release builds are signed with the release key only, and it cannot be used: " +
                    "$problem. Set WFE_ANDROID_KEY_PROPERTIES to the release key.properties " +
                    "(app/README.md, \"Release signing\").",
            )
        }
    }
}
tasks.matching { it.name == "preReleaseBuild" }.configureEach { dependsOn(checkReleaseSigning) }

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

val ensureTor by tasks.registering {
    onlyIf { torBuilt }
    doLast {
        // Fetched every time (cached and hash-checked), so a tor of an older pin never stays.
        if (dist != "fdroid") {
            val repo = rootDir.parentFile.parentFile
            val pb = ProcessBuilder(File(repo, "tools/fetch-tor.sh").path, "android", torJniLibs.path)
                .inheritIO()
            pb.environment()["TOR_ANDROID_ABIS"] = torAbis.joinToString(" ")
            if (pb.start().waitFor() != 0) throw GradleException("tools/fetch-tor.sh android failed")
        }
        val still = torAbis.filter { !File(torJniLibs, "$it/libtor.so").isFile }
        if (still.isNotEmpty()) {
            throw GradleException("Tor build without libtor.so for ${still.joinToString()} in $torJniLibs")
        }
        // LEPIC's Android libraries (tools/lepic.sh build android) name their features beside them.
        val native = File(rootDir.parentFile, "third_party/lepic-flutter/native")
        native.listFiles()?.filter { it.name.endsWith("-android") || it.name.endsWith("-androideabi") }
            ?.map { File(it, "FEATURES") }?.filter { it.isFile }
            ?.filter { f -> f.readLines().none { it.trim() == "tor" } }
            ?.let { bad ->
                if (bad.isNotEmpty()) throw GradleException(
                    "Tor build, but LEPIC was built without tor: ${bad.joinToString()} " +
                        "(rebuild it: tools/lepic.sh build android, without WFE_TOR=0)")
            }
    }
}
tasks.matching { it.name == "preBuild" }.configureEach { dependsOn(ensureTor) }

// The end of every build with Tor: the APK or bundle it wrote has libtor.so for each ABI.
tasks.matching { Regex("^(package|sign)\\w*(Debug|Profile|Release)(Bundle)?$").matches(it.name) }
    .configureEach {
        doLast {
            if (!torBuilt) return@doLast
            outputs.files.asFileTree.filter { it.name.endsWith(".apk") || it.name.endsWith(".aab") }
                .forEach { pkg ->
                    val entries = ZipFile(pkg).use { z -> z.entries().toList().map { it.name } }
                    val abis = entries.mapNotNull { Regex("^(?:base/)?lib/([^/]+)/libflutter\\.so$").find(it)?.groupValues?.get(1) }
                    val lacking = abis.filter { a -> entries.none { it.endsWith("lib/$a/libtor.so") } }
                    if (abis.isEmpty() || lacking.isNotEmpty()) throw GradleException(
                        "Tor build, but ${pkg.name} has no libtor.so for ${lacking.ifEmpty { listOf("any ABI") }.joinToString()}")
                    println("Tor check: ${pkg.name} has libtor.so for ${abis.joinToString()}")
                }
        }
    }

dependencies {
    // Core library desugaring, which flutter_local_notifications requires of the app.
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
