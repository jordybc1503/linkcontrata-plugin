---
name: buscar-oportunidades
description: Find public (OECE/SEACE) and private LinkContrata opportunities that fit the company — read its procurement profile and Cerebro, search with filters, drop what it cannot meet, qualify the rest with evidence and regulations, and return a short list with the reason and the real deadline of each. Use it when the user asks "¿a qué puedo postular?", "busca oportunidades para mi empresa", "find tenders for us" or wants a shortlist. · Busca oportunidades públicas (OECE/SEACE) y privadas de LinkContrata que encajen con la empresa (lee su perfil de compras y su Cerebro, busca con filtros, descarta lo que no puede cumplir, califica el resto con evidencia y normativa y devuelve una lista corta con el porqué y el plazo real de cada una). Úsala cuando el usuario pregunte «¿a qué puedo postular?», «busca oportunidades para mi empresa» o quiera una lista corta.
argument-hint: "[rubro, región o necesidad (opcional)]"
allowed-tools: mcp__plugin_linkcontrata_linkcontrata__list_commands, mcp__plugin_linkcontrata_linkcontrata__describe_command, mcp__plugin_linkcontrata_linkcontrata__batch, mcp__plugin_linkcontrata_linkcontrata__show_command, mcp__plugin_linkcontrata_linkcontrata__execute
---

# Buscar oportunidades para la empresa

Esta skill **lee** (todo por `batch`, varios comandos por llamada; si no conoces los argumentos de un comando, pídelos
con `describe_command`) y, solo si el usuario elige a qué postular, abre los flujos de postulación con `execute`.
LinkContrata no piensa por ti: te da el ranking y los datos con su fuente; tú razonas, verificas y presentas.

## Camino corto: con el Cerebro

1. **¿El Cerebro sirve para buscar?** En un `batch`: `whoami`, `get_brain_readiness`, `get_search_preferences` y
   `get_company_procurement_profile`. Si «Qué buscamos» está vacío (`page: null`), propón al usuario definirlo
   partiendo de `suggested` (tipo de contratación, regiones, rango de monto, palabras que busca y que no, entidades
   que no, resumen por correo) y guárdalo con `update_search_preferences` (lista completa, `expected_version` = la
   `page.version` leída o 0, `user_confirmation` = lo que dijo) por `execute`; si no quiere, sigue sin él.
   Si `get_brain_readiness` dice que falla `capacidades` (no hay nodos Servicio, Producto, Especialidad, Obra…),
   ofrece armarlo con la skill `armar-cerebro`; si la empresa tiene experiencias en los datos del postor, el ranking
   igual busca por ellas (paso 2); si tampoco, pregunta qué hace la empresa y sigue por el camino manual. Avisa (sin frenar) de los otros `checks` con `ok: false`, sobre todo los bloqueantes: RNP,
   representante legal, experiencias. Si `palabras_clave` falla, propón al usuario las palabras con que las entidades
   piden sus servicios (afinan mucho la búsqueda) y guárdalas con `import_brain` cuando las confirme.
2. **Ranking**: `list_recommendations` es la lista guardada de la empresa (públicas y privadas abiertas, con su
   `status` y el feedback de la empresa; `meta.empty_reason` dice por qué está vacía y `meta.readiness` qué le falta
   al Cerebro); si su `meta.refreshed_at` es de otro día o acabas de cambiar el Cerebro, `refresh_recommendations`
   por `execute`. `find_opportunities_for_me` (`limit` hasta 30) es el mismo ranking en vivo, solo públicas, tal
   como tú ves el Cerebro. Ambos devuelven procesos ABIERTOS para postular con
   `fit_score`, `reasons` (cada una cita el nodo `[[key]]` y las páginas del Cerebro de donde sale), `blockers` (RNP del
   capítulo que pide el proceso, experiencia, monto sobre el máximo del perfil, registro que cierra en < 48 h, cada uno
   con su `fix`) y `apply_until` (hasta cuándo registrarse o cotizar). `meta.blockers` = lo que le falta a la
   empresa en general; `meta.mode` = `semantic` (palabras + significado) o `keyword` (solo palabras).
   El ranking es un **filtro**, no un veredicto: el `fit_score` mide cuánto se parece el objeto a lo que la empresa
   dice que hace, no si cumple los requisitos.
3. **Verifica los mejores** (los que el usuario consideraría): `get_public_opportunity` (hasta 10 por `batch`) y la
   sección que decide de las Bases con `get_bases_section` (requisitos de calificación, experiencia, objeto). Para la
   experiencia mínima que piden, `check_experience_threshold`. Lo que no puedas respaldar queda **por confirmar**.
4. **Entrega la lista** (lo mejor primero): código, entidad, monto (o «no publicado»), plazo real (`apply_until`, hora de
   Lima), por qué encaja (cita el nodo o página del Cerebro), los bloqueos y qué falta confirmar. Si nada encaja, dilo.
   - **Feedback**: lo que el usuario quiera ver después, `save_recommendation`; lo que no le interesa,
     `dismiss_recommendation` con `reason` (`monto`, `region`, `rubro`, `plazo`, `requisitos`, `otro`) — no vuelve a
     salir y las parecidas bajan. Si la respuesta trae `preference_hint`, propónselo («¿Excluir a ENTIDAD X de Qué
     buscamos?») y, si acepta, `update_search_preferences` con todo «Qué buscamos» y ese `field` = su `value`.
5. **Postular**: cuando el usuario diga a cuáles («ayúdame a postular a x, y, z»), confirma la lista con él y abre un
   flujo de postulación por proceso con `start_offer_flows` (`opportunity_ids`, `user_confirmation` = lo que dijo) por
   `execute` (si `list_commands` aún no lo trae, un `start_flow` con `kind: "public_offer"` y el
   `public_opportunity_id` por proceso). Luego trabaja cada flujo con la skill `trabajar-flujo` (o `preparar-propuesta`).

## Camino manual: con filtros

Úsalo cuando el usuario pide un rubro que el Cerebro no tiene, quiere oportunidades privadas de LinkContrata, o
`find_opportunities_for_me` no devuelve nada y quieres ampliar.

### Pasos

1. **Perfil de la empresa.** En un solo `batch`: `whoami`, `get_company_procurement_profile` (rubros
   `preferred_categories`, regiones `preferred_locations`, especialidades `preferred_tags`, rango de montos, tipos de
   contrato, modalidades, experiencia por rubro y notas) y `get_brain_context` (índice del Cerebro). Busca en el Cerebro
   con `search_brain` lo que el perfil no dice (servicios, obras hechas, certificaciones, RNP y su capítulo).
   Si el perfil está vacío y el usuario no dio un rubro, **pregúntale** qué hace la empresa, dónde y por cuánto; no
   supongas.
2. **Busca** con `list_opportunities`, varias búsquedas en un `batch`:
   - públicas: `type: "public"`, `query` con las palabras del rubro (y sinónimos), `department` (el nombre exacto como
     sale en los resultados, p. ej. `LIMA`; es el domicilio de la entidad, no el lugar de ejecución: úsalo como una
     búsqueda más, no como la única), `main_category` (OCDS: `goods`, `services`, `works`),
     `sort` (`relevance` si hay `query`, si no `published_desc`) e `items` (hasta 100); por defecto solo salen los
     procesos en curso;
   - privadas, en otra búsqueda: `type: "private"` solo con `query` (con `department` o `main_category` el feed deja
     fuera las privadas, y con `type: "private"` esos filtros no aplican);
   - una búsqueda por rubro y región del perfil; si no sale nada, amplía (sin región, sinónimos) y dilo.
3. **Descarta por requisitos** antes de leer a fondo: fuera de rubro, monto (`estimated_value`) fuera del
   rango del perfil o muy por encima de la experiencia declarada. Anota cada descarte con su motivo. El plazo y los
   procesos solo por invitación se ven en el paso 4, en sus etapas; la región, en el lugar de ejecución de la ficha
   (ítems, Bases), no en el domicilio de la entidad.
4. **Lee los que quedan** con `get_public_opportunity` (hasta 10 por `batch`) y calcula el **plazo real** con sus
   `etapas` (`nombre_etapa_estandar`, `nombre_etapa`, `start`, `end` en hora de Lima, `estado`), nunca con
   `deadline_at`: en un procedimiento de selección esa es la fecha de convocatoria.
   - Abierto para postular: antes del fin de «Registro de participantes» (la empresa debe registrarse en el SEACE).
   - Registro cerrado y «Presentación de ofertas» sin terminar: solo si la empresa ya se registró; márcalo así.
   - Subasta inversa electrónica: el registro y la oferta van en la misma etapa, «Registro de participantes»; su fin es
     el cierre para postular. El «Periodo de lances» viene después y solo participan los que ya presentaron oferta.
   - Presentación cerrada (evaluación, buena pro): ya no se puede postular; descártalo.
   - Contratación Menor (en `nombre_etapa`: «ETAPA DE CONSULTAS» / «ETAPA DE COTIZACIÓN», estándar «Consultas» /
     «Cotización»): cotiza
     hasta el fin de «ETAPA DE COTIZACIÓN»; si esa etapa ya está `cerrada`, descártalo.
   - Solo «Invitación», sin Registro ni etapas de contratación menor (contratación directa, adjudicación abreviada):
     solo para invitados; descártalo.
   - Sin `etapas`: «fechas por confirmar en el SEACE»; no inventes un cierre.
   Para una oportunidad privada, el plazo es su `deadline_at` y se postula dentro de LinkContrata.
5. **Califica con evidencia.** Contrasta lo que piden (ítems y las Bases: con `source_document.sections` lee solo la sección que
   decide —requisitos de calificación, experiencia, objeto— con `get_bases_section` (`id`, `section`), en un `batch`
   para varios procesos; sin secciones, el `source_document.text`; vacío con `scanned: true` = Bases escaneadas aún sin OCR) con el
   Cerebro y el perfil: cita la página del Cerebro (`search_brain`, `get_brain_page`) o el dato del perfil que respalda
   cada punto. Para dudas de elegibilidad (RNP, impedimentos, consorcios, contrataciones menores) usa
   `search_regulations` con filtros si aplican y cita el documento. Lo que no tenga respaldo queda como **por
   confirmar**, nunca como cumplido.
6. **Entrega la lista corta** (lo mejor primero), por cada una: título y código, entidad, monto, **plazo real** (qué
   hacer y hasta cuándo, hora de Lima), por qué encaja (con su fuente) y qué falta confirmar. Después, en breve, los
   descartados con su motivo y los procesos por verificar. Si nada encaja, dilo así: una lista vacía bien explicada es
   un resultado válido.

## Reglas

- Nunca inventes montos, RUC, experiencia, inscripción en el RNP ni artículos de normas; lo que no sepas, pregúntalo o
  márcalo por confirmar.
- No postules, no publiques y no abras flujos sin que el usuario lo pida y lo confirme (`start_offer_flows` lleva su
  `user_confirmation`); para preparar una oferta pública usa `preparar-propuesta` / `trabajar-flujo`, y para una
  privada `postular-oportunidad-privada`.
- Un `blocker` no es un descarte automático: explícaselo al usuario (p. ej. «el RNP de servicios no figura en tus datos
  del postor») y deja que decida; muchos se resuelven (registrar el RNP, un consorcio, otra experiencia).
- Si el usuario quiere ver los resultados en pantalla, usa `show_command` con `list_opportunities`.

Responde en el idioma del usuario. / Reply in the user's language.
