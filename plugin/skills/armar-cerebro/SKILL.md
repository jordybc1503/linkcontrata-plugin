---
name: armar-cerebro
description: Build or extend the company's Cerebro (knowledge base + graph) in LinkContrata from documents, a website or a conversation — services, clients, projects done, team, certifications, RNP, prices — so qualifying and preparing offers uses real company evidence. · Arma o amplía el Cerebro de la empresa en LinkContrata a partir de documentos, su web o una conversación (servicios, clientes, obras hechas, equipo, certificaciones, RNP, precios), para que calificar y preparar ofertas use evidencia real.
argument-hint: "[fuente: archivo, URL o tema]"
allowed-tools: mcp__plugin_linkcontrata_linkcontrata__list_commands, mcp__plugin_linkcontrata_linkcontrata__describe_command, mcp__plugin_linkcontrata_linkcontrata__batch, mcp__plugin_linkcontrata_linkcontrata__show_command, mcp__plugin_linkcontrata_linkcontrata__execute, Read, Grep, Glob, WebFetch
---

# Armar el Cerebro de la empresa

El **Cerebro** es la memoria de la empresa en LinkContrata: páginas en Markdown (con versiones) y un grafo de nodos
(clientes, obras, personas, certificaciones, equipos…) unidos por relaciones. Calificar una oportunidad y preparar una
oferta salen mejor cuando el asistente cita lo que la empresa **acredita**, no lo que supone.

## Comandos

| Comando | Herramienta | Para qué |
|---|---|---|
| `get_brain_context` | `batch` | Portada, índice de páginas (sin cuerpos) y si puedes editar. **Empieza siempre aquí.** |
| `get_brain_readiness` | `batch` | Qué le falta al Cerebro y a los datos del postor para buscar y postular bien (`checks`, `template`, `suggestions`). |
| `get_brain_schema` | `batch` | Tipos de nodo y relación que ya usa la empresa: reutilízalos. |
| `search_brain` · `get_brain_page` · `get_brain_neighbors` | `batch` | Buscar, leer una página, recorrer el grafo. |
| `import_brain` | `execute` | Guardar en **una transacción** nodos, relaciones y páginas nuevas. |
| `update_brain_page` | `execute` | Editar una página con `expected_version` (nunca pisa la edición de otro). |
| `get_bidder_profile` · `update_bidder_profile` · `add_bidder_experience` | `batch` / `execute` | Los datos del postor (RNP, representante legal, experiencias): los mismos hechos que el Cerebro, en forma estructurada. |
| `get_search_preferences` · `update_search_preferences` | `batch` / `execute` | «Qué buscamos»: la página del Cerebro con lo que la empresa quiere que se le recomiende (tipo de contratación, regiones, montos, palabras y entidades que no). |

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

1. **Orientarte** (un solo `batch`): `whoami`, `get_brain_context`, `get_brain_schema`, `get_brain_readiness` y
   `get_bidder_profile`. Anota qué páginas y tipos ya existen y qué `checks` fallan: es tu lista de trabajo.
2. **Leer la fuente** que da el usuario (archivos locales, su web, una conversación). Extrae solo hechos con respaldo:
   - **Empresa**: razón social, RUC, rubros/servicios, regiones, tamaño (MYPE), RNP (capítulos y vigencia).
   - **Experiencia**: cliente, objeto, monto, fechas, conformidad (¿hay acta/constancia?).
   - **Equipo**: personas clave, cargo, especialidad, años; certificaciones con vigencia.
   - **Comercial**: precios de referencia, márgenes, condiciones, lo que NO hacen.
3. **Proponer antes de escribir**: muestra al usuario la lista de nodos, relaciones y páginas que vas a guardar, con la
   fuente de cada dato. Pide confirmación. Lo que no tenga respaldo va como **pregunta**, nunca como dato.
4. **Guardar** con un `execute` de `import_brain` por fuente (máx. 200 nodos, 500 relaciones, 20 páginas):
   - keys estables en minúsculas con guiones (`cliente-sunarp`, `persona-ana-torres`, `cert-iso-9001`); repetir la key
     actualiza el nodo en vez de duplicarlo. La respuesta trae las keys finales.
   - reutiliza los tipos de `get_brain_schema` (`Cliente`, `Obra`, `Persona`, `Certificación`…).
   - en las páginas, `source_label` = de dónde salió (p. ej. «Brochure 2026.pdf», «web linkcontrata.lat», «conversación
     28-nov») y `[[key|texto]]` para enlazar nodos. Una página por tema; las mínimas (el `template` de
     `get_brain_readiness`): «Quiénes somos», «Servicios y productos», «Experiencia», «Equipo y personal clave»,
     «Registros y certificaciones»; luego las que sirvan (p. ej. «Precios de referencia»).
   - **Servicios**: un nodo de tipo `Servicio` (o `Producto`, `Especialidad`) por cada cosa que la empresa vende o
     ejecuta, con `props.palabras_clave` = las palabras con que **las entidades** lo piden en el SEACE, separadas por
     comas (p. ej. `"chatbot, asistente virtual, agente conversacional, mesa de ayuda"`). Es lo que usa
     `find_opportunities_for_me`: cada palabra clave encuentra los procesos que la contienen entera. Propónselas al
     usuario y guárdalas solo si las confirma.
   - **Clientes**: nodo `Cliente` con la razón social como figura en el SEACE: el ranking avisa cuando una entidad ya
     te contrató.
   - **Obras / proyectos**: nodo `Obra` o `Proyecto` con `props.cliente`, monto y fechas.
5. **Datos del postor** (lo mismo, estructurado, para postular): con lo que el usuario confirme, el RNP
   (capítulos, estado, vigencia) y el representante legal van a `update_bidder_profile`, y cada contrato ejecutado a
   `add_bidder_experience` (la `specialty` con las mismas palabras que el servicio). Las `suggestions` del check
   `experiencias` de `get_brain_readiness` dicen qué está en un lado y no en el otro.
6. **Editar** una página existente: lee su versión con `get_brain_page` y usa `update_brain_page` con `expected_version`.
   Si responde *version_conflict*, vuelve a leerla y fusiona; no sobrescribas.
7. **«Qué buscamos»**: con lo aprendido (rubros, regiones donde opera, montos que puede asumir, lo que NO hace),
   propón al usuario sus preferencias partiendo de `get_search_preferences` → `suggested`, y guárdalas con
   `update_search_preferences` (lista completa, `expected_version`, `user_confirmation`) cuando las confirme. Lo que NO
   hace va a `exclude_keywords`. LinkContrata escribe esa página sola: no la crees con `import_brain`.
8. **Cerrar**: vuelve a pedir `get_brain_readiness`, di qué se guardó, qué falta (y a quién pedírselo) y recuerda que las páginas nuevas **nacen sin indexar**:
   una persona las revisa y enciende *Búsqueda (RAG)* en la web (Cerebro → Documentos) para que `search_brain` las encuentre.
   Las recomendaciones de la empresa (`list_recommendations`) se recalculan con el Cerebro nuevo cada mañana; para
   verlas ya, `refresh_recommendations`.
9. **Mantenerlo al día**: el Cerebro envejece (RNP y poderes que vencen, páginas sin revisar, lo que dejan los flujos al
   presentar una oferta o conocer el resultado). Para revisarlo y actualizarlo después, usa la skill `actualizar-cerebro`.

## Reglas

- **Nunca inventes** experiencia, montos, certificaciones ni personas. Si un dato no está en la fuente, pregúntalo.
- Datos personales (DNI, teléfonos, correos de personas): solo si el usuario lo pide y con `read_scope` adecuado.
- Escribir requiere conexión de **lectura y escritura** y rol manager o admin (ver la skill `autenticacion`).
