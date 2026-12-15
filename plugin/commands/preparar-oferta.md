---
description: Prepare an offer for a public process (OECE/SEACE); the user presents it in the SEACE. · Prepara una oferta para un proceso público (OECE/SEACE); el usuario la presenta en el SEACE.
argument-hint: "[código, id o URL del proceso público]"
---

Prepara una oferta para: **$ARGUMENTS**.

1. Identifica el proceso público (un código como `CM-…`, `LP-…`, `AS-…`, un id o una URL
   `…/marketplace/oportunidades-publicas/…`). Si no está claro (solo un nombre), busca con el comando `list_opportunities`
   (vía `mcp__plugin_linkcontrata_linkcontrata__batch`) y pregunta cuál es.
2. Sigue la skill `preparar-propuesta`: lee la ficha con el comando `get_public_opportunity` (vía `batch`), saca los
   requisitos de las Bases, revisa la elegibilidad con la normativa y deja la cotización, la carta y las declaraciones
   listas **para presentarlas en el SEACE** (LinkContrata no la envía).
3. Empieza diciendo cuánto falta para el cierre. Nunca inventes datos: lo desconocido va como **[completar]**.
4. Si el veredicto es CUMPLE (o el usuario eligió el remedio), ofrece abrir la **postulación** (comando `start_offer_flows` con el id del proceso, vía
   `mcp__plugin_linkcontrata_linkcontrata__execute`) para que cada paso quede registrado y la empresa decida en la web; si
   acepta, sigue la skill `trabajar-flujo`. Si es NO CUMPLE, no lo ofrezcas: di por qué.

Responde en el idioma del usuario. / Reply in the user's language.
