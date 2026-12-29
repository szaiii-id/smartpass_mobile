# Project-specific R8/ProGuard rules.
#
# The Flutter engine and most plugin AARs ship their own consumer rules, so
# this file should stay small. Add a keep rule only when a release build or a
# runtime crash proves that a class is reached through reflection.
#
# Useful commands while diagnosing:
#   flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
#   adb logcat | grep -i "ClassNotFoundException\|NoSuchMethod"

# Keep annotations: serializers in plugins often read them at runtime.
-keepattributes *Annotation*

# sqflite_sqlcipher loads the SQLCipher native bridge by class name.
-keep class net.sqlcipher.** { *; }
