---
name: actualizar-cerebro
description: Review and update the company's Cerebro in LinkContrata so it stays true — expired or expiring RNP and powers, pages not reviewed in months, what the AI flows learned (offer presented, result of the award, consortium partners, key personnel), the company website, brochures and recent contracts. Always confirms before writing; never invents experience. · Revisa y actualiza el Cerebro de la empresa en LinkContrata para que siga siendo cierto — RNP y poderes vencidos o por vencer, páginas sin revisar hace meses, lo que dejaron los flujos con IA (oferta presentada, resultado de la buena pro, socios del consorcio, personal clave), la web de la empresa, folletos y contratos recientes. Siempre confirma antes de escribir; nunca inventa experiencia.
argument-hint: "[qué revisar: todo, vigencias, flujos, web, un documento]"
allowed-tools: mcp__plugin_linkcontrata_linkcontrata__list_commands, mcp__plugin_linkcontrata_linkcontrata__describe_command, mcp__plugin_linkcontrata_linkcontrata__batch, mcp__plugin_linkcontrata_linkcontrata__show_command, mcp__plugin_linkcontrata_linkcontrata__execute, Read, Grep, Glob, WebFetch
---

# Actualizar el Cerebro de la empresa

El Cerebro solo sirve si dice la verdad **hoy**: un RNP vencido, un poder caducado o un precio de hace un año hacen que
el asistente califique mal o arme una oferta con datos falsos. Esta skill hace la **revisión periódica** («revisa y
actualiza mi Cerebro»). Para armarlo desde cero usa `armar-cerebro`.

LinkContrata no escribe nada en el Cerebro por su cuenta: avisa (los `checks` de `get_brain_readiness`) y **tú propones,
el usuario confirma y tú guardas**.

## Comandos

| Comando | Herramienta | Para qué |
|---|---|---|
| `get_brain_readiness` | `batch` | La lista de trabajo: `rnp_vigencia`, `poderes_vigencia`, `paginas_desactualizadas`, `sugerencias_pendientes` (y el resto de checks). |
| `get_brain_context` · `get_brain_page` · `search_brain` · `get_brain_schema` | `batch` | Lo que el Cerebro dice hoy (y la `version` de cada página). |
| `get_bidder_profile` | `batch` | RNP por capítulo con vigencia, representante legal y su poder, experiencias. |
| `list_flows` · `get_flow` | `batch` | Lo que pasó en los flujos: el informe del resultado, los socios, el personal elegido. |
| `import_brain` · `update_brain_page` | `execute` | Guardar nodos/páginas nuevos o editar una página (con `expected_version`). |
| `update_bidder_profile` · `add_bidder_experience` | `execute` | Nueva vigencia del RNP o del poder; una experiencia **con contrato y conformidad**. |
| `resolve_brain_suggestion` | `execute` | Cerrar una sugerencia de un flujo: `done` (guardado) o `dismissed` (el usuario no quiere guardar nada). |
| `get_search_preferences` · `update_search_preferences` | `batch` / `execute` | «Qué buscamos» (lo que la empresa quiere que se le recomiende). |
| `list_recommendations` (`status: "dismissed"`) | `batch` | Lo que la empresa descartó y por qué: pistas de qué ajustar en «Qué buscamos». |

## Si tu IA tiene Google Drive o Gmail conectados

LinkContrata no lee el Drive ni el correo de la empresa: si tú (la IA) tienes **tus propios conectores** de Google Drive o
Gmail activos en esta conversación, úsalos como fuente, siempre con el permiso del usuario:

- **Drive:** pregúntale en qué carpeta están el folleto, la constancia del RNP, la vigencia de poderes, los contratos y las
  actas de conformidad; léelos de ahí en vez de pedirle que los copie. Cita el archivo (nombre y enlace) como fuente.
- **Gmail:** busca, solo si el usuario lo autoriza, órdenes de compra o de servicio, contratos y conformidades recientes
  (p. ej. «orden de servicio», «conformidad», «buena pro»). No guardes datos personales ni el contenido de los correos:
  solo el hecho que respaldan (cliente, objeto, monto, fechas).
- Lo que saques de ahí pasa por las mismas reglas: muéstraselo al usuario y guarda solo lo que confirme.

Si no tienes esos conectores, pídele al usuario los archivos o el texto; no le pidas contraseñas ni accesos.

## Pasos

1. **Orientarte** (un solo `batch`): `get_brain_readiness`, `get_brain_context`, `get_bidder_profile` y
   `get_brain_schema`. Ordena el trabajo por lo que más pesa al postular: vigencias → flujos → páginas viejas → fuentes nuevas.
2. **Vigencias** (`rnp_vigencia`, `poderes_vigencia`): dile al usuario qué capítulo del RNP o qué poder vence (o venció) y
   cuándo. Sin inscripción vigente no se puede ser participante ni postor (Reglamento, art. 22.2). Solo cuando el usuario
   tenga la constancia renovada (o la vigencia de poder de SUNARP) y te dé la fecha, guárdala con `update_bidder_profile` (`rnp_registrations` reemplaza la lista: envía todos los capítulos, también los que no cambian).
   Nunca extiendas una vigencia por suposición.
3. **Lo que aprendieron los flujos** (`sugerencias_pendientes`): por cada sugerencia, lee el flujo con `get_flow`
   (el número está en el mensaje) y propón qué guardar:
   - **Oferta presentada**: un nodo `Postulación` (el proceso, la entidad en `props.entidad`, el monto ofertado) y los documentos
     y precios que sirvan de referencia. La entidad **no** es `Cliente` hasta que contrate a la empresa (el ranking lo usa como «ya te contrató»).
   - **Resultado ganado**: nodo `Obra` o `Proyecto` (con `props.cliente`, monto adjudicado y fechas) y una sección en la
     página «Experiencia». `add_bidder_experience` **solo cuando haya contrato firmado y conformidad** (monto y fechas reales);
     antes, déjalo como pregunta.
   - **Resultado perdido**: una página de lecciones (motivo, quién ganó y a qué precio, qué mejorar la próxima vez).
   - **Consorcio confirmado**: los socios como nodos `Socio` (razón social, RUC, qué aportan) enlazados al proceso.
   - **Personal confirmado**: cada profesional como nodo `Persona` del equipo (cargo, profesión, colegiatura, años de
     experiencia). **Sin** DNI, teléfonos ni correos personales.
   Muestra la lista exacta (nodos, relaciones y páginas, con la fuente de cada dato), guarda con `import_brain` solo lo que
   el usuario confirme y cierra la sugerencia con `resolve_brain_suggestion` (`done`, o `dismissed` si no quiere guardar nada).
4. **Páginas viejas** (`paginas_desactualizadas`): léelas con `get_brain_page` y pregúntale al usuario qué cambió (precios,
   equipo, certificaciones, clientes). Edita con `update_brain_page` y la `expected_version` que leíste; si responde
   *version_conflict*, vuelve a leerla y fusiona. Si el usuario confirma que sigue todo igual, márcala revisada sin tocar
   el texto: `update_brain_page` con `status_note` = «Revisada el <fecha>» (renueva su fecha y sale del aviso).
5. **Fuentes nuevas** (si el usuario las da): la web de la empresa, un folleto, contratos o actas de conformidad recientes.
   Compara con lo que ya hay (`search_brain`) y propón solo **lo nuevo o lo que cambió**, citando la fuente en
   `source_label`. Reutiliza las keys y los tipos existentes para actualizar en vez de duplicar.
6. **«Qué buscamos»**: léelo con `get_search_preferences` y `list_recommendations` con `status: "dismissed"`. Si los
   descartes repiten un motivo (la misma región, entidad, rango de monto o rubro) o cambió dónde opera la empresa o
   cuánto puede asumir, propón el ajuste y guárdalo con `update_search_preferences` (todo «Qué buscamos», con
   `expected_version` y `user_confirmation`) si el usuario lo confirma.
7. **Cerrar**: vuelve a pedir `get_brain_readiness`, resume qué se guardó, qué quedó pendiente (y de quién depende) y
   recuerda que las páginas nuevas **nacen sin indexar**: una persona las revisa y enciende *Búsqueda (RAG)* en la web.

## Reglas

- **Confirma antes de escribir**: cada `execute` va después de que el usuario apruebe la lista concreta.
- **Nunca inventes** experiencia, montos, fechas, vigencias, socios ni personas. Lo que no tenga respaldo es una pregunta.
- Una experiencia del postor necesita contrato y conformidad; una buena pro sola no basta.
- Datos personales: solo los que el usuario pida guardar, nunca documentos de identidad ni contactos personales.
- Escribir requiere conexión de **lectura y escritura** y rol manager o admin (ver la skill `autenticacion`).
