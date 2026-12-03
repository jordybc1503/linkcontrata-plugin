---
name: roles-y-permisos
description: Manage who can do what in the user's LinkContrata company — the base roles (Visor, Gestor, Administrador), the company's own roles built from permissions, and which person has which role. Use it when the user says "crea un rol que solo edite los datos del postor", "dale a María el rol X", "qué puede hacer cada rol", "quítale postular a Pedro", "who can edit the Cerebro?". Admin only. · Gestiona quién puede hacer qué en la empresa del usuario en LinkContrata: los roles base (Visor, Gestor, Administrador), los roles propios armados con permisos y qué rol tiene cada persona. Úsala cuando el usuario diga «crea un rol que solo edite los datos del postor», «dale a María el rol X», «qué puede hacer cada rol» o «quítale postular a Pedro». Solo administradores.
argument-hint: "[lo que debe poder hacer el rol, o a quién]"
allowed-tools: mcp__plugin_linkcontrata_linkcontrata__list_commands, mcp__plugin_linkcontrata_linkcontrata__describe_command, mcp__plugin_linkcontrata_linkcontrata__batch, mcp__plugin_linkcontrata_linkcontrata__execute
---

# Roles y permisos

Lo mismo que Configuración → Roles y permisos en la web. Quien lo pide suele no ser técnico: habla de lo que la persona
**podrá hacer**, nunca de keys ni de JSON (salvo que lo pida). Guía: `get_help` con `gestion-de-usuarios-y-roles`.

| Comando | Herramienta | Para qué |
|---|---|---|
| `list_roles` | `batch` | Permisos que existen (con su descripción), roles base y roles propios con cuántas personas los tienen. **Empieza aquí.** |
| `list_users` | `batch` | Las personas: id, nombre, email, rol base y `custom_role_id`. |
| `create_role` | `execute` | Crear un rol propio: `name`, `description`, `permissions` (keys de list_roles). |
| `update_role` | `execute` | Cambiar nombre, descripción o permisos (`permissions` reemplaza la lista). Afecta a todos los que lo tienen. |
| `delete_role` | `execute` | Borrar un rol que nadie tiene. |
| `set_user_role` | `execute` | Rol base (`viewer`, `manager`, `admin`) y/o rol propio (`custom_role_id`; `null` lo quita). |

## Cómo funciona

- Todos pueden **ver** la información de la empresa; los permisos son para **cambiar** cosas.
- Roles base: **Visor** (solo ve), **Gestor** (Cerebro, datos del postor, postulaciones, consorcios, personal, alertas),
  **Administrador** (todo). No se cambian.
- Un rol propio **reemplaza** los permisos del rol base de quien lo tenga. Nunca se da a un administrador.
- Editar la empresa, gestionar usuarios y la facturación son solo del Administrador (no van en un rol propio).

## Crear y asignar un rol

1. `batch`: `whoami` + `list_roles` + `list_users`. Si `whoami` no es admin, dile que esto lo hace un administrador.
2. Traduce lo que pide a permisos, partiendo de un rol base si lo describe así («como un gestor pero sin postular» =
   los del Gestor menos `flows.manage`). Si ya hay un rol propio igual, ofrécelo en vez de crear otro.
3. **Confirma** en palabras: nombre del rol, qué podrá hacer (con la descripción de cada permiso) y a quién se le da.
4. `execute` → `create_role`; luego `set_user_role` con el `id` que devolvió y el `user_id` de list_users.
5. Cuéntale el resultado como lo vería en la web: «María ahora tiene el rol Solo postor: puede editar los datos del postor».

## Reglas

- Nunca crees, cambies ni borres sin confirmación. Un token de solo lectura no puede escribir (`WRITE_NOT_ALLOWED`).
- Si hay dos personas con el mismo nombre, pregunta por el email.
- Un rol que alguien tiene no se borra (422): primero cámbiale el rol a esas personas, con su acuerdo.
