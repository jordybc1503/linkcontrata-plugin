---
name: pagina-interactiva
description: Build an interactive HTML page for a lesson of LinkContrata Academia with its instructor — a simulator, a self-grading exercise, a calculator, a timeline or a diagram — as ONE self-contained HTML file, test it, and upload it to the lesson. Only for the academy's instructors and admins with their account linked. Use it for "haz un simulador del puntaje para la lección 4", "una página interactiva con los plazos", "un ejercicio que se corrija solo", "sube esta página HTML a la lección". · Arma con el instructor una página interactiva para una lección (simulador, ejercicio que se corrige solo, calculadora, línea de tiempo, diagrama) en UN archivo HTML, pruébala y súbela a la lección.
argument-hint: "[curso y lección, y qué debe poder hacer el alumno]"
allowed-tools: mcp__plugin_linkcontrata-academia_linkcontrata__list_commands, mcp__plugin_linkcontrata-academia_linkcontrata__describe_command, mcp__plugin_linkcontrata-academia_linkcontrata__batch, mcp__plugin_linkcontrata-academia_linkcontrata__execute, Read, Write, Bash
---

# Página interactiva de una lección

El alumno la ve dentro de la lección, en un marco aislado, y con «Abrir en pantalla completa». Sirve para lo que el texto no
logra: practicar con números propios, equivocarse y ver por qué. La lección sigue teniendo su texto (o puede ser solo la
página). Empieza leyendo la lección con `get_academy_lesson` (en `list_academy_courses` → `get_academy_course` están los
ids); si ya tiene `page`, pregúntale si la reemplazas.

## Qué puede y qué no

- **Un solo archivo .html**, empezando con `<!doctype html>`: CSS y JavaScript dentro. Bibliotecas por CDN con `https://`
  (p. ej. Chart.js). Imágenes dentro como `data:` o con enlaces `https://`. Hasta 25 MB, pero apunta a menos de 1 MB.
- Corre aislada: **no ve la sesión del alumno ni puede llamar a LinkContrata como él**; no sabe quién es ni guarda su
  avance. `localStorage` no está disponible: lo que el alumno haga vive mientras tenga la página abierta.
- Puede abrir enlaces en otra pestaña, usar formularios y `alert`. No puede navegar la página de la academia.

## Cómo hacerla

1. **Acuerda qué debe poder hacer el alumno** en una frase (p. ej. «poner su precio y su costo y ver si está dentro del
   rango del art. 165 y qué puntaje sacaría»), con qué datos y qué le enseña cada resultado. Las reglas y cifras salen de
   la norma (`get_norm_article`, `search_regulations`) o del instructor: cítalas en la página con su número y su fecha.
2. **Escríbela** con estas pautas:
   - En español, frases cortas; un título, una instrucción de una línea y el ejercicio. Un ejemplo ficticio se dice que lo es.
   - Que funcione en celular (390 px de ancho): una columna, botones grandes, nada que dependa de pasar el mouse.
   - Cada resultado dice **por qué** (la regla y su artículo), no solo «correcto» o «incorrecto».
   - Accesible: etiquetas en cada campo, contraste suficiente, se usa con teclado.
   - Sin rastreadores, sin formularios que envíen datos a terceros, sin pedir datos personales.
3. **Pruébala antes de subirla** si tienes cómo (abrirla en un navegador, o revisar el código paso a paso). Muéstrale el
   archivo al instructor o súbela a una lección en borrador para que la vea en el panel.
4. **Súbela** con `upload_academy_lesson_page`: los bytes del HTML en base64, en partes de máximo 512 KB (parte 0 con
   `size`; la respuesta trae `upload`; las siguientes en orden con ese `upload`). Confírmalo antes con el usuario.
   Reemplaza la página anterior. Si la lección es solo la página, ponle `kind: "interactiva"` con `update_academy_lesson`
   (o déjalo automático).
5. Dale el enlace del panel de la lección y la vista previa para que la pruebe como alumno.

## Si el instructor ya la tiene

Una página hecha en otro lado (una exportación de Qillqa, un artifact de Claude, un HTML de su equipo) se sube igual,
siempre que sea **un solo archivo** y empiece con `<!doctype html>`. Léela antes: si carga cosas de sitios desconocidos o
pide datos personales, díselo y no la subas hasta que lo decida. También puede subirla él en el panel (Lección → Página
interactiva → Subir archivo .html o Pegar el código).
