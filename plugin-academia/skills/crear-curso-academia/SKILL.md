---
name: crear-curso-academia
description: Create or improve a course of LinkContrata Academia (academia.linkcontrata.lat) with its instructor, end to end — agree the outline by modules with their goals and hours, write the lessons in Markdown citing every regulation with its date and source, set each lesson's type, attach templates, add interactive pages, build the practices, exams and assignments, and send it to review. Only for the academy's instructors and admins with their account linked. Use it for "crea un curso sobre la Ley 32069", "arma un programa de 24 horas", "agrega una lección", "sube esta plantilla a la lección 3", "haz el examen", "pon un trabajo final", "envía el curso a revisión". · Crea o mejora un curso de LinkContrata Academia con su instructor, de principio a fin: temario por módulos, lecciones citando cada norma, tipo de cada lección, archivos, páginas interactivas, prácticas, exámenes y trabajos, y envío a revisión.
argument-hint: "[tema del curso, o el curso y lo que hay que cambiar]"
allowed-tools: mcp__plugin_linkcontrata-academia_linkcontrata__list_commands, mcp__plugin_linkcontrata-academia_linkcontrata__describe_command, mcp__plugin_linkcontrata-academia_linkcontrata__batch, mcp__plugin_linkcontrata-academia_linkcontrata__execute, Read, Write, Bash
---

# Crear un curso de la Academia

Lo mismo que el panel de academia.linkcontrata.lat, conversando. Quien lo pide es el **instructor**: él responde por el
contenido; tú redactas y él decide. Guía: `get_help` con `crear-cursos-con-tu-ia`. Los comandos son del grupo `academy`:
pide sus esquemas con `describe_command` antes de usarlos.

## Empezar siempre así

`batch`: `list_academy_courses`.

- «No está vinculado»: pídele que entre en academia.linkcontrata.lat → **Panel** (al final) → **Vincular mi cuenta de
  LinkContrata**, y que confirme con el usuario que tiene conectado aquí. No sigas hasta que funcione.
- «Esta sección es para instructores»: su cuenta es de alumno; el rol lo da un administrador de la academia.
- Si el curso ya existe, léelo con `get_academy_course` (y cada lección con `get_academy_lesson`) antes de proponer cambios.

## Crear un curso nuevo

1. **Pregunta lo que falte** (en un solo mensaje): para quién es, qué sabrá hacer al terminar, cuántas horas debe durar
   y qué material tiene el instructor (guías, casos, plantillas, videos de YouTube).
2. **Investiga la norma** si el tema es de contrataciones: `search_norms` y `get_norm_article` (Ley 32069 y su Reglamento),
   `search_regulations` (directivas, opiniones, resoluciones). Guarda número, fecha y enlace de cada una.
3. **Propón el temario por módulos.** Cada módulo con su presentación (`description`: **Objetivo** y **Entregable**, en
   Markdown) y sus lecciones con una línea, su tipo y sus minutos. Las horas del módulo y del curso son la suma de los
   minutos de sus lecciones: que sean realistas (lectura o video más la práctica). Un programa de especialización tiene
   al menos 90 horas; no le pongas «diplomado» (es un posgrado universitario). Espera su visto bueno.
4. **Escribe las lecciones.** Cada una: qué va a lograr, la explicación con un ejemplo, un ejercicio corto y un resumen.
   Frases cortas, una idea por párrafo. Muéstrale al menos la primera completa antes de seguir con el resto.
   `kind` de cada lección: `lectura`, `video`, `practica`, `caso`, `en_vivo`, `evaluacion` o `interactiva` (o null =
   automático).
5. **Crea todo de una vez** con `create_academy_course` y `modules` (todo o nada; siempre en borrador). Si es muy largo,
   créalo con los primeros módulos y sigue con `add_academy_module` y `add_academy_lesson`.
6. **Archivos para descargar** (plantillas Excel o Word, lecturas en PDF): solo los que el instructor te dio o que creaste
   con él. `upload_academy_lesson_file` en partes de 512 KB en base64 (pdf, docx, xlsx, pptx, odt, ods, odp, doc, xls,
   ppt, zip, csv, txt; hasta 25 MB y 20 por lección). Si puedes leer el archivo con tus herramientas, cuéntale sus bytes y
   codifícalo tú; si no, pídele que lo suba en el panel.
7. **Páginas interactivas** (un simulador, un ejercicio que se corrige solo, un diagrama): usa la skill
   `pagina-interactiva`. Una lección puede ser solo su página.
8. **Prácticas, exámenes y trabajos** (`create_academy_activity`, de una en una). Evalúan si el alumno sabe HACERLO, no si
   recuerda una definición:
   - una **práctica** (`practice`) corta por módulo: se corrige sola, se repite y no cuenta para el certificado;
   - un **examen** (`exam`), con `required: true` si cuenta para el certificado;
   - un **trabajo** (`assignment`) donde el alumno produce lo que haría en su empresa (una matriz, una consulta, un
     presupuesto) con `file` u `open` y una `rubric` clara. Lo corrige el profesor en el panel: pregúntale si podrá
     hacerlo antes de ponerlo como obligatorio.
   Mezcla los tipos de pregunta: un cálculo (`number`), ordenar etapas (`order`), relacionar o clasificar (`match`),
   completar un texto (`blanks`), varias correctas (`multiple`), un caso (`context`) con dos o tres preguntas. Deja
   `single` para menos de la mitad. Solo lo que enseñan las lecciones; resuelve tú cada cálculo dos veces; da la
   explicación de cada respuesta con la norma. Muéstraselas al instructor antes de crearlas. Las entregas de los alumnos
   no se ven por aquí: se califican en el panel (`/panel/calificar`).
9. Dale `panel_url` (para editar y poner la portada) y `preview_url` (para leerlo como alumno).
10. Cuando lo haya revisado y te lo diga, `set_academy_course_status` con `review`. Publica un administrador.

## Un curso en vivo

- **Cohorte** con `update_academy_course`: `modality: live`, `starts_on`, `ends_on`, `schedule_text`, `enroll_until`,
  `seats`, `min_attendance_pct`. Pregunta cada dato; no los supongas.
- **Clases**: `create_academy_session` (una) o `create_academy_session_series` (días + hora de Lima + semanas). Pide el
  enlace de la sala de Meet o Zoom (en un curso gratis, también una transmisión de YouTube): no lo inventes. Antes de una serie, muéstrale la lista de fechas y confírmala.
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
- `body` es Markdown (títulos desde `##`; sin HTML: lo interactivo va en la página). `video_url` solo de YouTube; si no
  hay video, no lo envíes.
- Ninguna lección sin texto, video ni página al enviar a revisión; y el curso, con su resumen.
- Marca **una** lección como vista previa (`preview: true`), normalmente la primera.
- `body`, `learn`, `resources` y `questions` **reemplazan** lo anterior: lee antes y envíalo completo.
- El precio, la moneda y el orden en el catálogo son solo de un administrador (`can_edit_admin_fields`).
- Confirma cada escritura; en un curso publicado el cambio se ve al momento. `delete_academy_module`,
  `delete_academy_lesson`, `delete_academy_lesson_file`, `set_academy_course_status`, `cancel_academy_session`,
  `create_academy_session_series` y `create_academy_announcement` llevan lo que dijo el usuario en `user_confirmation`.
- Van por el panel web: portada, alumnos, certificados, ventas, el perfil de profesor y borrar el curso.
