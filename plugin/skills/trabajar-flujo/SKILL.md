---
name: trabajar-flujo
description: Work an AI flow (Flujos con IA) in LinkContrata — do the AI's current step following its instruction, report it with sources, keep going through the AI steps and stop when it is the company's turn. Use it when the user says "trabaja el flujo 14", "work flow 14", "sigue con mi flujo", or wants an offer/publication worked step by step with a record. · Trabaja un flujo con IA de LinkContrata — hace el paso actual de la IA según su instrucción, lo reporta con fuentes, sigue con los pasos de la IA y se detiene cuando le toca a la empresa. Úsala cuando el usuario diga «trabaja el flujo 14», «sigue con mi flujo» o quiera trabajar una oferta o una publicación paso a paso dejando registro.
argument-hint: "[id del flujo]"
allowed-tools: mcp__plugin_linkcontrata_linkcontrata__list_commands, mcp__plugin_linkcontrata_linkcontrata__describe_command, mcp__plugin_linkcontrata_linkcontrata__batch, mcp__plugin_linkcontrata_linkcontrata__show_command, mcp__plugin_linkcontrata_linkcontrata__execute
---

# Trabajar un flujo con IA

Un **flujo** es un trabajo con pasos fijos. Los pasos de la **IA** los haces tú; los de la **empresa** (confirmar,
postular o no, aprobar, marcar presentada en el SEACE) los decide el usuario: **se lo preguntas en el chat** y,
con su respuesta, los haces con `decide_flow_step` (o `cancel_flow`) enviando lo que dijo en `user_confirmation`.
LinkContrata impone el orden, rechaza una decisión sin esa confirmación y deja en el historial quién decidió, qué dijo
y que fue por el asistente.

Todo se hace con comandos de LinkContrata: las lecturas (`get_flow`, `list_flows`,
`get_public_opportunity`, `get_offer_package`, `get_offer_document`, `search_regulations`…) van por `batch`, y puedes
juntar varias en una llamada; lo que escribe (`start_flow`, `start_offer_flows`, `start_subflow`, `submit_flow_step`,
`ask_company`, `save_offer_document`, `approve_offer_document`, `decide_flow_step`, `cancel_flow`) va por `execute`, de uno en uno. Si un
paso nombra un comando que no has usado, pide su esquema con `describe_command`.

## Bucle

1. **Lee el flujo** con `get_flow` (`id`). Si el usuario no dio un id, usa `list_flows` (`state: "open"`) y pregunta
   cuál. Mira `current_position`, el paso actual (`steps[current_position - 1]`), la `revision` y los últimos
   `events`.
2. **Si el flujo está cerrado** (`done` / `cancelled`) dilo y termina. **Si está `blocked`** (hay una pregunta sin
   responder): muéstrale al usuario la pregunta (y sus opciones) y, cuando conteste, ejecuta `decide_flow_step` con
   `decision: "answer"`, su `answer` y lo que dijo en `user_confirmation`. Si no quiere contestar ahora, termina.
3. **Si el paso actual es de la empresa** (`actor: "company"`): resume lo hecho y pregúntale qué decide, con las
   opciones del paso (`steps[].decisions`) explicadas en lenguaje simple. **Nunca decidas sin preguntar** ni infieras
   el sí de una respuesta ambigua. Con su respuesta, ejecuta `decide_flow_step` (`position`, `revision`, `decision`,
   `note` si el paso la pide, `chosen` en «pick», y su frase en `user_confirmation`) y sigue el bucle. También puede
   decidir en la web: `https://linkcontrata.lat/flujos/<id>`.
4. **Si el paso actual es de la IA** (`actor: "ai"`): haz lo que dice su `instruction` con los comandos que nombra,
   leyendo antes los informes de los pasos anteriores y el historial (`events`): respuestas a tus preguntas y, si el
   paso fue devuelto (`sent_back`), la nota de qué corregir. El proceso está en `public_opportunity` de `get_flow`.
5. **Repórtalo** con `execute` (`command: "submit_flow_step"`), con estos `args`:
   - `id`, `position` = `current_position` y la `revision` de `get_flow`;
   - `report`: 40 a 8 000 caracteres, en Markdown;
   - `sources`: lista de `{label, url?}` — `url` es opcional (una ficha o un dato que te dio la empresa puede ir solo
     con etiqueta); obligatorias (al menos una) si el paso tiene `needs_sources`;
   - `data` si el paso lo pide: en `shortlist`, `data.candidates` es una **lista** de 0 a 20 objetos
     `{public_opportunity_id, reason}` (ids distintos, el id que usa `get_public_opportunity`). Si ningún proceso
     encaja, **no fuerces candidatos**: envía `data.candidates: []` y deja en el informe los filtros que usaste (y si
     ampliaste la búsqueda), los descartados con su motivo y los procesos que quedan por verificar; la empresa cerrará
     el radar sin elegir. En `prepare`, `data.opportunity_id`.
   - En una **oferta pública**, `requirements` lleva `data.documents` (la lista de documentos del expediente que piden
     las Bases: `{key, title, kind}`, `[]` si no hay Bases) y `needs` lleva `data.needs` con las cuatro claves
     `consortium`, `key_personnel`, `inquiries`, `guarantee`, cada una `{needed, reason}` (y `flow_id` si abriste su
     subflujo).
   - En el radar, el perfil de la empresa sale de `get_company_procurement_profile` (y del Cerebro, `search_brain`),
     además del `brief`; el plazo real de cada proceso, de sus `etapas` (ver la skill `buscar-oportunidades`).
6. **Vuelve al paso 1** con el flujo que devolvió el reporte, hasta llegar a un paso de la empresa o al final.

## La oferta pública: subflujos y expediente

El producto final de un flujo de oferta pública es el **expediente** que la empresa carga en el SEACE.

- **Subflujos.** En el paso «Lo que hace falta» recomienda en el chat lo que la empresa necesita (consorcio, personal
  técnico, consultas y observaciones; la garantía de fiel cumplimiento es para después de ganar). Por cada necesidad
  que el usuario acepte, ejecuta `start_subflow` (`parent_flow_id`, `kind`, `brief` y lo que dijo en
  `user_confirmation`); si ya estaba abierto, se reutiliza. Los subflujos aparecen en `children` y en
  `offer_package.subflows`, y se trabajan con este mismo bucle (`get_flow` con su id). No cambian la `revision` del
  flujo padre: sigues reportando el paso con la que tenías.
- **Documentos.** Cada documento se guarda con `save_offer_document` en el flujo que corresponde (los de la oferta en
  la oferta; la promesa de consorcio o las cartas de compromiso en su subflujo): `key` igual a la de
  `data.documents`, `title`, `kind`, el texto completo en `body_markdown` con los datos reales de la empresa y
  `[COMPLETAR: …]` donde falte algo, y `status: "revisar"` cuando esté listo para la empresa. Guardar no cambia la
  `revision`. Los pasos que redactan documentos solo se pueden reportar con el documento guardado.
- **Qué falta.** `get_offer_package` (o `offer_package` de `get_flow`) trae `missing`, el checklist para el SEACE y las
  fechas límite. Antes de reportar «Expediente de la oferta», que `missing` solo tenga documentos en `revisar`.
- **Aprobar.** Aprobar un documento (`approve_offer_document`, con la `version` que el usuario leyó y su frase en
  `user_confirmation`) o todo el expediente (decisión `approve` del paso de revisión) es de la **empresa**: muéstrale el
  texto y pregúntale antes. Si cambias un documento ya aprobado, vuelve a quedar por revisar. Desde la revisión del
  expediente hasta que la oferta se marca presentada, guardar responde 409 `in_review` (salvo el checklist en su
  paso): si hay que cambiar algo, pídele a la empresa que devuelva el flujo (`send_back`).
- **Comandos que aún no existan.** Si un paso nombra un comando que no aparece en `list_commands` (p. ej. los de
  consorcio o personal técnico), haz lo mismo a mano: redacta el texto como documento con `save_offer_document` y
  pregunta a la empresa con `ask_company`.

## Reglas

- **Pregunta en vez de adivinar.** Ante cualquier ambigüedad o dato que no tengas (precios, metrados, plazos
  ofrecidos), pregúntaselo al usuario en el chat. Si quieres dejar la pregunta registrada en el flujo, ejecuta
  `ask_company` (`question` y, si sirve, hasta 6 `options`): queda «Te toca a ti» hasta que el usuario responda, en el
  chat (tú lo registras con `decide_flow_step`, `decision: "answer"`) o en la web.
- **Datos de la empresa:** `whoami` trae su identidad (razón social, RUC), no su inscripción en el RNP, su capítulo,
  su experiencia facturada ni sus constancias. Para elegibilidad y requisitos pídelos con `ask_company`; nunca los
  supongas.
- **Nunca inventes datos** (montos, RUC, experiencia, artículos de normas). Cita la fuente de cada dato.
- **La oferta se presenta en el SEACE, no en LinkContrata**: prepárala y guía al usuario paso a paso; cuando diga que
  la presentó, marca el paso del flujo con `decide_flow_step` (`done`) con su frase.
- **Si la API dice que el flujo cambió** (`stale`, «vuelve a leerlo»): no reintentes sin más con la `revision` nueva.
  Vuelve a leer `get_flow` y mira los últimos `events`: si alguien devolvió el paso (`sent_back`, aunque sea la misma
  posición), lo reportó desde la web o respondió una pregunta, lee la nota o la respuesta, rehaz lo que cambió y solo
  entonces reporta con la `revision` vigente. Si el paso actual ya es otro, empieza el bucle de nuevo. Si la API dice
  que el paso lo decide la empresa, sigue el paso 3 (pregúntale al usuario).
- Antes de abrir un flujo de oferta, haz la verificación de la skill `postular-procesos` §2 (veredicto por requisito).
- Para abrir un flujo nuevo ejecuta `start_flow` con `execute` (confirma antes con el usuario); si ya hay uno abierto para esa
  proceso la API lo dice: búscalo con `list_flows` (`state: "open"`) y trabaja ese.
- Reportar y preguntar necesitan el conector con permiso de **lectura y escritura**; si falla por permisos, ve la
  skill `autenticacion`.

Responde en el idioma del usuario. / Reply in the user's language.
