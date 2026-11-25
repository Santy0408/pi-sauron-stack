# Documentación de pi-sauron-stack

Documentación técnica de la infraestructura del servidor **sauron** (`macki4all.es`). Está escrita en Markdown y se versiona en el mismo repositorio que los `compose.yaml` que describe (*Docs as Code*).

## ¿Por dónde empiezo?

| Si eres... | Lee |
|---|---|
| Nuevo en el equipo | [Arquitectura](architecture.md) |
| Quien tiene que desplegarlo | [Despliegue](deployment.md) |
| Usuario de los servicios o de guardia | [Manual de usuario y troubleshooting](user_manual.md) |
| Quien quiere saber el porqué de algo | [Decisiones de arquitectura (ADR)](adr/ADR-001-herramientas-base-conocimiento.md) |

## Convenciones

- Los comandos de los bloques `bash` se han ejecutado y comprobado en sauron.
- Los diagramas están hechos con **Mermaid**: GitHub y GitBook los dibujan directamente.
- Nunca se documentan contraseñas: están en el `.env` de cada stack, que no se sube al repositorio.
