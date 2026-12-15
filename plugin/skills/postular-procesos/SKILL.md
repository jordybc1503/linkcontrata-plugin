---
name: postular-procesos
description: Apply to one or several public procurement processes (OECE/SEACE) from LinkContrata — open one offer flow per process with start_offer_flows and work each one until its offer package (the documents the company uploads to the SEACE) is ready. Use it when the user says "help me apply to x, y and z", "postula a estos procesos", "ayúdame a postular a la 73432 y la 73500". · Postula a uno o varios procesos públicos (OECE/SEACE) desde LinkContrata — abre un flujo de oferta por proceso con start_offer_flows y trabaja cada uno hasta tener el expediente que la empresa carga en el SEACE. Úsala cuando el usuario diga «ayúdame a postular a x, y y z», «postula a estos procesos» o «arma las ofertas de estos procesos».
argument-hint: "[ids de los procesos públicos]"
allowed-tools: mcp__plugin_linkcontrata_linkcontrata__list_commands, mcp__plugin_linkcontrata_linkcontrata__describe_command, mcp__plugin_linkcontrata_linkcontrata__batch, mcp__plugin_linkcontrata_linkcontrata__show_command, mcp__plugin_linkcontrata_linkcontrata__execute
---

# Postular a procesos públicos

LinkContrata no tiene IA propia: **tú** eres la IA de la empresa. LinkContrata te da los datos (procesos, Bases,
Cerebro, datos del postor, normativa), los flujos de postulación y el expediente donde guardas la oferta. La oferta la
presenta una persona de la empresa en el SEACE; tú la preparas completa.

## 1. Saber a qué procesos

- Si el usuario dio ids o códigos, búscalos (`get_public_opportunity`, o `list_opportunities` con el código) y
  muéstrale cuáles son: objeto, entidad, valor referencial y **hasta cuándo se puede postular** (`apply_until`: el
  registro de participantes cierra antes de la presentación de ofertas). Con `phase: "open"` aún se puede registrar;
  con `phase: "offers"` solo puede ofertar quien ya se registró (pregúntale si la empresa se registró); en otra fase
  ya no se puede postular: dilo.
- Si pide «búscame oportunidades», usa la skill `buscar-oportunidades` (y `find_opportunities_for_me` si existe) y
  vuelve aquí con los que elija.

## 2. Verificar antes de abrir el flujo (obligatorio)

Un flujo es trabajo: no lo abras para un proceso al que la empresa no puede postular. Por proceso, ANTES de
`start_offer_flows`, en un `batch`: `get_public_opportunity`, `get_bases_section` (requisitos de calificación;
términos de referencia: lugar y modalidad de ejecución), `get_bidder_profile` y `search_brain` (qué hace la empresa
y sus condiciones: solo remoto o también presencial, regiones, equipos propios).

Arma una tabla, una fila por requisito: requisito (sección de las Bases) · lo que tiene la empresa (página o nodo del
Cerebro, dato del postor) · **cumple / no cumple / por confirmar**. Revisa siempre:

- RNP vigente en el capítulo que pide el proceso.
- Experiencia del postor: monto, periodo y la lista de «servicios similares» de las Bases (y el monto MYPE si la
  empresa tiene REMYPE). Ejecuta `check_experience_threshold` una vez por servicio similar, con una palabra corta
  (p. ej. «kubernetes»), todas en un `batch`. Une las experiencias por id (no sumes los `total`) y lee su descripción
  para confirmar que de verdad es similar.
- Lugar y modalidad de ejecución, contra las condiciones de la empresa en el Cerebro.
- Equipos, marcas, cartas de distribuidor, certificaciones o contratos previos que se exigen para postular.
- El personal clave que solo se acredita para firmar el contrato no es requisito para postular: anótalo como
  pendiente.

Veredicto:

- **CUMPLE**: cada fila cumple, con su fuente → ofrece abrir el flujo.
- **NO CUMPLE**: hay una condición que la empresa no puede asumir (p. ej. trabajo presencial si solo trabaja en
  remoto, una carta de distribuidor que no tiene) → no abras el flujo. Di por qué, con la sección de las Bases, y
  ofrece descartarlo (`dismiss_recommendation`, `reason: "requisitos"`, con el id de `list_recommendations`).
  Si lo que falta se puede suplir (experiencia, RNP, personal) es **no cumple sola**: nombra el remedio (consorcio,
  inscribirse en el RNP) y abre el flujo solo si el usuario elige ese camino.
- **DEPENDE**: falta un dato de la empresa → haz hasta 3 preguntas exactas. Con la respuesta da el veredicto y
  ofrece guardarla en el Cerebro (`import_brain`, con su confirmación) para no volver a preguntar.

Aparte, **riesgo de ejecución** (no cambia el veredicto): software o equipos de terceros, penalidades fuertes, plazos
cortos. Infórmalo; decide el usuario. Nunca abras un flujo sin veredicto, y CUMPLE significa «puedes», no «postula».

## 3. Abrir los flujos

Con los procesos que cumplen (o los que el usuario eligió con su remedio), confirma la lista con el usuario y ejecuta `start_offer_flows` (no `start_flow`) con `opportunity_ids` (hasta 20) y lo que dijo en
`user_confirmation`. Responde un flujo por proceso (`flow_id`); `created: false` significa que ya había uno abierto y
sigues con ese. Repetir la llamada no duplica nada.

## 4. Trabajar cada flujo

Trabaja los flujos de uno en uno con la skill `trabajar-flujo` (`get_flow` → paso actual → `submit_flow_step`). Empieza
por el que vence antes. En cada oferta:

1. Lee el proceso y las Bases, y anota los documentos del expediente que piden (`data.documents` del paso
   «Requisitos»).
2. En el paso «¿Puede postular?» parte de la tabla de la verificación (§2) y complétala con lo que no se vio
   (Cerebro, `get_bidder_profile`, `check_experience_threshold`). Lo que no esté en LinkContrata, pregúntalo.
3. Recomienda lo que hace falta y, con el acuerdo del usuario, abre los subflujos (`start_subflow`): **consorcio** si
   no llega sola a la experiencia o capacidad, **personal técnico** si las Bases piden personal clave sin candidato,
   **consultas y observaciones** si las Bases tienen vacíos o requisitos restrictivos (solo dentro del plazo de
   consultas del cronograma). La **garantía** de fiel cumplimiento no va con la oferta: se ve si gana.
4. Cuando la empresa decida postular, redacta el expediente con `save_offer_document` (un documento por cada uno de
   `data.documents`, con sus datos reales y `[COMPLETAR: …]` donde falte algo) y revisa `get_offer_package`: `missing`
   te dice qué falta y `checklist` qué queda para el SEACE.
5. Detente en cada paso de la empresa y pregúntale (postular o no, aprobar el expediente, marcarlo presentado).

## 5. Al terminar una ronda

Resume al usuario, por flujo: en qué paso está, qué espera de él («Te toca a ti»), qué falta en el expediente y la
fecha límite. Dile que puede seguir en la web (`https://linkcontrata.lat/flujos/<id>`) o pedirte «trabaja el flujo
<id>».

## Reglas

- Nunca presentes nada en el SEACE ni digas que está presentado: lo marca la empresa.
- Nunca inventes datos de la empresa (RUC, RNP, experiencia, personal, montos): cítalos de LinkContrata o pregúntalos.
- Cita la norma por artículo (Ley N° 32069 y su Reglamento) con `search_norms` / `get_norm_article`.
- Nunca abras un flujo sin el veredicto de §2.
- Toda decisión de la empresa (abrir los flujos, abrir subflujos, aprobar documentos, decidir pasos) va con su
  confirmación en `user_confirmation`.

Responde en el idioma del usuario. / Reply in the user's language.
