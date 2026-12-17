---
name: crear-curso-academia
description: Create or improve a course of LinkContrata Academia (academia.linkcontrata.lat) with its instructor — agree the outline, write the lessons in Markdown citing every regulation with its date and source, add the quiz, and send it to review. Only for the academy's instructors and admins with their account linked. Use it when the user says "crea un curso sobre la Ley 32069", "agrega una lección a mi curso", "haz la evaluación del curso", "envía el curso a revisión". · Crea o mejora un curso de LinkContrata Academia con su instructor: acuerda el temario, escribe las lecciones en Markdown citando cada norma con su fecha y su fuente, arma la evaluación y lo envía a revisión. Solo para instructores y administradores de la academia con su cuenta vinculada. Úsala cuando digan «crea un curso sobre…», «agrega una lección a mi curso», «haz la evaluación» o «envía el curso a revisión».
argument-hint: "[tema del curso, o el curso y lo que hay que cambiar]"
allowed-tools: mcp__plugin_linkcontrata_linkcontrata__list_commands, mcp__plugin_linkcontrata_linkcontrata__describe_command, mcp__plugin_linkcontrata_linkcontrata__batch, mcp__plugin_linkcontrata_linkcontrata__execute
---

# Crear un curso de la Academia

Lo mismo que el panel de academia.linkcontrata.lat, conversando. Quien lo pide es el **instructor**: él responde por el
contenido; tú redactas y él decide. Guía: `get_help` con `crear-cursos-con-tu-ia`. Los comandos son del grupo `academy`:
pide sus esquemas con `describe_command` antes de usarlos.

## Empezar siempre así

`batch`: `list_academy_courses`.

- «No está vinculado»: pídele que entre en academia.linkcontrata.lat → **Mis cursos** → **Vincular mi cuenta de
  LinkContrata**, y que confirme con el usuario que tiene conectado aquí. No sigas hasta que funcione.
- «Esta sección es para instructores»: su cuenta es de alumno; el rol lo da un administrador de la academia.
- Si el curso ya existe, léelo con `get_academy_course` (y cada lección con `get_academy_lesson`) antes de proponer cambios.

## Crear un curso nuevo

1. **Pregunta lo que falte** (en un solo mensaje): para quién es, qué sabrá hacer al terminar, cuánto debe durar y qué
   material tiene el instructor (guías, casos, videos de YouTube).
2. **Investiga la norma** si el tema es de contrataciones: `search_norms` y `get_norm_article` (Ley 32069 y su Reglamento),
   `search_regulations` (directivas, opiniones, resoluciones). Guarda número, fecha y enlace de cada una.
3. **Propón el temario**: módulos y lecciones con una línea y los minutos de cada una. Espera su visto bueno.
4. **Escribe las lecciones**. Cada una: qué va a lograr, la explicación con un ejemplo, un ejercicio corto y un resumen.
   Frases cortas, una idea por párrafo. Muéstrale al menos la primera completa antes de seguir con el resto.
5. **Crea todo de una vez** con `create_academy_course` y `modules` (todo o nada; siempre en borrador). Si es muy largo,
   créalo con los primeros módulos y sigue con `add_academy_module` y `add_academy_lesson`.
6. **Evaluación**: `set_academy_quiz`, solo con lo que enseñan las lecciones y con la explicación de cada respuesta.
7. Dale `panel_url` (para editar y poner la portada) y `preview_url` (para leerlo como alumno).
8. Cuando lo haya revisado y te lo diga, `set_academy_course_status` con `review`. Publica un administrador.

## Un curso en vivo

- **Cohorte** con `update_academy_course`: `modality: live`, `starts_on`, `ends_on`, `schedule_text`, `enroll_until`,
  `seats`, `min_attendance_pct`. Pregunta cada dato; no los supongas.
- **Clases**: `create_academy_session` (una) o `create_academy_session_series` (días + hora de Lima + semanas). Pide el
  enlace de la sala de Meet o Zoom: no lo inventes. Antes de una serie, muéstrale la lista de fechas y confírmala.
- **Cambios**: `update_academy_session`; `cancel_academy_session` avisa a todos y no se deshace (confírmalo). Para explicar
  el cambio, `create_academy_announcement`.
- **Después de la clase**: `set_academy_session_recording` con el enlace de YouTube; `get_academy_session_attendance` y
  `set_academy_session_attendance` solo con lo que diga el docente (cuenta para el certificado).
- **Anuncios**: `create_academy_announcement` manda un correo a cada alumno: muéstrale el texto y confírmalo.

## Reglas

- **Cada norma, con su número, su fecha y el enlace oficial**, en el texto y en `resources`. Pon la principal en
  `normative`. `reviewed_on` es el día en que **una persona** lo revisó: pregúntaselo.
- **No inventes** cifras, plazos, montos, testimonios, casos reales, credenciales del instructor ni enlaces de video. Lo
  que no sepas queda como `[completar]` y se lo dices; antes de enviar a revisión no debe quedar ninguno. Un ejemplo
  ficticio se presenta como ejemplo.
- El certificado es de LinkContrata: no es una certificación del OECE. No prometas que ganará procesos.
- `body` es Markdown (títulos desde `##`; sin HTML). `video_url` solo de YouTube; si no hay video, no lo envíes.
- Ninguna lección sin texto ni video al enviar a revisión; y el curso, con su resumen.
- Marca **una** lección como vista previa (`preview: true`), normalmente la primera.
- `body`, `learn`, `resources` y `questions` **reemplazan** lo anterior: lee antes y envíalo completo.
- El precio, la moneda y el orden en el catálogo son solo de un administrador (`can_edit_admin_fields`).
- Confirma cada escritura; en un curso publicado el cambio se ve al momento. `delete_academy_module`,
  `delete_academy_lesson`, `set_academy_course_status`, `cancel_academy_session`, `create_academy_session_series` y
  `create_academy_announcement` llevan lo que dijo el usuario en `user_confirmation`.
- Van por el panel web: portada, alumnos, certificados, ventas y borrar el curso.
