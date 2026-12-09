# MediTurno

En este proyecto de Computación en la Nube (INFO8002, UTEM) presento una arquitectura en AWS para los 15 centros de MediTurno. En la demostración publico una landing con datos ilustrativos de agenda, ficha clínica y telemedicina.

## Material de mi evaluación

Explico la carga, el recorrido de una reserva y los costos en la [presentación](docs/presentacion.pdf). Para seguir el caso de Fonasa uso el [diagrama de arquitectura](docs/arquitectura.pdf). En la [guía de defensa y costos](docs/defensa-y-costos.pdf) detallo mis supuestos y cómo paso de los subtotales a los costos completos. Puedo consultar mi [guion de 20 minutos](docs/guion.md) o abrir la [versión en PDF](docs/demostracion.pdf).

Comparo dos cotizaciones de infraestructura para la misma demanda. Para calcular el costo operativo mensual sumo video, SMS y provisiones a cada subtotal. [A · São Paulo](https://calculator.aws/#/estimate?id=9954c65a7819bd6073a729850e9c4bbf5c9c967b) · [B · Virginia](https://calculator.aws/#/estimate?id=b54a7afa739eeafc5ad09ea8b727bd536fa3d518)

## Dónde compruebo cada versión

| Ambiente | Landing HTTPS | Comprobación de estado |
|---|---|---|
| Staging | [Ver staging](https://andruxxx123.github.io/mediturno/staging/) | [health de staging](https://andruxxx123.github.io/mediturno/staging/health) |
| Producción | [Ver producción](https://andruxxx123.github.io/mediturno/) | [health de producción](https://andruxxx123.github.io/mediturno/health) |

El pie muestra el SHA completo del commit desplegado. `/health` devuelve HTTP 200 y un JSON con `status` y `version`. En Pages las rutas son relativas a la base de cada ambiente.

## Ejecutar con Docker

Con Docker y Compose instalados, ejecuto este comando desde la raíz del repositorio.

```sh
docker compose up --build
```

Abro http://localhost:8080 y compruebo http://localhost:8080/health. Detengo la ejecución con Ctrl+C. `docker compose down` retira el contenedor local.

La primera etapa del Dockerfile usa Node para validar la versión y generar tres archivos estáticos. La segunda copia solo esos archivos a BusyBox y ejecuta httpd en el puerto 8080 con UID y GID 65534. El HEALTHCHECK usa wget dentro del contenedor. El contexto de construcción funciona por lista de inclusión. Compose monta el sistema de archivos en modo de solo lectura y quita las capacidades de Linux.

Con Node 24 ejecuto, en orden, `npm ci`, `npm run lint`, `npm test` y `npm run build`. La cobertura mide el módulo que genera el HTML versionado y la respuesta de salud. Siete pruebas comprueban contenido y contrato, incluida la reacción ante entradas inválidas. CI añade una prueba HTTP con la imagen real.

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

Las protecciones de `main` y `develop` exigen PR, check **Calidad** exitoso y rama actualizada. Se aplican a administradores. En esta evaluación individual la revisión humana ocurre en el environment **production**, donde mi cuenta figura como revisora y puede aprobar su propio despliegue. Staging admite develop y producción admite main. GitHub almacena estos ajustes en el repositorio.

La CI falla con menos de 70 % de cobertura en líneas, ramas o funciones, con vulnerabilidades altas o críticas en `npm audit` o Trivy, o con una imagen que no responde con la versión esperada. Dependabot revisa npm, Docker y GitHub Actions semanalmente. Cada merge reconstruye y verifica el SHA definitivo. El pipeline extrae de la imagen escaneada los archivos que entrega GitHub Pages. La plataforma clínica de la parte A requiere base de datos privada, cómputo y recuperación regional. La landing consiste en archivos públicos y aprovecha GitHub Pages gratuito.

Los dos ambientes comparten el dominio y el publicador de Pages. Cada uno tiene su ruta y su versión. Un despliegue a staging copia sus archivos a `public/staging`. Producción escribe los tres archivos de la raíz tras su aprobación. Un control de concurrencia serializa el publicador y conserva la versión vigente del otro ambiente. La rama técnica `site-state` registra el contenido verificado. El directorio `previous` de esa rama queda fuera del árbol publicado y contiene la versión de producción inmediatamente anterior.

Los jobs de PR tienen acceso de lectura. Para la publicación, GitHub emite un `GITHUB_TOKEN` temporal y una identidad OIDC con permisos de Pages. El repositorio no requiere tokens personales ni credenciales de AWS. Si el health check falla después de que Pages haya aceptado el artefacto, el job queda en rojo. Comparo el SHA público con `site-state` y reejecuto la publicación autorizada antes de promover otra versión.

## Demostración y rollback

1. Anoto la versión completa que devuelve producción en `/health` y el texto de la tarjeta que voy a cambiar.
2. Creo una rama `feature/*` desde `develop`. En `src/index.html` cambio «Medicina general» por «Consulta de medicina general», guardo el commit y abro un PR hacia `develop`.
3. Espero **Calidad**, fusiono y compruebo en staging el texto nuevo, el SHA del pie y la respuesta de salud. En producción todavía veo el texto anterior.
4. Abro el PR de `develop` a `main`, espero los checks y fusiono. En **Actions → Publicar** abro el run de `main`. Cuando llega a **Waiting**, pulso **Review deployments**, marco **production** y pulso **Approve and deploy**. Verifico el texto nuevo y el SHA de producción.
5. Inicio el cronómetro. En **Actions → Publicar → Run workflow** selecciono `main`, dejo marcada la recuperación y confirmo. Abro esa ejecución y vuelvo a aprobar **production**. El job usa los archivos de la versión anterior. Necesito dos versiones distintas publicadas con éxito en producción para hacer esta prueba.
6. Detengo el cronómetro cuando producción devuelve HTTP 200 y el SHA inicial. Muestro también el título recuperado. Si el navegador conserva una copia, recargo con Ctrl+F5. Para conservar la reversión en futuras publicaciones, incorporo después la corrección al código mediante otro PR.

En PowerShell consulto la respuesta real de ambos ambientes.

```powershell
curl.exe -i https://andruxxx123.github.io/mediturno/staging/health
curl.exe -i https://andruxxx123.github.io/mediturno/health
```

La meta de rollback es menos de cinco minutos, incluida mi aprobación. Como respaldo conservo la [ejecución de 40 segundos del repositorio de origen](https://github.com/andruxxX123/mediturno-nube/actions/runs/48220995065).

## Autoría y uso de IA

**Andrés Lugo**

Elegí el tema oscuro, creé este repositorio y aprobé publicaciones en GitHub. Usé OpenAI Codex para elaborar el diseño y los cálculos, implementar la landing y el pipeline, y preparar la presentación.
