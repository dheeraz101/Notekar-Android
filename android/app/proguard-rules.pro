# Flutter Wrapper Proguard Rules

-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.provider.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep native plugin classes
-keep class dev.flutter.plugins.** { *; }

# Flutter Play Store split / deferred components (ignore warnings for unused Play Core SDK)
-dontwarn com.google.android.play.core.**

# NoteKar Native App Entrypoints & Annotations
-keep class app.notekar.notekar.**Activity { *; }
-keep class app.notekar.notekar.**Service { *; }
-keep class app.notekar.notekar.**Receiver { *; }
-keep class app.notekar.notekar.**Provider { *; }
-keep class app.notekar.notekar.**TileService { *; }
-keep @androidx.annotation.Keep class * { *; }
-keepclassmembers class * {
    @androidx.annotation.Keep *;
}

# Preserve stack trace attributes for crash diagnostics
-keepattributes SourceFile,LineNumberTable

# R8 Full-Mode Keep Rules (Isar, CameraX, Media3, ML Kit)
-keep class io.isar.** { *; }
-dontwarn io.isar.**
-keep class androidx.camera.** { *; }
-dontwarn androidx.camera.**
-keep class androidx.media3.** { *; }
-dontwarn androidx.media3.**
-keep class com.google.mlkit.** { *; }
-dontwarn com.google.mlkit.**
