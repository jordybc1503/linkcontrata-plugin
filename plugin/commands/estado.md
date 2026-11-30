---
description: Show your identity, company, plan and a LinkContrata dashboard summary. · Muestra tu identidad, empresa, plan y un resumen del panel de LinkContrata.
allowed-tools: mcp__plugin_linkcontrata_linkcontrata__list_commands, mcp__plugin_linkcontrata_linkcontrata__describe_command, mcp__plugin_linkcontrata_linkcontrata__batch, mcp__plugin_linkcontrata_linkcontrata__show_command
---

Lee los comandos `whoami` y `dashboard_summary` en un solo `mcp__plugin_linkcontrata_linkcontrata__batch` y presenta, en
el idioma del usuario y de forma concisa: usuario y empresa, plan y capacidades, lo que le toca a la empresa
(`to_do`), los plazos que vencen en menos de 72 h (`deadlines`), las mejores recomendadas y la actividad reciente de sus
postulaciones. Si faltan primeros pasos (`onboarding`), di cuál sigue. Si el usuario quiere ver el Inicio, muéstralo
con `show_command` (`dashboard_summary`). Si `whoami` indica que no estás autenticado, explica cómo
conectarse (skill `autenticacion`).
