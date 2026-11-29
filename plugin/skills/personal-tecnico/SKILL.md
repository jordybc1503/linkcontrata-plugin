---
name: personal-tecnico
description: Find and line up the key technical staff (plantel técnico / personal clave) a public tender requires — extract the profiles from the Bases, look first in the company's own team, draft the LinkedIn post, the email and a people search for the rest, track candidates and their documents, and publish the call on the company's LinkedIn page when it is connected. Use it when the user says "busca el personal técnico", "necesito un residente para esta oferta", "arma el plantel", "publica la convocatoria en LinkedIn". · Consigue el personal técnico (plantel clave) que pide un proceso público: extrae los perfiles de las Bases, busca primero en el equipo de la empresa, prepara la publicación de LinkedIn, el correo y la búsqueda de personas para lo que falta, lleva la cuenta de candidatos y documentos, y publica la convocatoria en la página de LinkedIn de la empresa si está conectada. Úsala cuando el usuario diga «busca el personal técnico», «necesito un residente para esta oferta», «arma el plantel» o «publica la convocatoria en LinkedIn».
argument-hint: "[id del flujo]"
allowed-tools: mcp__plugin_linkcontrata_linkcontrata__list_commands, mcp__plugin_linkcontrata_linkcontrata__describe_command, mcp__plugin_linkcontrata_linkcontrata__batch, mcp__plugin_linkcontrata_linkcontrata__show_command, mcp__plugin_linkcontrata_linkcontrata__execute
---

# Personal técnico de una oferta

Muchos procesos (sobre todo obras y consultorías de obras) exigen un **plantel técnico**: cada profesional con su
formación y experiencia mínima. Es la *capacidad técnica y profesional* de los requisitos de calificación (Reglamento
de la Ley N° 32069, art. 72.3 b); en obras y consultoría de obras se acredita para firmar el contrato (art. 88.1 g) y
cambiar a alguien después es excepcional (art. 189). Cítalo así si el usuario pregunta; para más, usa `get_norm_article`.

Trabajas sobre un **flujo**: la oferta al proceso (`public_offer`) o su subflujo de personal técnico. Si el usuario no
dio el id, búscalo con `list_flows` y pregunta. Lecturas por `batch`, escrituras por `execute` (una a una).

## Pasos

1. **Lee lo que hay**: `list_key_personnel_requirements` (`flow_id`). Si ya hay perfiles y candidatos, continúa desde
   donde quedó.
2. **Perfiles de las Bases.** Si `requirements` está vacío: lee la sección de requisitos de calificación / personal
   clave con `get_bases_section` (el índice está en `get_public_opportunity` → `source_document.sections`) y guarda
   cada perfil con `save_key_personnel_requirements` (rol, cantidad, perfil, experiencia mínima, formación y
   `bases_ref` con la sección). **Solo lo que dicen las Bases**: si no piden personal clave, díselo al usuario y para.
   Si las Bases no están o están incompletas, dilo; no supongas perfiles.
3. **Primero su equipo.** Busca en el Cerebro (`search_brain`, p. ej. «ingeniero residente saneamiento») personas
   que ya trabajan con la empresa. Propónselas al usuario y, si te dice que sí, regístralas con
   `add_personnel_candidate` (`source: "equipo"`). Nunca inventes una persona ni su experiencia.
4. **Lo que falta, fuera.** Para cada rol sin candidato, `draft_personnel_outreach` (`role`) te da:
   - `linkedin_post`: la convocatoria para la página de la empresa;
   - `email`: un correo para invitar a profesionales;
   - `linkedin_search`: palabras, búsqueda booleana y el enlace de búsqueda de personas.
   Adáptalos con el usuario y reemplaza lo que va entre corchetes (`placeholders`), sobre todo el correo o enlace para
   postular. **LinkedIn no permite buscar personas por su API**: dile que abra `linkedin_search.url` en su navegador,
   revise los perfiles y les escriba desde LinkedIn (o use el correo).
5. **Publicar en LinkedIn** (opcional). Mira `linkedin` en `list_key_personnel_requirements`:
   - `connected: true` → enséñale el texto final, pregunta «¿lo publico en la página de <organization_name>?» y, si
     dice que sí, `publish_linkedin_job` con lo que dijo en `user_confirmation`. Es **público** y no se borra desde
     aquí. Necesita un usuario manager o admin.
   - `available: true` pero no conectado → dile que lo conecte en **Cuenta → Integraciones** (lo hace un manager o
     admin desde la web; tú no puedes) o que copie el texto y lo publique él.
   - `available: false` → dale el texto para que lo publique a mano.
   Es un post de la página, no un aviso de LinkedIn Empleos.
6. **Candidatos.** Cada persona que el usuario encuentre o que responda: `add_personnel_candidate` (nombre, rol o
   `requirement_key`, `source` linkedin|correo|otro, `profile_url`, y `documents` a reunir: CV documentado, carta de
   compromiso, colegiatura y habilidad…). Ve actualizando con `update_personnel_candidate` (estado y documentos).
   Marca `confirmado` **solo** cuando el usuario te diga que la persona aceptó y firmó su compromiso.
7. **Cierra el resumen**: por cada perfil, quién está confirmado y qué documentos faltan. Si el flujo tiene un paso de
   la IA sobre el personal, repórtalo con `submit_flow_step` (ver la skill trabajar-flujo).

## Si tu IA tiene Google Drive o Gmail conectados

LinkContrata no envía correos por la empresa ni lee su Drive. Si tú (la IA) tienes **tus propios conectores** de Google:
- **Gmail:** con el borrador de `draft_personnel_outreach`, crea un **borrador** en el Gmail del usuario para cada
  contacto que él indique; no lo envíes sin que lo confirme. Las respuestas con CV que lleguen las lees con su permiso y
  registras al candidato con `add_personnel_candidate` (`source: "correo"`).
- **Drive:** los CV, títulos, colegiaturas y constancias de experiencia que la empresa ya tenga en una carpeta úsalos para
  comparar cada candidato con el perfil y para armar `cv_<rol>`; cita el archivo como fuente.
- Sin esos conectores, entrega los textos para que el usuario los copie.


## Reglas

- No inventes personas, contactos, experiencia ni perfiles. Los datos de contacto, solo los que el usuario o la
  persona dieron.
- Publicar en LinkedIn y marcar confirmado: solo con el «sí» del usuario.
- No prometas a un profesional nada que la empresa no te haya dicho (honorarios, plazos, exclusividad).
