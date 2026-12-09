# Mi guion de defensa de MediTurno

## Antes de empezar

Abro la presentación, el diagrama, las dos cotizaciones, el repositorio en la rama develop, Pull requests, Actions, staging y producción. Inicio sesión con mi cuenta revisora y dejo PowerShell y un cronómetro a mano. Verifico que la tarjeta de producción dice «Medicina general». Si uso otro cambio visible, anoto exactamente el texto anterior y el nuevo. Compruebo la conexión y que el último despliegue de producción terminó en verde.

En PowerShell ejecuto `curl.exe -i https://andruxxx123.github.io/mediturno/health`. Compruebo HTTP 200 y status "ok". Copio la versión completa al Bloc de notas con la etiqueta «SHA inicial». Compruebo que coincide con el pie de la landing. Así sabré si el rollback recuperó la versión correcta.

## 0–2 min · El caso y la carga

«Presento MediTurno para 15 centros de salud, 80.000 pacientes y 600 profesionales. Dimensiono la reserva y el video por separado. Las 6.000 reservas diarias son un dato del caso. Si concentro la demanda en 12 horas, obtengo 500 reservas por hora. El lunes de 8 a 9 esa cifra se multiplica por diez. Con diez solicitudes HTTP por reserva calculo 5.000 × 10 / 3.600 = 13,89 solicitudes por segundo. Para probar la capacidad exijo 18,1 por segundo con una zona fuera de servicio.»

Señalo la lámina 2. «Con un SLA mensual de 99,9 %, en 30 días dispongo de 43,2 minutos de indisponibilidad. Si pierdo la región, el objetivo de recuperación es una hora y el máximo de datos expuestos es de 15 minutos.»

## 2–6 min · Una reserva, incluso cuando falla Fonasa

Sigo el diagrama con el cursor. «La solicitud HTTPS llega al balanceador. Una tarea Fargate confirma en PostgreSQL el cupo, la reserva y un evento de cobro en una sola transacción. Solo entonces el paciente recibe su identificador. Un consumidor procesa el bono desde SQS. Si Fonasa tarda o pierde la respuesta, la reserva queda pendiente de pago. Antes de reintentar consulto el estado de la operación. Así evito perder la hora o cobrar dos veces.»

«Para las 300 consultas de telemedicina diarias propongo Chime SDK. Delego los medios y el escalado de video. MediTurno sigue a cargo de autorizar quién entra en cada sala. Para las fichas uso roles de mínimo privilegio, subredes privadas, TLS y cifrado con KMS. Cada lectura exige una relación asistencial y registra quién accedió, a qué ficha y cuándo. La bitácora se archiva con Object Lock.»

«Prefiero São Paulo porque la mediana TCP observada fue 62,8 ms, frente a 127,3 ms en Virginia. El modelo de zonas independientes da 99,93 % al incluir balanceador y base. En Virginia mantengo una réplica. En el plan de desastre destino 10 min a detección y cercado, 15 a promoción e infraestructura, 15 a verificar y 10 a conmutar: 50 min proyectados. Vigilo el rezago y bloqueo nuevas escrituras si llega a 10 min. Para acreditar estos tiempos en una plataforma clínica necesitaría un simulacro.»

## 6–10 min · Costos y decisión

Abro las dos cotizaciones desde la lámina 7. «Comparo la misma demanda en dos regiones. En un mes normal, sin recuperación regional, A cuesta USD 1.498,51 y B USD 1.270,46. Cuatro lunes peak elevan los totales a USD 1.518,95 y 1.290,90. La recuperación agrega USD 146,63 y 193,70 al mes, respectivamente.»

«El enlace A muestra USD 835,13 de infraestructura. Al subtotal le sumo USD 612 por 360.000 minutos-participante de video, USD 205,05 por 3.960 SMS y USD 13,40 en provisiones. Así llego a USD 1.665,58 con peak y recuperación. Para B obtengo USD 1.484,60. Con 198.000 reservas, A cuesta USD 0,00841 por reserva. Doce meses equivalentes suman USD 19.986,96, frente al presupuesto anual de USD 30.000.»

«Para bajar costos evaluaría SMS según preferencia, Fargate en ARM y archivo de auditorías antiguas. Mediría, en ese orden, ausentismo, rendimiento y tiempo de recuperación de registros.» Paso a la demo a los diez minutos. Dejo el desglose por servicio en la lámina 10 para las preguntas.

## 10–12 min · Qué voy a publicar

Abro Dockerfile y .github/workflows/ci.yml. «La plataforma clínica es el diseño de AWS. Lo que voy a desplegar en vivo es la landing pública. Node genera los archivos en una etapa y BusyBox los sirve en otra con el usuario 65534. HEALTHCHECK consulta /health. El pipeline prueba la imagen, la escanea y extrae de ella los mismos archivos que recibe GitHub Pages.»

Muestro la protección de main y develop. «Un PR tiene que pasar Calidad. El check ejecuta ESLint, siete pruebas con umbral del 70 %, auditoría, build Docker, escaneo Trivy y prueba HTTP. El pie y /health muestran qué versión llegó realmente.»

## 12–15 min · Cambio visible y staging

1. Abro Code y selecciono develop. Desde el selector creo feature/titulo-consulta partiendo de develop. Si ya existe, uso otro nombre dentro de feature/. Confirmo arriba el nombre de mi rama.
2. Abro src/index.html y pulso el lápiz. Busco `<h2>Medicina general</h2>` y cambio solo el texto interior a «Consulta de medicina general». En Commit changes escribo «Aclara el título de la consulta» y confirmo en mi rama.
3. En Pull requests → New pull request elijo base develop a la izquierda y compare mi feature a la derecha. Reviso Files changed, creo el PR y abro Checks → Calidad. Cuando esté verde, pulso Merge pull request → Confirm merge.
4. En Actions → Publicar abro la ejecución de develop con el SHA del merge. Espero el verde de Publicar ambiente. En /staging/ muestro el título nuevo y su SHA. Compruebo en producción que aún aparece el título anterior. «Esta separación me permite revisar un cambio antes de exponerlo al público.»

## 15–18 min · Promoción y aprobación

1. Creo otro PR. Esta vez elijo base main y compare develop. Espero Calidad y fusiono con Create a merge commit. Si GitHub exige Update branch, actualizo la rama y espero los checks de la nueva revisión.
2. En Actions → Publicar abro la ejecución nueva de main para ese merge. Cuando Publicar ambiente muestre Waiting, pulso Review deployments, marco la casilla production y pulso Approve and deploy. «Con este clic autorizo que esta revisión concreta llegue a producción.»
3. Espero el check verde. En producción muestro el título nuevo y comparo el SHA del pie y /health con el merge de main. Puede ser distinto del SHA de staging. Guardo el enlace a la ejecución.

## 18–20 min · Rollback

1. En Actions selecciono Publicar en la columna izquierda. Pulso Run workflow, escojo main y dejo marcada «Recuperar la última versión sustituida de producción». Inicio el cronómetro y confirmo Run workflow.
2. Abro la nueva ejecución manual. En Review deployments vuelvo a marcar production y a pulsar Approve and deploy. «La publicación anterior quedó guardada en site-state. Ahora recupero su artefacto, sin volver a compilarlo.»
3. Compruebo el texto anterior y vuelvo a ejecutar curl.exe -i sobre /health. Detengo el cronómetro al ver HTTP 200 y el SHA inicial exacto. Muestro ese valor junto a mi anotación, el tiempo real y el título recuperado. En staging sigue visible el cambio. El objetivo es menos de cinco minutos. Una segunda ejecución de rollback puede intercambiar nuevamente las versiones.

## Si tengo un problema durante la demo

Si no veo Review deployments, compruebo que estoy en Publicar, en la ejecución de main y con la cuenta revisora. Espero a que termine el build. El botón Run workflow inicia el rollback; para una publicación normal, el disparador es el merge. Si Calidad falla, abro el primer paso rojo. Si el navegador muestra contenido antiguo, recargo con Ctrl+F5 y consulto /health con un parámetro de consulta nuevo.

Si GitHub o Pages sufren una caída externa, explico qué paso alcancé y enseño la ejecución anterior de respaldo, que recuperó la versión publicada en 40 segundos. Indico que corresponde al repositorio de origen. La pauta limita B4 a «Bueno» cuando uso ese respaldo por una incidencia externa.

## Preguntas que puedo responder con evidencia

**¿Qué diferencia hay entre RTO y RPO?** El RTO mide cuánto tarda volver a operar. El RPO mide la antigüedad de los últimos datos recuperados. Una réplica asíncrona exige vigilar el rezago.

**¿Qué pasa si la página carga pero muestra el código de ayer?** La comprobación del pipeline compara la versión de /health con el SHA esperado y deja el job en rojo si difieren.

**¿Por qué conservo una rama site-state?** Pages sirve un solo árbol. Al actualizar un ambiente conservo el otro, y antes de reemplazar producción guardo sus archivos para poder volver a ellos.

**¿Qué significa el 100 % de cobertura en la ejecución de referencia?** Corresponde al módulo JavaScript del generador. Las verificaciones de contenedor y de publicación comprueban otras partes mediante HTTP.

**¿Cómo explico la diferencia entre la calculadora y el presupuesto?** Abro las láminas 8 y 10 y reconstruyo la suma con los minutos-participante, los segmentos SMS y las provisiones. Después divido por las reservas del mes.
