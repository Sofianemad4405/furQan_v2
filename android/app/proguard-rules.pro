# ============================================================
# FurQan ProGuard Rules - Audio Libraries (Critical for Release)
# ============================================================
# These rules are REQUIRED for audio playback to work in release builds.
# Without these, R8 code shrinking removes classes needed by just_audio
# and audio_service, causing crashes in APK/AAB builds.

 

# ==================== ExoPlayer (used by just_audio) ====================
# Keep all ExoPlayer classes - the audio library uses reflection
-keep class com.google.android.exoplayer2.** { *; }
-keepclassmembers class com.google.android.exoplayer2.** { *; }
-dontwarn com.google.android.exoplayer2.**

# Keep ExoPlayer extension classes
-keep class com.google.android.exoplayer2.ext.** { *; }
-dontwarn com.google.android.exoplayer2.ext.**

# Media3 (newer ExoPlayer) - CRITICAL for newer versions
-keep class androidx.media3.** { *; }
-keepclassmembers class androidx.media3.** { *; }
-dontwarn androidx.media3.**

# Media3 ExoPlayer specifically
-keep class androidx.media3.exoplayer.** { *; }
-keep class androidx.media3.common.** { *; }
-keep class androidx.media3.session.** { *; }
-keep class androidx.media3.datasource.** { *; }

# ==================== AndroidX Media (notification controls) ====================
-keep class androidx.media.** { *; }
-keepclassmembers class androidx.media.** { *; }
-dontwarn androidx.media.**

# MediaSession and MediaController - CRITICAL for notification
-keep class android.support.v4.media.** { *; }
-keep class android.support.v4.media.session.** { *; }
-keep class androidx.media.session.** { *; }

# MediaBrowserService - required for audio_service
-keep class androidx.media.MediaBrowserServiceCompat { *; }
-keep class android.service.media.MediaBrowserService { *; }

# ==================== Flutter Plugins Core ====================
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**

-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.plugins.**

# Keep Flutter embedding
-keep class io.flutter.embedding.** { *; }

# ==================== General Android Media ====================
# Required for background audio playback notification
-keep class android.media.** { *; }
-keep class android.media.session.** { *; }
-keep class android.media.MediaMetadata { *; }
-keep class android.media.MediaMetadata$Builder { *; }
-keep class android.media.Rating { *; }

# AudioAttributes for ExoPlayer
-keep class android.media.AudioAttributes { *; }
-keep class android.media.AudioAttributes$Builder { *; }

# AudioManager
-keep class android.media.AudioManager { *; }
-keep class android.media.AudioFocusRequest { *; }

# ==================== Kotlin ====================
# Keep Kotlin reflection (used by some Flutter plugins)
-keep class kotlin.** { *; }
-dontwarn kotlin.**
-keep class kotlinx.** { *; }
-dontwarn kotlinx.**

# Keep Kotlin coroutines (critical for async operations in release)
-keepclassmembernames class kotlinx.** {
    volatile <fields>;
}
-keepclassmembers class kotlin.Metadata {
    public <methods>;
}

# ==================== OkHttp (used for audio streaming) ====================
-keep class okhttp3.** { *; }
-dontwarn okhttp3.**
-keep class okio.** { *; }
-dontwarn okio.**

# ==================== Gson (JSON serialization) ====================
-keep class com.google.gson.** { *; }
-dontwarn com.google.gson.**

# ==================== Guava (used by ExoPlayer) ====================
-keep class com.google.common.** { *; }
-dontwarn com.google.common.**

# ==================== Missing/Unused Classes Warnings ====================
# Suppress warnings for optional dependencies
-dontwarn org.checkerframework.**
-dontwarn javax.annotation.**
-dontwarn com.google.errorprone.annotations.**
-dontwarn java.lang.invoke.**
-dontwarn sun.misc.**

# ==================== Java Native Interface (JNI) ====================
# Prevent stripping of classes accessed via JNI (common audio crash source)
-keepclasseswithmembernames class * {
    native <methods>;
}

# ==================== Enums ====================
# Keep enums (ProcessingState, etc.) which are used in audio service
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

# ==================== Serialization ====================
# Keep classes that might be serialized
-keepclassmembers class * implements java.io.Serializable {
    static final long serialVersionUID;
    private static final java.io.ObjectStreamField[] serialPersistentFields;
    private void writeObject(java.io.ObjectOutputStream);
    private void readObject(java.io.ObjectInputStream);
    java.lang.Object writeReplace();
    java.lang.Object readResolve();
}

# ==================== Parcelable ====================
# Keep Parcelable implementations (used by MediaItem, etc.)
-keepclassmembers class * implements android.os.Parcelable {
    public static final android.os.Parcelable$Creator *;
}

# ==================== Home Widgets ====================
# Keep widget providers to prevent R8 from stripping them in release builds
-keep class com.sofian.furqaaan.FurqanWidgetProvider { *; }
-keep class com.sofian.furqaaan.ChallengesWidgetProvider { *; }
-keep class com.sofian.furqaaan.** { *; }

# ==================== Path Provider ====================
-keep class io.flutter.plugins.pathprovider.** { *; }
-dontwarn io.flutter.plugins.pathprovider.**

# ==================== CRITICAL: Prevent Class/Method Stripping ====================
# Keep all classes that use annotations (Flutter plugins use reflection)
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes InnerClasses
-keepattributes EnclosingMethod
-keepattributes RuntimeVisibleAnnotations
-keepattributes RuntimeInvisibleAnnotations

# Keep R8 from optimizing away interface implementations
-keep interface * { *; }

# Keep all methods that are called via reflection (Flutter plugin pattern)
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}

# Keep native libraries
-keep class * extends android.app.Service
-keep class * extends android.content.BroadcastReceiver

# Prevent stripping of callbacks and listeners
-keepclassmembers class * {
    void *Callback(...);
    void *Listener(...);
}
