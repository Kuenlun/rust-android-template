# Propagated to every app that depends on :core so the UniFFI runtime survives
# R8 shrinking even if the consumer forgets to add these rules themselves.

# UniFFI's generated bindings call into JNI/JNA reflectively; both packages
# must stay reachable.
-keep class uniffi.** { *; }
-keep class com.sun.jna.** { *; }
-keep class * implements com.sun.jna.* { *; }

# JNA's desktop JAR references AWT/Swing classes that don't ship on Android.
# Silencing the warnings is safe because those code paths never execute here.
-dontwarn java.awt.**
-dontwarn javax.swing.**
-dontwarn java.beans.**
