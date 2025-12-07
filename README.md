# Paquexpress OSM + MySQL

Este ZIP contiene:

- `backend/` API en FastAPI con MySQL.
- `mobile_app/` app Flutter con mapa OSM, login de Tomas y captura de foto.

## 1. Backend (MySQL + FastAPI)

1. Crea la base de datos en MySQL:

   ```sql
   SOURCE models.sql;
   ```

   (Dentro del cliente de MySQL, estando en la carpeta `backend`).

2. Edita `backend/database.py` y pon tu contraseña real de MySQL (`tu_password`).

3. En consola PowerShell / CMD:

   ```bash
   cd backend
   python -m venv venv
   venv\Scripts\activate
   pip install -r requirements.txt
   uvicorn main:app --reload --port 8001
   ```

   La API queda en: http://127.0.0.1:8001

Usuario de prueba en BD:
- usuario: `tomas`
- contraseña: `123456`

## 2. App Flutter (Web con Chrome)

1. Abre otra consola y ve a `mobile_app`:

   ```bash
   cd mobile_app
   flutter create .   # solo la primera vez, para agregar web/android/ios
   flutter pub get
   flutter run -d chrome
   ```

2. En el login ingresa:

   - Usuario: `tomas`
   - Contraseña: `123456`

3. Verás la lista de paquetes asignados. Al tocar uno:
   - Se abre un mapa OSM (OpenStreetMap) con:
     - Marcador rojo = dirección del paquete.
     - Marcador azul = tu ubicación actual (si das permiso al navegador).
   - Puedes tomar una foto de evidencia.
   - Al presionar **"PAQUETE ENTREGADO"** se envía:
     - ID del paquete
     - ID del agente
     - Foto
     - Latitud y longitud
     - Se guarda en la tabla `deliveries` en MySQL.
