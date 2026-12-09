# MediTurno

Landing académica para la red de 15 centros del caso INFO8002, UTEM. Presenta la agenda, la ficha clínica y la telemedicina. La única información de salud que aparece en la demo es ilustrativa.

| Ambiente | Landing HTTPS | Comprobación de estado |
|---|---|---|
| Staging | [Ver staging](https://andruxxx123.github.io/mediturno-nube/staging/) | [health de staging](https://andruxxx123.github.io/mediturno-nube/staging/health) |
| Producción | [Ver producción](https://andruxxx123.github.io/mediturno-nube/) | [health de producción](https://andruxxx123.github.io/mediturno-nube/health) |

El pie muestra el SHA completo del commit desplegado. `/health` devuelve HTTP 200 y un JSON con `status` y `version`. En Pages las rutas son relativas a la base de cada ambiente.

## Ejecutar con Docker

Desde la raíz del repositorio, con Docker y Compose instalados:

```sh
docker compose up --build
```

Abre http://localhost:8080 y http://localhost:8080/health. Detén la ejecución con Ctrl+C. `docker compose down` retira el contenedor local.

La primera etapa del Dockerfile usa Node para validar la versión y generar tres archivos estáticos. La segunda copia solo esos archivos a BusyBox y ejecuta httpd en el puerto 8080 con UID y GID 65534. El HEALTHCHECK usa wget dentro del contenedor. El contexto de construcción funciona por lista de inclusión. Compose monta el sistema de archivos en modo de solo lectura y quita las capacidades de Linux.

Con Node 24, la ruta de desarrollo es `npm ci`, `npm run lint`, `npm test` y `npm run build`. La cobertura mide el módulo que genera el HTML versionado y la respuesta de salud. Siete pruebas comprueban contenido y contrato, incluida la reacción ante entradas inválidas. CI añade una prueba HTTP con la imagen real.

## Flujo de entrega

```mermaid
flowchart TD
  F[feature/*] --> D[Pull request a develop]
  D --> C1[Lint, pruebas y cobertura, auditoría, build, Trivy y prueba HTTP]
  C1 --> M1[Merge a develop]
  M1 --> S[Staging automático]
  S --> H1[HTTP 200 y SHA correcto]
  H1 --> P[Pull request de develop a main]
  P --> C2[Mismos checks obligatorios]
  C2 --> M2[Merge a main]
  M2 --> G[Aprobación manual en production]
  G --> R[Producción]
  R --> H2[HTTP 200 y SHA correcto]
```

Las protecciones de `main` y `develop` exigen PR, check **Calidad** exitoso y rama actualizada. Se aplican a administradores. En esta evaluación individual la revisión humana ocurre en el environment **production**, con Andrés como revisor y autoaprobación permitida. Staging admite develop y producción admite main. GitHub almacena estos ajustes en el repositorio.

La CI falla con menos de 70 % de cobertura en líneas, ramas o funciones, con vulnerabilidades altas o críticas en `npm audit` o Trivy, o con una imagen que no responde con la versión esperada. Dependabot revisa npm, Docker y GitHub Actions semanalmente. Cada merge reconstruye y verifica el SHA definitivo. El pipeline extrae de la imagen escaneada los archivos que entrega GitHub Pages. La plataforma clínica de la parte A requiere base de datos privada, cómputo y recuperación regional. La landing consiste en archivos públicos y aprovecha GitHub Pages gratuito.

Los dos ambientes comparten el dominio y el publicador de Pages. Cada uno tiene su ruta y su versión. Un despliegue a staging copia sus archivos a `public/staging`. Producción escribe los tres archivos de la raíz tras su aprobación. Un control de concurrencia serializa el publicador y conserva la versión vigente del otro ambiente. La rama técnica `site-state` registra el contenido verificado. El directorio `previous` de esa rama queda fuera del árbol publicado y contiene la versión de producción inmediatamente anterior.

Los jobs de PR tienen acceso de lectura. Para la publicación, GitHub emite un `GITHUB_TOKEN` temporal y una identidad OIDC con permisos de Pages. El repositorio no requiere tokens personales ni credenciales de AWS. Si el health check falla después de que Pages haya aceptado el artefacto, el job queda en rojo. Contrasta el SHA público con `site-state` y reejecuta la publicación autorizada antes de promover otra versión.

## Demostración y rollback

1. Anota el SHA que devuelve producción. Abre Actions y los dos ambientes en pestañas separadas.
2. Crea una rama real desde develop actualizado, por ejemplo `feature/aviso-telemedicina`. Cambia en `src/index.html` el título «Medicina general» por «Consulta de medicina general». Haz commit, push y PR a develop.
3. Muestra el check Calidad, haz merge y abre staging. Comprueba el texto nuevo y el SHA en el pie. Contrasta con producción.
4. Abre el PR de develop a main. Después de Calidad, haz merge. En **Actions → Publicar → Review deployments** selecciona **production → Approve and deploy**. Comprueba el cambio y el SHA en la URL de producción.
5. Inicia el cronómetro. En **Actions → Publicar → Run workflow** elige **main** y deja activada la opción de rollback. Aprueba **production** inmediatamente. El job usa la copia anterior, omite el build y comprueba el SHA recuperado por HTTPS. Se requieren dos versiones de producción publicadas para tener una versión anterior.
6. Abre producción con `?v=SHA` para evitar una página en caché y comprueba el texto original. Verifica que `/health` devuelve exactamente el SHA anotado en el paso 1. Detén el cronómetro. Objetivo de evaluación: menos de cinco minutos. Registra la duración observada y el enlace al run. Para alinear el código con el sitio, revierte después el cambio visible mediante otro PR.

Reserva 2 minutos para repositorio y pipeline, 3 para staging, 3 para producción y 2 para rollback. La primera mitad de la exposición dura 10 minutos. Los tiempos de cola de Actions y la propagación de Pages varían. Como respaldo, la [ejecución de rollback del 9 de diciembre](https://github.com/andruxxX123/mediturno-nube/actions/runs/48220995065) recuperó la versión anterior en 40 segundos, desde la orden hasta la verificación de salud.

## Autoría y uso de IA

Estudiante: Andrés Lugo. Se utilizó OpenAI Codex para proponer la arquitectura, preparar cálculos y material de defensa, implementar la landing y automatizar las pruebas y el despliegue. El historial distingue los commits realizados con esa asistencia. La defensa individual, la aprobación manual y la explicación de las decisiones corresponden al estudiante.

