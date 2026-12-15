---
name: calidad-de-obra
description: Run the quality control of a public works contract the company already won (LinkContrata «Calidad de obra», Factor E of the bases) — what is pending for the user, checkpoints with alerts, checklists, non-conformities, lab tests with chain of custody and the report by work front. Use it when the user says "¿qué tengo pendiente en la obra?", "programa los puntos de control del frente iii", "registra el checklist de agregados", "abre una no conformidad", "el laboratorio recibió la muestra M-0012", "dame el reporte de ensayos". · Lleva la calidad de una obra que la empresa ya ganó (Calidad de obra de LinkContrata, Factor E de las bases): lo pendiente del usuario, puntos de control con alertas, checklists, no conformidades, ensayos con cadena de custodia y el reporte por frente. Úsala cuando digan «¿qué tengo pendiente en la obra?», «registra el checklist de agregados», «abre una no conformidad» o «dame el reporte de ensayos».
argument-hint: "[obra, frente o lo que hay que registrar]"
allowed-tools: mcp__plugin_linkcontrata_linkcontrata__list_commands, mcp__plugin_linkcontrata_linkcontrata__describe_command, mcp__plugin_linkcontrata_linkcontrata__batch, mcp__plugin_linkcontrata_linkcontrata__execute
---

# Calidad de obra

Lo mismo que el menú **Calidad de obra** en la web, para una obra que la empresa **ya ganó**. Quien lo pide suele ser el
residente, el especialista de calidad o un ingeniero en campo: habla de frentes, progresivas y documentos, no de ids ni
JSON. Guía: `get_help` con `calidad-de-obra` (y `calidad-de-obra-con-ia`). Todos los comandos son del grupo `quality`:
pide sus esquemas con `describe_command` antes de usarlos.

## Empezar siempre así

1. `batch`: `list_obras`. Si hay varias, pregunta cuál (por nombre o procedimiento). Si no hay ninguna, un gestor o
   administrador la crea con `create_obra`.
2. `batch`: `get_obra` + `get_obra_my_work` de esa obra (+ `get_obra_home` si pregunta «¿cómo va la obra?»). `get_obra` trae los `frentes` (claves i…viii), `mi_rol`,
   `permisos` (lo que el usuario puede hacer) y el `resumen`. **No propongas una acción que no esté en `permisos`**:
   la API responde 403 («No autorizado»).
3. Responde «¿qué tengo pendiente?» con `get_obra_my_work`: puntos, tareas, NC y ensayos con `dias_restantes` (negativo = vencido).

## Qué comando para qué

| Para | Leer (`batch`) | Escribir (`execute`, confirmando antes) |
|---|---|---|
| Obra e Inicio | `list_obras`, `get_obra`, `get_obra_home`, `get_obra_activity` | `create_obra`, `update_obra`, `delete_obra` (borra todo; solo gestor o administrador), `update_obra_home` (valor referencial), `set_obra_budget_titles` (reemplaza el avance físico) |
| Equipo, roles y tareas | `list_obra_members` (id = «id de miembro»), `list_obra_tasks`, `get_obra_follow_up`, `list_obra_access_log` | `add_obra_member`, `update_obra_member`, `remove_obra_member`, `create_obra_task`, `update_obra_task` (`hecha`), `delete_obra_task` |
| Puntos de control | `list_obra_checkpoints`, `list_obra_alerts` | `create_obra_checkpoint`, `update_obra_checkpoint` (`ejecutado: true` + cierre), `delete_obra_checkpoint` |
| Checklists | `list_obra_templates`, `list_obra_inspections`, `get_obra_inspection` | `create_obra_inspection`, `create_obra_template`, `update_obra_template` |
| No conformidades | `list_obra_nonconformities`, `get_obra_nonconformity`, `get_obra_nonconformity_summary` | `open_obra_nonconformity`, `advance_obra_nonconformity` |
| Ensayos | `get_obra_test_catalog`, `list_obra_tests`, `get_obra_test`, `list_obra_laboratories` | `schedule_obra_test`, `schedule_obra_test_series`, `advance_obra_test`, `update_obra_test` / `cancel_obra_test` (solo programados), `observe_obra_test_result` (Supervisión devuelve un resultado), `create_obra_laboratory`, `review_obra_laboratory` (revisión documental, antes de aprobar), `approve_obra_laboratory` |
| Repositorio y reportes | `list_obra_documents`, `get_obra_repository_summary`, `list_obra_change_log`, `get_obra_report_preview`, `list_obra_exported_reports`, `get_obra_report` (CSV) | — (documentos, Excel y PDF: web) |
| Presentar a la Supervisión | `list_obra_submissions` | `submit_obra_to_supervision` (documento o autorización de ingreso de material), `respond_obra_submission` (solo Supervisión: conforme / observado) |
| Seguridad F.2 | `list_obra_safety_records`, `get_obra_safety_record` | `create_obra_safety_record`, `close_obra_safety_record` |

## Recetas

- **Checklist**: `list_obra_templates` → elige la plantilla con el usuario → arma `resultados` uno por ítem y en su
  orden (`C`, `NC`, `NA` o null, con `obs`) → muéstraselo → `create_obra_inspection`. Si un ítem es NC, ofrece
  `open_obra_nonconformity` con `inspeccion_id`.
- **No conformidad**: abrir (título, severidad menor/mayor/crítica, origen, frente) → `advance_obra_nonconformity` con
  `a`: `analisis` (causa, 5 porqués) → `accion` (descripción, `responsable_id` = id de miembro, `fecha_compromiso`) →
  la ejecución se reporta **desde la web o el celular** (exige foto o PDF de evidencia) → **solo la Supervisión** (y nunca
  quien reportó la ejecución) la **cierra desde la web** (pide foto) o la `devolver`.
- **Ensayos**: laboratorio registrado y **aprobado por la Supervisión** antes de la recepción. Programa uno del catálogo
  (`catalogo: "SR-C"`) o la serie de un tramo (`tipo`, `km_inicio`, `km_fin`). Avanza con `etapa` = `siguiente_etapa`
  de `list_obra_tests`: muestra/transporte (equipo de obra) → recepción/ensayo/resultado (solo laboratorio, con
  `resultado_valor`) → aprobado (solo Supervisión). Si sale no conforme, ofrece abrir la NC con `ensayo_id`.
- **Reporte**: `get_obra_report_preview` con `tipo` (avance, ensayos, nc, inspecciones), `frentes` ("ii,iii") y
  `desde`/`hasta`: resúmelo por frente y cita su `codigo` RCC-. El Excel o el PDF se descarga en la web (Repositorio y
  reportes); si pide el CSV, `get_obra_report` con lo mismo.
- **Tareas**: el residente asigna (`create_obra_task` con `responsable_id` = id de miembro y `fecha_limite`); el
  responsable la marca hecha con `update_obra_task` enviando solo `hecha: true`. «¿Quién va atrasado?» → `get_obra_follow_up`.
- **Punto ejecutado**: `update_obra_checkpoint` con `ejecutado: true`, `cierre_nota` y el `inspeccion_id` o `documento_id`
  que lo respalda (de esta obra).
- **Seguridad**: SST o residente registran (`tipo`, `descripcion`, `severidad` en los eventos) y cierran con la medida
  adoptada. Es un registro manual: nunca digas que hay cámaras o sensores.

## Reglas

- Nunca inventes datos de campo (resultados, valores de ensayo, causas): pregúntalos. Usa ids de los comandos, no los adivines.
- Confirma cada escritura en palabras; en `remove_obra_member`, `delete_obra_checkpoint`, `delete_obra_task`,
  `set_obra_budget_titles`, `advance_obra_nonconformity`, `advance_obra_test`, `review_obra_laboratory`, `approve_obra_laboratory` y
  `close_obra_safety_record` envía lo que dijo en `user_confirmation`.
- `set_obra_budget_titles` reemplaza TODA la lista: lee antes `get_obra_home` → `presupuesto` y envíala completa.
- Lo que lleva archivos va por la web o el celular: fotos de inspecciones, NC, etapas de ensayo y seguridad, el cierre
  de una NC, la portada, subir documentos y descargar el Excel o PDF. Dilo y deja listo el resto.
- Un token de solo lectura no escribe (`WRITE_NOT_ALLOWED`).
