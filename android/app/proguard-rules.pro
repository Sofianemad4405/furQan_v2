# ============================================================
# FurQan ProGuard Rules - Audio Libraries (Critical for Release)
# ============================================================
# These rules are REQUIRED for audio playback to work in release builds.
# Without these, R8 code shrinking removes classes needed by just_audio
# and audio_service, causing crashes in APK/AAB builds.

# ==================== ExoPlayer (used by just_audio) ====================
# Keep all ExoPlayer classes - the audio library uses reflection
-keep class com.google.android.exoplayer2.** { *; }
-dontwarn com.google.android.exoplayer2.**

# Keep ExoPlayer extension classes
-keep class com.google.android.exoplayer2.ext.** { *; }
-dontwarn com.google.android.exoplayer2.ext.**

# Media3 (newer ExoPlayer)
-keep class androidx.media3.** { *; }
-dontwarn androidx.media3.**

# ==================== just_audio ====================
-keep class com.ryanheise.just_audio.** { *; }
-dontwarn com.ryanheise.just_audio.**

# ==================== audio_service ====================
-keep class com.ryanheise.audioservice.** { *; }
-dontwarn com.ryanheise.audioservice.**

# Keep the audio service classes needed for media notification
-keep class android.support.v4.media.** { *; }
-keep class androidx.media.** { *; }

# ==================== Flutter Plugins Core ====================
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**

-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.plugins.**

# ==================== General Android Media ====================
# Required for background audio playback notification
-keep class android.media.session.** { *; }
-keep class android.media.MediaMetadata { *; }
-keep class android.media.Rating { *; }

# AudioAttributes for ExoPlayer
-keep class android.media.AudioAttributes { *; }
-keep class android.media.AudioAttributes$Builder { *; }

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

# ==================== Home Widgets ====================
# Keep widget providers to prevent R8 from stripping them in release builds
-keep class com.example.furqaaan.FurqanWidgetProvider { *; }
-keep class com.example.furqaaan.ChallengesWidgetProvider { *; }
