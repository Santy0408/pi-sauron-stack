# ADR-001: Herramientas para la base de conocimiento del proyecto

- **Estado:** Aceptada
- **Fecha:** 2026-11-25
- **Responsable:** Santiago Fernández Sepúlveda

## Contexto

Además de la documentación técnica en Markdown de este repositorio (*Docs as Code*), el proyecto necesita una base de conocimiento colaborativa para todo lo que no es código: decisiones de diseño, actas, reparto de tareas, incidencias y post-mortems. Los requisitos son que sea **autohospedada** (los datos no salen de nuestro servidor), **gratuita**, **multiusuario** y que se pueda desplegar en Docker detrás de nuestro NPM.

## Matriz de decisión

Puntuación de 1 (malo) a 5 (muy bueno).

| Criterio | Obsidian | Joplin | Trilium (TriliumNext) | BookStack | Wiki.js | Confluence | Notion |
|---|---|---|---|---|---|---|---|
| Privacidad y propiedad de los datos | 5 (ficheros locales) | 5 (local, sync cifrado E2E) | 5 (self-hosted) | 5 (self-hosted) | 5 (self-hosted) | 2 (SaaS de Atlassian) | 1 (SaaS) |
| Colaboración en equipo / sincronización | 2 (Sync de pago o Git) | 2 (sync, sin edición simultánea) | 3 (notas compartidas, enfoque personal) | 4 (usuarios, roles y permisos) | 5 (roles, permisos y sincronización con Git) | 5 (tiempo real) | 5 (tiempo real) |
| Markdown y plugins | 5 (Markdown nativo, miles de plugins) | 4 (Markdown, plugins) | 3 (WYSIWYG + Markdown, scripts) | 3 (WYSIWYG; editor Markdown opcional) | 5 (Markdown, Mermaid, módulos) | 3 (WYSIWYG, Marketplace) | 3 (bloques, exporta a Markdown) |
| Facilidad de despliegue | 5 (app de escritorio, sin servidor) | 4 (app + servidor de sync opcional) | 4 (1 contenedor) | 4 (app + MariaDB) | 4 (app + PostgreSQL) | 5 (SaaS, sin servidor) | 5 (SaaS, sin servidor) |
| Coste | Gratis (Sync de pago) | Gratis (Cloud de pago) | Gratis, open source | Gratis, open source | Gratis, open source | De pago a partir de 10 usuarios | Freemium |
| Alojamiento | Local | Local + sync | Self-hosted | Self-hosted | Self-hosted | Cloud | Cloud |
| Formato | Markdown | Markdown | WYSIWYG / Markdown | WYSIWYG / Markdown | Markdown / WYSIWYG | WYSIWYG | WYSIWYG |
| **Total (sobre 20)** | 17 | 15 | 15 | **16** | **19** | 15 | 14 |

## Cuándo usar cada una

| Herramienta | Úsala cuando... |
|---|---|
| Repositorio Git (Markdown) | Lo que documentas está ligado al código: despliegue, `compose`, scripts. **Siempre.** |
| BookStack | El equipo quiere una "Wikipedia interna" estructurada en estantes y libros, fácil para perfiles no técnicos. |
| Wiki.js | El equipo técnico escribe en Markdown y quiere historial, Mermaid y sincronización con Git. |
| Confluence | La empresa ya usa Jira/Atlassian y paga licencias. |
| Notion | Equipos pequeños sin requisitos de soberanía de los datos. |
| Obsidian / Joplin / Trilium | Notas **personales**: chuletas, apuntes, investigación. No como wiki oficial. |

## Decisión

Se despliegan **BookStack** y **Wiki.js** en sauron, cada una con su propia base de datos y detrás de NPM con HTTPS:

- **BookStack** (`bookstack.macki4all.es`) es la wiki "oficial" del proyecto, con la estructura de estantes del anexo de la práctica: visión general, arquitectura, operaciones e incidencias.
- **Wiki.js** (`wiki.macki4all.es`) es el cuaderno de bitácora técnico: ADRs, registro de errores y actas en Markdown con Mermaid, igual que este repositorio.

## Alternativas descartadas

- **Confluence / Notion:** SaaS; los datos quedan en un tercero y el plan de equipo es de pago.
- **Obsidian / Joplin:** pensadas para notas personales; sin permisos por usuario ni acceso web común.
- **Trilium:** muy potente para un solo usuario, pero su modelo de colaboración es limitado.

## Consecuencias

- Hay dos aplicaciones más que mantener (actualizaciones y backups: ver [despliegue](../deployment.md#9-actualizar-un-servicio)).
- Para **no duplicar**, lo que ya está en este repositorio (despliegue, `compose`) no se copia en las wikis: se enlaza.
