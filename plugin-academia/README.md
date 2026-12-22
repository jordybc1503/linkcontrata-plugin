# LinkContrata Academia — plugin para instructores

Arma y mantén tus cursos de [LinkContrata Academia](https://academia.linkcontrata.lat) conversando con tu IA: temario por
módulos, lecciones, archivos para descargar, páginas interactivas, prácticas, exámenes y trabajos. Todo nace en borrador y lo publica un
administrador de la academia. Lo mismo se puede hacer a mano en el panel de la academia.

## Antes de empezar

1. Tu cuenta de la academia tiene rol de **instructor** (lo da un administrador).
2. Tienes una cuenta en [linkcontrata.lat](https://linkcontrata.lat) y la **vinculaste**: en la academia, **Panel →
   Vincular mi cuenta de LinkContrata**.

## Instalar

**Claude Code** (terminal o la pestaña Code de Claude Desktop):

```
/plugin marketplace add jordybc1503/linkcontrata-plugin
/plugin install linkcontrata-academia@linkcontrata
```

Luego `/mcp` → `linkcontrata` → **Authenticate** e inicia sesión con tu usuario de LinkContrata.

**Claude (web o escritorio) sin Claude Code:** en Ajustes → Conectores añade el conector personalizado
`https://linkcontrata.lat/mcp`. Las instrucciones de las skills también están en la guía
[Crear cursos con tu IA](https://linkcontrata.lat/ayuda/crear-cursos-con-tu-ia).

## Qué trae

| Skill | Para qué |
| --- | --- |
| `crear-curso-academia` | El curso de principio a fin: temario por módulos con objetivo y horas, lecciones citando la norma, tipo de lección, archivos, prácticas, exámenes y trabajos, y envío a revisión. |
| `pagina-interactiva` | Una página HTML interactiva para una lección (simulador, ejercicio que se corrige solo, diagrama): la arma, la prueba y la sube. |

Pídelo con tus palabras: *«arma un programa de 24 horas sobre la oferta económica»*, *«haz un simulador del puntaje para
la lección 4»*, *«sube esta plantilla a la lección 2»*, *«envía el curso a revisión»*.
