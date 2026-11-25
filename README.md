# pi-sauron-stack

Infraestructura *self-hosted* del servidor **sauron** (VPS de OVH, Debian 13) bajo el dominio **macki4all.es**. Todos los servicios se ejecutan en Docker detrás de un único proxy inverso con HTTPS.

> Proyecto de la práctica **PI-1. Documentación y gestión del conocimiento** (2º CFGS ASIR). Sigue la filosofía *Docs as Code*: la documentación vive en `docs/`, junto al código que describe, y se versiona con él.

## Visión general

| Servicio | URL | Para qué sirve |
|---|---|---|
| Nginx Proxy Manager | https://npm.macki4all.es | Proxy inverso, certificados Let's Encrypt |
| Uptime Kuma | https://ukuma.macki4all.es | Monitorización y alertas de caída |
| osTicket | https://osticket.macki4all.es | Gestión de incidencias (tickets) |
| BookStack | https://bookstack.macki4all.es | Wiki del proyecto (estantes, libros, páginas) |
| Wiki.js | https://wiki.macki4all.es | Base de conocimiento en Markdown (ADRs, bitácora) |

```mermaid
flowchart LR
    U((Usuario)) -->|HTTPS 443| NPM[Nginx Proxy Manager]
    NPM --> K[Uptime Kuma]
    NPM --> T[osTicket]
    NPM --> B[BookStack]
    NPM --> W[Wiki.js]
```

## Tecnologías

- **Debian 13** en un VPS de OVH (2 vCPU, 4 GB RAM, 40 GB).
- **Docker** y **Docker Compose**: un stack por servicio en `stacks/<servicio>/compose.yaml`.
- **Nginx Proxy Manager** con certificados **Let's Encrypt**.
- Bases de datos: **MariaDB** (osTicket, BookStack) y **PostgreSQL** (Wiki.js).
- DNS en **Nominalia**.

## Estructura del repositorio

```text
.
├── README.md            <- esta portada
├── docs/                <- documentación completa (Docs as Code)
├── stacks/              <- un compose.yaml (+ .env.example) por servicio
└── scripts/             <- preparar.sh y desplegar.sh
```

## Documentación

| Documento | Contenido |
|---|---|
| [Arquitectura](docs/architecture.md) | Diagramas de red, contenedores y modelo de datos |
| [Despliegue](docs/deployment.md) | Guía paso a paso desde un servidor vacío |
| [Manual de usuario](docs/user_manual.md) | Uso de cada servicio y *troubleshooting* |
| [Decisiones (ADR)](docs/adr/) | Por qué se eligieron las herramientas |

**Inicio rápido** (en el servidor, con Docker instalado):

```bash
git clone https://github.com/Santy0408/pi-sauron-stack.git && cd pi-sauron-stack
./scripts/preparar.sh
./scripts/desplegar.sh npm
```

Autor: Santiago Fernández Sepúlveda
