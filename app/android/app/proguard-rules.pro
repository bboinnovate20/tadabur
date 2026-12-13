# Called from Dart by name over JNI (lib/native/android_bridge.dart).
-keep class com.tadaburr.app.AppBridge { public static *; }

# WorkManager (through the Quran Lab SDK) opens its Room database by name.
# Room 2.5's own rule keeps the class but, under R8's full mode, not its
# constructor: without this the release app crashes as it starts.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
