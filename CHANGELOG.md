# Changelog

Todos los cambios notables de este proyecto serán documentados aquí.
El formato está basado en [Keep a Changelog](https://keepachangelog.com/es/1.0.0/).

---

## [1.0.0] - 2026-04-10

### Agregado
- Endpoint `GET /creditos` con autenticación Bearer JWT
- Respuestas documentadas: `200`, `400`, `401`, `404`, `500`
- Schemas con campos `required`, `format` y validaciones `minLength` / `minimum`
- Servidor mock local (`localhost:8090`) y servidor backend real (producción)
- Swagger UI disponible en `http://localhost:8090`
- Soporte Docker Compose Watch para recarga automática al modificar YAMLs
- Archivos `.gitignore` y `.dockerignore`
