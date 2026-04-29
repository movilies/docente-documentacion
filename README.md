
# OpenAPI Mockoon Mock Server — Docker Template

> Plantilla lista para usar que levanta un servidor mock de APIs REST en minutos, usando **Mockoon CLI**, **Nginx** y **Docker**. Define tus endpoints en archivos YAML modulares (OpenAPI 3.1) y obtén respuestas simuladas automaticamente — sin escribir codigo de backend.

Ideal para:
- Desarrollo frontend desacoplado del backend
- Pruebas de integracion sin depender de servicios externos
- Compartir contratos de API con el equipo desde el primer dia
- Proyectos Flutter, React, Angular, Vue o cualquier cliente HTTP

---

## Requisitos previos

### Con Docker *(recomendado)*
- [Docker Desktop](https://www.docker.com/) instalado y **ejecutandose**
- [Docker Compose](https://docs.docker.com/compose/) (incluido en Docker Desktop)

### Sin Docker
- [Node.js](https://nodejs.org/) v18 o superior
- Mockoon CLI: `npm install -g @mockoon/cli @apidevtools/swagger-cli`

---

## Levantar el servidor

### Opcion A — Con Docker *(recomendado)*

Incluye Nginx, CORS automatico, Swagger UI y hot reload.

**Primera vez** (o tras cambios en `Dockerfile` / `nginx.conf.template` / `start.sh`):
```bash
docker-compose up --build --watch
```

**Veces siguientes:**
```bash
docker-compose up --watch
```

> El flag `--watch` activa la recarga automatica: cada vez que guardes un archivo en `open-api/`, el contenedor se reinicia solo.

> Para cambiar el puerto (por defecto `8090`), edita la linea `"8090:80"` en `docker-compose.yaml` — el primer numero es el puerto de tu maquina.

**Detener:**
```bash
docker-compose down
```

---

### Opcion B — Sin Docker *(modo rapido)*

Solo requiere Node.js y Mockoon CLI. No incluye Nginx ni Swagger UI.

**Instalar dependencias** (una sola vez):
```bash
npm install -g @mockoon/cli @apidevtools/swagger-cli
```

**Generar el bundle** (resuelve los `$ref` externos):
```bash
npm run generate:docente
```

**Levantar el mock:**
```bash
mockoon-cli start --data open-api/docente/docente-mockoon.json --port 3021
```

**Detener:** `Ctrl + C`

---

## URLs disponibles

### Con Docker

| Recurso | URL |
|---|---|
| Swagger UI (documentacion completa) | `http://localhost:8090` |
| API Docente — Mockoon | `http://localhost:8090/mockoon/docente/` |
| Health check | `http://localhost:8090/ping` |

> En Swagger UI puedes cambiar el servidor activo desde el dropdown **Servers**.

### Sin Docker

| Recurso | URL |
|---|---|
| API Docente mock | `http://127.0.0.1:3021/` |
| API Ejemplo mock | `http://127.0.0.1:3022/` |

> Sin Docker los endpoints se acceden directamente segun el entorno Mockoon (ej. `http://127.0.0.1:3021/auth/login`).

---

## Estructura del proyecto

```
contratos-api-mocks-main/
├── open-api/
│   ├── docente/
│   │   ├── api-docente.yaml          # Esqueleto principal (solo $ref)
│   │   ├── api-docente.json          # Bundled JSON (generado, versionado)
│   │   ├── docente-mockoon.json      # Entorno Mockoon con reglas por endpoint
│   │   ├── auth/
│   │   │   └── login/
│   │   │       ├── path.yaml
│   │   │       ├── schemas/
│   │   │       │   ├── CreditosResponse.yaml
│   │   │       │   ├── Asignatura.yaml
│   │   │       │   └── ErrorResponse.yaml
│   │   │       ├── parameters/
│   │   │       │   └── idEstudiante.yaml
│   │   │       ├── data/                # Datos puros por codigo de respuesta
│   │   │       │   ├── data-200.json
│   │   │       │   ├── data-400.json
│   │   │       │   ├── data-401.json
│   │   │       │   ├── data-404.json
│   │   │       │   └── data-500.json
│   │   │       └── responses/           # Wrappers YAML (summary + $ref a data/)
│   │   │           ├── response-200.yaml
│   │   │           ├── response-400.yaml
│   │   │           ├── response-401.yaml
│   │   │           ├── response-404.yaml
│   │   │           └── response-500.yaml
│   │   └── informacion-general/
│   │       └── periodos/
│   │           ├── path.yaml
│   │           ├── schemas/
│   │           ├── examples/
│   │           └── (sin autenticacion)
│   └── ejemplo/
│       ├── api-ejemplo.yaml             # Plantilla de referencia
│       └── api-ejemplo.json             # Bundled JSON (generado, versionado)
├── public/
│   └── index.html                       # Swagger UI
├── package.json                         # Scripts de generacion
├── Dockerfile                           # Imagen: Node 18 Alpine + Nginx + Mockoon CLI
├── docker-compose.yaml                  # Orquestacion y Watch mode
├── nginx.conf.template                  # Proxy inverso (puerto 8090 → Mockoon)
└── start.sh                             # Bundle + inicio de Mockoon al arrancar
```

---

## Mockoon: reglas por endpoint

Cada API puede tener un archivo de entorno Mockoon (ej. `docente-mockoon.json`) que define reglas condicionales por endpoint.

**Ventajas de Mockoon:**

| Caracteristica | Soporte |
|---|---|
| Respuesta estatica | Si |
| Respuesta dinamica (`faker`) | Si |
| Reglas condicionales | Si |
| Latencia configurable | Si |

**Reglas configuradas en `docente-mockoon.json`:**

| Endpoint | Condicion | Respuesta |
|---|---|---|
| `POST /auth/login` | Credenciales validas | 200 con token |
| `POST /auth/login` | Credenciales invalidas | 401 |

**Para editar las reglas:** modifica `open-api/docente/docente-mockoon.json` y guarda — Watch mode reinicia el contenedor automaticamente.

**Para agregar un nuevo entorno Mockoon** (nueva seccion o API):
1. Crea el archivo `.json` en la carpeta de la API (ej. `open-api/notas/notas-mockoon.json`)
2. Agrega en `start.sh`: `mockoon-cli start --data apis/notas/notas-mockoon.json --port 3023 --hostname 127.0.0.1 &`
3. Agrega la ruta en `nginx.conf.template` apuntando al puerto asignado
4. Reconstruye: `docker-compose up --build --watch`

---

## Flujo: editar una respuesta

1. Abre el archivo de ejemplo correspondiente, por ejemplo:
   `open-api/docente/auth/login/data/data-200.json`
2. Edita el JSON con los datos reales que esperas del backend
3. Guarda — Watch mode reinicia el contenedor automaticamente

> Cada codigo de respuesta tiene su propio archivo en `data/`. Mockoon usa el body definido en `docente-mockoon.json` para las respuestas dinamicas.

---

## Flujo: generar JSON bundled

Los archivos `.yaml` son la **fuente de verdad**. Los `.json` son versiones bundled (sin `$ref`) utiles para Postman, Insomnia o codegen.

**Instalar dependencias** (una sola vez):
```bash
npm install
```

```bash
# Generar JSON para API Docente
npm run generate:docente

# Generar todas las APIs
npm run generate:all
```

> Al iniciar el contenedor Docker, `start.sh` ejecuta automaticamente el bundle para generar los `.bundled.yaml` que usa Mockoon internamente.

---

## Agregar una nueva API

Cada API vive en su propia carpeta dentro de `open-api/` y usa un puerto interno unico.

**1. Crea la carpeta y el archivo YAML:**
```
open-api/
└── notas/
    ├── api-notas.yaml          # Esqueleto principal
    └── [seccion]/
        └── [endpoint]/
            ├── path.yaml
            ├── schemas/
            ├── parameters/
            └── examples/
```

**2. Agrega el paso de bundle en `start.sh`:**
```sh
swagger-cli bundle apis/notas/api-notas.yaml \
  -o apis/notas/api-notas.bundled.yaml -t yaml
```

**3. Crea el entorno Mockoon** `open-api/notas/notas-mockoon.json` con los endpoints y reglas.

**4. Agrega Mockoon en `start.sh`** — puerto siguiente disponible:
```sh
# Puerto 3021 → api-docente
# Puerto 3022 → api-ejemplo
# Puerto 3023 → api-notas  <--- nuevo
mockoon-cli start --data apis/notas/notas-mockoon.json --port 3023 --hostname 127.0.0.1 &
```

**5. Agrega la ruta en `nginx.conf.template`:**
```nginx
location /mockoon/notas/ {
    proxy_pass http://127.0.0.1:3023/api/;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
}
```

**6. Agrega el YAML en `public/index.html`** para que aparezca en Swagger UI:
```js
{ name: "Notas", url: "/apis/notas/api-notas.bundled.yaml" }
```

**7. Agrega el script en `package.json`:**
```json
"generate:notas": "swagger-cli bundle open-api/notas/api-notas.yaml -o open-api/notas/api-notas.json -t json"
```

**8. Reconstruye el contenedor:**
```bash
docker-compose up --build --watch
```

---

## Extensiones recomendadas para VS Code

- [OpenAPI (Swagger) Editor](https://open-vsx.org/extension/42Crunch/vscode-openapi)
- [Swagger Viewer](https://open-vsx.org/extension/arjun/swagger-viewer)

---

## Comandos utiles

```bash
# Levantar servidor con hot reload
docker-compose up --build --watch

# Detener contenedor
docker-compose down

# Generar JSON bundled (todas las APIs)
npm run generate:all

# Generar JSON bundled (API especifica)
npm run generate:docente
```
