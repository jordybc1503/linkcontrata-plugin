---
name: consorcio
description: Form a consortium for a Peruvian public procurement process (SEACE) in LinkContrata — decide from the Bases whether the company needs partners, search the directory of companies open to consortia, invite them, answer received invitations, agree the shares and obligations, and draft the promesa de consorcio citing the Reglamento (DS 009-2025-EF). Use it when the user lacks experience/RNP/capacity for a process, says "busca socios", "consorcio", "invita a…", "¿tengo invitaciones?", or a public_offer / consortium flow step needs it. · Forma un consorcio para un proceso público (SEACE) en LinkContrata: decide con las Bases si hace falta, busca socios en el directorio, invítalos, responde invitaciones, acuerda porcentajes y obligaciones y redacta la promesa de consorcio citando el Reglamento.
argument-hint: "[id del flujo de la oferta, o «invitaciones»]"
allowed-tools: mcp__plugin_linkcontrata_linkcontrata__list_commands, mcp__plugin_linkcontrata_linkcontrata__describe_command, mcp__plugin_linkcontrata_linkcontrata__batch, mcp__plugin_linkcontrata_linkcontrata__show_command, mcp__plugin_linkcontrata_linkcontrata__execute
---

# Consorcio para un proceso público

Un **consorcio** junta a dos o más empresas para presentar una sola oferta cuando ninguna llega sola a lo que piden las
Bases (experiencia en la especialidad, capítulo RNP, personal, equipos, capacidad de contratación). LinkContrata guarda
el directorio de empresas abiertas a consorcio, las invitaciones entre empresas y los términos del consorcio de cada
oferta. **Tú** (la IA del usuario) analizas, propones y redactas; **la empresa** decide.

Lecturas por `batch`: `get_consortium`, `search_consortium_partners`, `list_consortium_invitations`,
`get_consortium_profile`, `get_flow`, `get_public_opportunity`, `get_bases_section`, `get_bidder_profile`,
`check_experience_threshold`, `get_norm_article`. Escrituras por `execute`, de una en una, **siempre con la
confirmación del usuario en `user_confirmation`** (lo que dijo en el chat): `update_consortium_profile`,
`invite_consortium_partner`, `respond_consortium_invitation`, `save_consortium`. Si dudas de un argumento,
`describe_command`.

## 1. ¿Hace falta un consorcio?

Con el flujo de la oferta (`get_flow`; si es un subflujo de consorcio, su `parent`) y las Bases
(`get_bases_section`: requisitos de calificación y **condiciones de participación en consorcio**):

- compara la experiencia pedida con la de la empresa (`check_experience_threshold`, `get_bidder_profile`) y el capítulo
  RNP;
- di **qué le falta** y si un socio lo cubriría. Solo cuenta la experiencia de los integrantes que **ejecutan** el
  objeto (Reglamento, art. 72.3.c), así que un socio que solo pone capital no suma experiencia;
- anota lo que fijan las Bases: máximo de integrantes, % mínimo de cada uno y/o del que acredita mayor experiencia
  (art. 72.3.d).

Si no hace falta, dilo y no sigas.

## 2. Buscar socios

`search_consortium_partners` con `flow_id` y en `needs` lo que falta («experiencia en saneamiento S/ 2 000 000,
ejecución de obras, Cusco»). Presenta al usuario 3–5 empresas: qué aporta cada una (`matched`, rubros, RNP, capacidades,
experiencia resumida) y su contacto. Advierte que el directorio es **lo que cada empresa declara**: hay que verificar su
RNP en el OECE y su experiencia antes de cerrar.

Si la empresa del usuario no está en el directorio y quiere que también la encuentren, ofrécele abrirla
(`update_consortium_profile` con `open: true`, rubros y contacto) — muéstrale antes exactamente qué verán otras
empresas.

## 3. Invitar

Con el OK del usuario a una empresa concreta y al mensaje (por qué, qué aportaría, qué % propone):
`invite_consortium_partner {flow_id, company_id, message, user_confirmation}`. La otra empresa responde en LinkContrata
o con su IA. Revisa el estado con `get_consortium` (`invitations`).

## 4. Responder una invitación recibida

`list_consortium_invitations` (`direction: "received"`). Resume al usuario el proceso, quién invita y el mensaje.
Advierte: si acepta, su empresa **no puede** presentar oferta propia ni integrar otro consorcio en ese procedimiento
(art. 69.1.d); el servidor lo impide si ya tiene una. Con su decisión:
`respond_consortium_invitation {id, accept, user_confirmation}`.

## 5. Términos del consorcio

Con los integrantes que aceptaron, propón y acuerda con el usuario: % de obligaciones de cada uno (suman 100 %),
obligaciones concretas, quién ejecuta el objeto, representante común (nombre y DNI) y domicilio común. Respeta los
mínimos de las Bases. Guárdalos con `save_consortium` (lee antes `get_consortium` y envía la lista **completa** de
`members`). Repite hasta que `missing` quede vacío.

## 6. La promesa de consorcio

Cuando `missing` esté vacío, redacta la **promesa de consorcio** (Reglamento, art. 69.1.d): integrantes con RUC,
representante común, domicilio común, obligaciones de cada integrante y su porcentaje, el proceso (código y objeto) y
el compromiso de formalizar el **contrato de consorcio** con firmas legalizadas ante notario si obtienen la buena pro
(arts. 88.1.b y 89.1). Usa el formato de las Bases estándar si las Bases lo traen (anexo de promesa de consorcio).
Antes de citar un artículo, léelo con `get_norm_article` (los `legal_basis` de `get_consortium` traen el enlace).

Guárdala en el expediente de la oferta con `save_offer_document` (`key: "promesa_consorcio"`, `kind: "documento"`,
estado `revisar`) para que la empresa la apruebe. Recuerda: se firma con firmas digitales o legalizadas de **todos**
los integrantes; LinkContrata no firma ni presenta nada.

## Si tu IA tiene Gmail conectado

Para un socio que **no** está en LinkContrata, prepara un **borrador** de correo en el Gmail del usuario (qué proceso, qué
aporta el socio, porcentaje propuesto, plazo para responder) y no lo envíes sin su confirmación. Con un socio que sí está
en LinkContrata, usa `invite_consortium_partner`: así la invitación queda registrada para las dos empresas.


## Reglas

- Nunca inventes datos de otra empresa (RUC, experiencia, RNP): usa lo del directorio y pide verificarlo.
- Nunca invites, aceptes ni guardes términos sin preguntarle al usuario; manda su respuesta en `user_confirmation`.
- Una invitación solo la ven las dos empresas: no la menciones a terceros.
