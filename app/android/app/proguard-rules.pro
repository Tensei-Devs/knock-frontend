# Reglas de R8 para el build de release (KNOCK-297). Flutter y sus plugins traen sus propias reglas de consumo; aquí
# solo van las que el build de la app necesita además.

# Flutter menciona las clases de «deferred components» de Play Core aunque la app no las usa.
-dontwarn com.google.android.play.core.**

# Conservar números de línea para los reportes de fallos, sin conservar el nombre del archivo fuente.
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile
