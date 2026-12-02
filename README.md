# NAVI

App móvil en Flutter para un cafetería/MiPyME: menú, carrito, pedidos, perfil y autenticación, conectada a un backend propio (NAVI-web).

## Requisitos previos

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (canal stable, Dart ^3.10.1)
- Android Studio o VS Code con los plugins de Flutter/Dart
- Un emulador de Android/iOS o dispositivo físico
- El backend NAVI-web corriendo (ver sección "Backend")
- Un proyecto de Firebase (para autenticación y notificaciones)

## Clonar el proyecto

```powershell
git clone https://github.com/AbrilHerrera-svg/Navi-Cafe.git
cd Navi-Cafe
```

## Instalar dependencias

```powershell
flutter pub get
```

## Configurar variables de entorno

El repo no incluye credenciales (por seguridad). Hay que crear los archivos localmente a partir de los ejemplos:

1. Copia `.env.example` a `.env` y llena los valores con los datos de tu proyecto de Firebase (Firebase Console → Configuración del proyecto):

   ```powershell
   Copy-Item .env.example .env
   ```

2. Descarga `google-services.json` desde Firebase Console (Android) y colócalo en `android/app/google-services.json`.

3. Si usas iOS, descarga `GoogleService-Info.plist` desde Firebase Console y colócalo en `ios/Runner/GoogleService-Info.plist`.

Sin estos archivos la app compila pero el login y las notificaciones no van a funcionar.

## Backend

La app consume el backend **NAVI-web** (Express) en `http://localhost:3000`. Clónalo por separado (pide el link del repo si no lo tienes) y levántalo siguiendo su propio README antes de correr la app:

```powershell
cd ..
git clone <url-del-repo-NAVI-web>
cd NAVI-web
npm install
npm start
```

La URL base que usa la app está definida en [lib/services/configuracion_api.dart](lib/services/configuracion_api.dart):

- Emulador de Android → `http://10.0.2.2:3000` (ya configurado, no necesitas tocarlo)
- Dispositivo físico en la misma red → cambia la URL por la IP local de tu computadora, ej. `http://192.168.1.50:3000`

## Ejecutar la app

Con el backend corriendo y el emulador/dispositivo conectado:

```powershell
flutter run
```

## Estructura del proyecto

```
lib/
  models/       # Modelos de datos (fromJson/toJson)
  screens/      # Pantallas, agrupadas por feature (auth, carrito, home, pedidos, perfil)
  services/     # Comunicación con el backend/API y Firebase
  widgets/      # Widgets reutilizables
```

## Contribuir

Este proyecto se trabaja en equipo usando ramas y Pull Requests. El flujo completo está en [CONTRIBUTING.md](CONTRIBUTING.md).
