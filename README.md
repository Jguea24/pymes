# pymes

Flutter client MVVM para API Django REST (JWT).

## Stack

- dio
- flutter_secure_storage
- provider (ChangeNotifier)
- image_picker

## Configuracion de API

La app usa `API_BASE_URL` por `--dart-define` cuando lo envias.
Si no lo envias, usa defaults:

- Android emulador: `http://10.0.2.2:8000/api`
- Web en la misma PC (`localhost`): `http://127.0.0.1:8000/api`
- Web abierta por IP (`http://<IP_PC>:<PUERTO_WEB>`): `http://<IP_PC>:8000/api`

### Comandos recomendados

Backend Django accesible en red local:

```bash
python manage.py runserver 0.0.0.0:8000
```

Flutter Android emulator:

```bash
flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:8000/api
```

Flutter Web en esta PC:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000/api
```

Flutter Web para abrir desde otro dispositivo (misma red):

```bash
flutter run -d chrome --web-hostname=0.0.0.0 --web-port=8080 --dart-define=API_BASE_URL=http://<IP_DE_TU_PC>:8000/api
```

## Estructura

- `lib/core`: config, red, errores, storage
- `lib/data`: models, mappers, datasources, repositories impl
- `lib/domain`: entities, repositories (contratos), usecases
- `lib/presentation`: viewmodels y views

## Para dejarlo 100% exacto a tu backend

Pásame un JSON real (request + response) de estos endpoints:

- `POST /auth/login/`
- `POST /auth/refresh/`
- `GET /routes/`
- `POST /routes/`
- `GET /delivery-points/?route=<id>`
- `PATCH /delivery-points/<id>/update_status/`
- `POST /delivery-proofs/` (multipart)
- `GET /tracking/`
- `POST /tracking/`

Formato sugerido para cada endpoint:

```json
{
  "endpoint": "GET /routes/",
  "request": {
    "query": {},
    "body": null
  },
  "response_status": 200,
  "response_body": {}
}
```

Si tu backend usa errores tipo:

```json
{ "ok": false, "error": "...", "details": ... }
```

tambien enviame al menos 1 ejemplo real de error por endpoint critico.
