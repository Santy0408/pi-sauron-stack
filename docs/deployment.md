# Guía de despliegue

Cómo montar toda la infraestructura **desde un servidor vacío**. Basta con seguir los pasos en orden: no hace falta nada que no esté en esta guía.

```mermaid
flowchart LR
    A[1. Requisitos] --> B[2. Docker] --> C[3. Clonar repo] --> D[4. preparar.sh]
    D --> E[5. NPM] --> F[6. Servicios] --> G[7. Proxy Hosts + SSL] --> H[8. Comprobar]
```

## 1. Requisitos previos

| Requisito | Valor usado en producción |
|---|---|
| Servidor | VPS con Debian 13, 2 vCPU, 4 GB RAM, 40 GB de disco |
| Usuario | Usuario no root con `sudo` (en sauron: `santiago`) y acceso SSH con llave |
| Puertos abiertos | 22, 80 y 443/tcp |
| Dominio | Registros **A** de `npm`, `ukuma`, `osticket`, `bookstack` y `wiki` apuntando a la IP del servidor |

Comprueba el DNS desde tu PC antes de empezar (Let's Encrypt falla si el nombre no resuelve):

```powershell
Resolve-DnsName bookstack.macki4all.es -Server 8.8.8.8
```

## 2. Instalar Docker

```bash
sudo apt update && sudo apt install -y ca-certificates curl git
curl -fsSL https://get.docker.com | sudo sh
sudo usermod -aG docker $USER      # para usar docker sin sudo
exit                               # cerrar sesión y volver a entrar para aplicar el grupo
```

Comprobación:

```bash
docker version --format '{{.Server.Version}}'
docker compose version
```

## 3. Clonar el repositorio

```bash
git clone https://github.com/Santy0408/pi-sauron-stack.git ~/pi-sauron-stack
cd ~/pi-sauron-stack
```

## 4. Preparar el servidor

```bash
./scripts/preparar.sh
```

Hace tres cosas: para cualquier `nginx` o `apache2` del sistema que tenga ocupados el 80 o el 443, crea la red Docker externa `proxy` y crea la carpeta `~/stacks`.

## 5. Desplegar Nginx Proxy Manager

```bash
./scripts/desplegar.sh npm
```

`desplegar.sh <stack>` copia `stacks/<stack>/compose.yaml` a `~/stacks/<stack>/`. Si el stack tiene `.env.example`, genera un `.env` con contraseñas aleatorias (`openssl rand`) y permisos `600`, y luego ejecuta `docker compose up -d`. Si el `.env` ya existe, **no lo sobrescribe**.

El panel de NPM solo escucha en `127.0.0.1:81`. Para el primer acceso, abre un túnel SSH desde tu PC:

```bash
ssh -L 8181:127.0.0.1:81 santiago@51.255.196.60
```

Abre `http://localhost:8181` y crea el usuario administrador en el asistente inicial.

## 6. Desplegar los servicios

```bash
./scripts/desplegar.sh ukuma
./scripts/desplegar.sh osticket
./scripts/desplegar.sh bookstack
./scripts/desplegar.sh wikijs
```

Variables de entorno de cada stack (en `~/stacks/<stack>/.env`, generadas automáticamente):

| Stack | Variable | Descripción |
|---|---|---|
| osticket | `DB_ROOT_PASS`, `DB_PASS` | Contraseñas de MariaDB (root y usuario `osticket`) |
| osticket | `INSTALL_SECRET` | Sal de cifrado de osTicket |
| osticket | `ADMIN_USER`, `ADMIN_EMAIL`, `ADMIN_PASS` | Administrador del panel `/scp` |
| bookstack | `APP_KEY` | Clave de cifrado de Laravel, con el formato `base64:...` |
| bookstack | `DB_ROOT_PASS`, `DB_PASS` | Contraseñas de MariaDB |
| wikijs | `DB_PASS` | Contraseña del usuario `wikijs` de PostgreSQL |

Para ver una credencial generada (**no la copies en documentos ni en capturas**):

```bash
grep ADMIN_PASS ~/stacks/osticket/.env
```

## 7. Proxy Hosts y certificados en NPM

En NPM, ve a **Hosts → Proxy Hosts → Add Proxy Host** y crea uno por servicio:

| Domain Names | Scheme | Forward Hostname | Forward Port | Websockets |
|---|---|---|---|---|
| `npm.macki4all.es` | http | `npm` | 81 | no |
| `ukuma.macki4all.es` | http | `uptime-kuma` | 3001 | **sí** |
| `osticket.macki4all.es` | http | `osticket` | 80 | no |
| `bookstack.macki4all.es` | http | `bookstack` | 80 | no |
| `wiki.macki4all.es` | http | `wikijs` | 3000 | **sí** |

En la pestaña **SSL** de cada uno: *Request a new SSL Certificate*, **Force SSL** y **HTTP/2 Support**. El *Forward Hostname* es el **nombre del contenedor**, porque NPM y las aplicaciones están en la misma red `proxy`.

## 8. Comprobación

```bash
docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'
docker network inspect proxy --format '{{range .Containers}}{{.Name}} {{end}}'
for h in npm ukuma osticket bookstack wiki; do
  curl -s -o /dev/null -w "$h.macki4all.es -> %{http_code}\n" https://$h.macki4all.es
done
```

Resultado esperado: solo `npm` publica puertos (`0.0.0.0:80`, `0.0.0.0:443` y `127.0.0.1:81`); todos los contenedores web aparecen en la red `proxy`; y cada URL devuelve `200` o `302`.

## 9. Actualizar un servicio

```bash
cd ~/stacks/bookstack
docker compose pull && docker compose up -d
docker image prune -f
```

## 10. Copias de seguridad

```bash
mkdir -p ~/backups
docker exec bookstack-db sh -c 'mariadb-dump -u root -p"$MARIADB_ROOT_PASSWORD" bookstack' > ~/backups/bookstack_$(date +%F).sql
docker exec wikijs-db pg_dump -U wikijs wiki > ~/backups/wikijs_$(date +%F).sql
```
