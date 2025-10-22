# AmpiGames - Anotador de Juegos (Flutter)

Proyecto preparado para compilar AmpiGames (tema claro, acentos naranjas) con:
- Añadir hasta 20 jugadores
- Sumar puntajes acumulables
- Guardar partidas con nombre y cargarlas después
- Ícono circular incluido (assets/icon.png)

## Qué hay en este ZIP
- `pubspec.yaml`
- `lib/main.dart`
- `assets/icon.png` (tu ícono circular)
- `README.md` (este archivo)

## Cómo completar el proyecto y generar el APK
> Nota: Para que la carpeta `android/` quede completa y puedas compilar el APK, si todavía no la tenés generada, ejecutá `flutter create .` en la carpeta del proyecto. Luego seguí los pasos abajo.

1. Abri una terminal en la carpeta del proyecto.
2. Ejecutá:
   - `flutter pub get`
   - (Opcional, para generar íconos de launcher automáticamente) `flutter pub run flutter_launcher_icons:main`
     - Esto tomará `assets/icon.png` y generará los iconos nativos en `android/` y `ios/` (si ya tenés `android/`, se aplicará ahí).
3. Para compilar APK release listo para instalar:
   - `flutter build apk --release`
   - El APK quedará en `build/app/outputs/flutter-apk/app-release.apk`

## Notas importantes
- Si `flutter create .` sobrescribe archivos, asegurate de reemplazar **solo** `lib/main.dart` y `pubspec.yaml` por los incluidos aquí, y mantener el resto de la estructura que `flutter create` genera.
- Si querés que yo genere el APK firmado por vos (requiere que me compartas la clave keystore —no es recomendable compartirla públicamente—), puedo darte pasos para firmarlo localmente o ayudarte a firmarlo en tu máquina.