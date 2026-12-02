# Instalación y ejecución

## Requisitos

| Para | Se necesita |
|---|---|
| Todo | Flutter 3.47 o posterior (Dart 3.13) |
| Web | Google Chrome |
| Android | Android Studio o Android SDK, y un emulador o teléfono con depuración USB |
| Pruebas de reglas | Firebase CLI, Java 21 y Python 3 |

Comprobar el entorno con `flutter doctor`. Si faltan licencias de Android: `flutter doctor --android-licenses`.

## Preparar

Desde la carpeta del proyecto:

```bash
flutter pub get
```

## Ejecutar en la web

```bash
flutter run -d chrome
```

La cámara en el navegador solo funciona en `localhost` o en un sitio con HTTPS.

## Ejecutar en Android

```bash
flutter emulators                      # lista los emuladores
flutter emulators --launch <id>
flutter devices                        # muestra el identificador del equipo
flutter run -d <dispositivo>
```

La primera compilación descarga componentes y tarda varios minutos.

## Modo de demostración

Usa datos de ejemplo en memoria, sin servidor. Los cambios se pierden al cerrar.

```bash
flutter run -d chrome --dart-define=DEMO=true
```

Responsable: `responsable@aqualuz.test`, contraseña `demo1234`.

## Generar versiones

```bash
flutter build web          # resultado en build/web
flutter build apk          # resultado en build/app/outputs/flutter-apk
```

El APK se firma con la clave de depuración; no está preparado para publicarse en una tienda.

## Publicar

La web está en <https://aqualuz-campus.web.app> (Firebase Hosting):

```bash
flutter build web
firebase deploy --only hosting
```

Para Android, generar el APK y adjuntarlo a una release:

```bash
flutter build apk --release
```

En el teléfono hay que permitir la instalación de apps de origen desconocido.

## Comprobaciones

```bash
flutter analyze
flutter test
firebase emulators:exec --only auth,firestore "python tool/probar_reglas.py"
python tool/evidencias.py                                   # las tres, guardando salidas
flutter test tool/capturas_test.dart --update-goldens       # capturas
```

## Responsables

En la consola del proyecto de Firebase:

1. **Authentication → Usuarios → Agregar usuario**, con correo y contraseña. Copiar su UID.
2. **Firestore → Datos**: en la colección `responsables`, crear un documento cuyo identificador sea ese UID, con un campo `nombre`.

La contraseña se comparte por un medio privado.

## Usar otro proyecto de Firebase

1. Crear el proyecto y habilitar en Authentication los proveedores **Anónimo** y **Correo y contraseña**.
2. Ejecutar `firebase login` y `flutterfire configure` (instalar antes con `dart pub global activate flutterfire_cli`).
3. Ajustar el proyecto en `.firebaserc` y la región en `firebase.json`.
4. Publicar las reglas: `firebase deploy --only firestore --project <id-del-proyecto>`.
5. Crear los responsables.

## Problemas frecuentes

| Problema | Solución |
|---|---|
| El Android SDK está en una ruta con espacios | Crear un enlace a una ruta sin espacios e indicarla con `flutter config --android-sdk <ruta>` |
| Kotlin falla con «Could not close incremental caches» | El proyecto ya incluye `kotlin.incremental=false`; ejecutar `flutter clean` y compilar de nuevo |
| Error de permisos al reportar | Verificar que las reglas publicadas coincidan con `firestore.rules` y que el inicio anónimo esté habilitado |
| El responsable no puede entrar | El identificador del documento en `responsables` debe ser exactamente el UID |
| La cámara no abre | Revisar el permiso del navegador o de Android y pulsar **Reintentar** |
| Un paquete nuevo no funciona al recargar | Detener la app y volver a ejecutar `flutter run` |
