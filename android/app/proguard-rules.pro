# O libVLC chama estas classes a partir do código nativo (JNI): o R8 não
# pode removê-las nem mudar-lhes o nome.
-keep class org.videolan.libvlc.** { *; }
