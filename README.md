# pymes

Flutter client MVVM para API Django REST (JWT).

## Stack

- dio
- flutter_secure_storage
- provider (ChangeNotifier)
- image_picker

## Base URL

- Android emulador: `http://10.0.2.2:8000/api`
- Web/Desktop: `http://127.0.0.1:8000/api`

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

también envíame al menos 1 ejemplo real de error por endpoint crítico.
