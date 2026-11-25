# Manual de usuario y troubleshooting

## 1. Accesos

| Servicio | URL | Usuario inicial |
|---|---|---|
| Nginx Proxy Manager | https://npm.macki4all.es | El que se creó en el asistente inicial |
| Uptime Kuma | https://ukuma.macki4all.es | El que se creó en el primer acceso |
| osTicket (clientes) | https://osticket.macki4all.es | Abierto: cualquiera puede abrir un ticket |
| osTicket (agentes) | https://osticket.macki4all.es/scp | `ADMIN_USER` del `.env` |
| BookStack | https://bookstack.macki4all.es | `admin@admin.com` / `password` → **cambiarlo nada más entrar** |
| Wiki.js | https://wiki.macki4all.es | Se crea en el asistente del primer acceso |

## 2. BookStack: la wiki del proyecto

BookStack organiza el contenido en **Estantes > Libros > Capítulos > Páginas**. La wiki sigue esta estructura:

```mermaid
flowchart LR
    E1[Estante 1<br/>Visión general] --> L1[Libro: Gestión y planificación]
    E2[Estante 2<br/>Arquitectura] --> L2[Libro: Diseño técnico]
    E3[Estante 3<br/>Operaciones] --> L3[Libro: Manuales de sistema]
    E4[Estante 4<br/>Incidencias] --> L4[Libro: Soporte técnico]
    L1 --> P1[Objetivos y KPIs] & P2[Roles] & P3[Actas y roadmap]
    L2 --> P4[Red y contenedores] & P5[Modelo de datos] & P6[ADRs]
    L3 --> P7[Aprovisionamiento] & P8[Despliegue] & P9[Backups y DRP]
    L4 --> P10[Runbook de caídas] & P11[Post-mortems]
```

Tareas habituales:

- **Crear un libro:** *Books → Create New Book*. Después, en el estante: *Edit → arrastrar el libro*.
- **Escribir una página:** dentro del libro, *New Page*. El editor es WYSIWYG; también se puede cambiar a Markdown en *Settings → Customization → Page Editor*.
- **Ver quién cambió algo:** en la página, *Revisions*. Muestra cada versión con su autor y fecha, y permite restaurarla.
- **Asignar un responsable a una página:** con la etiqueta `owner: <nombre>` en *Tags* (buena práctica de *ownership*).

## 3. Wiki.js: bitácora y decisiones

Wiki.js se usa para los documentos en Markdown que cambian a menudo: **ADRs**, **registro de errores** y **actas**.

- **Nueva página:** botón *New Page*, elegir la ruta (por ejemplo `adr/002-proxy-inverso`) y el editor **Markdown**.
- **Diagramas:** un bloque ` ```mermaid ` se dibuja en la vista previa, igual que en GitHub.
- **Historial:** menú de la página → *History*.
- **Navegación:** *Administration → Navigation* para fijar el menú lateral (ADR, Incidencias, Actas).

Plantilla de ADR:

```markdown
# ADR-00X: <decisión>
- Estado: Aceptada | Sustituida por ADR-00Y
- Fecha: AAAA-MM-DD
## Contexto
## Decisión
## Alternativas descartadas
## Consecuencias
```

## 4. Uptime Kuma

*Add New Monitor → HTTP(s)* con la URL pública de cada servicio y un intervalo de 60 s. Si un servicio cae, el panel lo marca en rojo.

## 5. Troubleshooting

| Síntoma | Causa | Solución |
|---|---|---|
| `docker compose up` falla con `address already in use` en el 80/443 | Hay un nginx o apache del sistema usando el puerto | `sudo ss -tlnp \| grep -E ':(80\|443)\b'` y `sudo systemctl disable --now nginx` |
| NPM: *Internal Error* al pedir el certificado | El subdominio todavía no resuelve a la IP del servidor | `Resolve-DnsName <host> -Server 8.8.8.8`; esperar a que propague y repetir |
| **502 Bad Gateway** en un subdominio | El contenedor no está en la red `proxy` o el *Forward Hostname*/puerto están mal | `docker network inspect proxy`; revisar la tabla del [paso 7 del despliegue](deployment.md#7-proxy-hosts-y-certificados-en-npm) |
| `network proxy declared as external, but could not be found` | No se ha creado la red | `docker network create proxy` (o `./scripts/preparar.sh`) |
| BookStack: enlaces o CSS rotos, redirige a `http://` | `APP_URL` no coincide con el dominio real | Corregir `APP_URL` en `compose.yaml` y `docker compose up -d` |
| BookStack: *The application key is missing* | `APP_KEY` vacía en `.env` | `echo "APP_KEY=base64:$(openssl rand -base64 32)" >> .env` y reiniciar |
| Uptime Kuma desconecta continuamente | El Proxy Host no tiene activados los *Websockets* | Activar *Websockets Support* en NPM |
| osTicket no termina de instalarse | `INSTALL_EMAIL` igual que `ADMIN_EMAIL` | Deben ser distintos; `docker compose down -v` y volver a levantar |
| Uptime Kuma sale con la interfaz antigua | La etiqueta `latest` es la v1 | Usar `louislam/uptime-kuma:2` |
| El contenedor de la app arranca antes que la BD y falla | La BD aún no está lista | El `healthcheck` + `depends_on: condition: service_healthy` lo evita; `docker compose logs db` |

Comandos de diagnóstico:

```bash
docker compose -f ~/stacks/<stack>/compose.yaml logs --tail 50
docker ps -a --format 'table {{.Names}}\t{{.Status}}'
docker stats --no-stream
```
