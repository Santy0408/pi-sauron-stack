# Arquitectura

## 1. Visión general

Un único VPS (**sauron**, `51.255.196.60`) ejecuta todos los servicios en Docker. Desde Internet solo están abiertos el **22** (SSH con llave), el **80** y el **443**. Los puertos 80 y 443 son de **Nginx Proxy Manager (NPM)**, que reparte el tráfico según el subdominio. El resto de contenedores no publica ningún puerto: usan `expose` y solo se ven dentro de Docker.

```mermaid
flowchart TB
    subgraph Internet
        U((Navegador))
        DNS[(DNS Nominalia<br/>*.macki4all.es → 51.255.196.60)]
    end

    subgraph sauron["sauron · VPS OVH · Debian 13"]
        direction TB
        subgraph host["Puertos publicados en el host"]
            P80[":80"]
            P443[":443"]
            P81["127.0.0.1:81"]
        end

        subgraph proxy["Red Docker externa: proxy"]
            NPM[npm<br/>jc21/nginx-proxy-manager]
            KUMA[uptime-kuma :3001]
            OST[osticket :80]
            BS[bookstack :80]
            WK[wikijs :3000]
        end

        subgraph int["Redes internas (una por stack)"]
            OSTDB[(osticket-db<br/>MariaDB 10.11)]
            BSDB[(bookstack-db<br/>MariaDB 11.4)]
            WKDB[(wikijs-db<br/>PostgreSQL 16)]
        end
    end

    U -.->|"1: resuelve"| DNS
    U -->|"2: HTTPS"| P443 --> NPM
    U -->|"HTTP, redirige a HTTPS"| P80 --> NPM
    P81 --> NPM
    NPM --> KUMA & OST & BS & WK
    OST --- OSTDB
    BS --- BSDB
    WK --- WKDB
```

## 2. Esquema de contenedores

| Stack | Contenedor | Imagen | Puerto interno | Redes | Persistencia |
|---|---|---|---|---|---|
| npm | `npm` | `jc21/nginx-proxy-manager:latest` | 80, 443, 81 | proxy | `./data`, `./letsencrypt` |
| ukuma | `uptime-kuma` | `louislam/uptime-kuma:2` | 3001 | proxy | volumen `uptime-kuma_kuma` |
| osticket | `osticket` | `devinsolutions/osticket:1.17` | 80 | proxy, osticket-int | (en la BD) |
| osticket | `osticket-db` | `mariadb:10.11` | 3306 | osticket-int | volumen `osticket_db` |
| bookstack | `bookstack` | `linuxserver/bookstack:latest` | 80 | proxy, bookstack-int | volumen `bookstack_config` |
| bookstack | `bookstack-db` | `mariadb:11.4` | 3306 | bookstack-int | volumen `bookstack_db` |
| wikijs | `wikijs` | `requarks/wiki:2` | 3000 | proxy, wikijs-int | (en la BD) |
| wikijs | `wikijs-db` | `postgres:16-alpine` | 5432 | wikijs-int | volumen `wikijs_db` |

**Por qué dos tipos de red:**

- `proxy` es **externa** (se crea una vez con `docker network create proxy`) y la comparten NPM y las aplicaciones. Gracias al DNS interno de Docker, NPM llega a cada aplicación por su nombre (`bookstack:80`).
- Cada stack tiene además su red **interna** (`*-int`), donde solo están la aplicación y su base de datos. NPM no ve las bases de datos, y ninguna base de datos publica puertos.

## 3. Flujo de una petición

```mermaid
sequenceDiagram
    autonumber
    participant N as Navegador
    participant D as DNS (Nominalia)
    participant P as NPM (443)
    participant A as bookstack:80
    participant B as bookstack-db:3306

    N->>D: bookstack.macki4all.es ?
    D-->>N: 51.255.196.60
    N->>P: GET / (TLS, SNI = bookstack.macki4all.es)
    Note over P: Elige el Proxy Host por el nombre<br/>y termina TLS con su certificado Let's Encrypt
    P->>A: GET / (HTTP, red proxy)
    A->>B: SELECT ... (red bookstack-int)
    B-->>A: filas
    A-->>P: HTML
    P-->>N: HTML (HTTPS)
```

## 4. Esquema de red y DNS

| Registro (Nominalia) | Tipo | Valor |
|---|---|---|
| `npm.macki4all.es` | A | 51.255.196.60 |
| `ukuma.macki4all.es` | A | 51.255.196.60 |
| `osticket.macki4all.es` | A | 51.255.196.60 |
| `bookstack.macki4all.es` | A | 51.255.196.60 |
| `wiki.macki4all.es` | A | 51.255.196.60 |

| Puerto en el host | Quién escucha | Accesible desde |
|---|---|---|
| 22/tcp | sshd | Internet (solo con llave) |
| 80/tcp | NPM | Internet (redirige a HTTPS y valida Let's Encrypt) |
| 443/tcp | NPM | Internet |
| 81/tcp | panel de NPM | solo `127.0.0.1` (túnel SSH) o vía `npm.macki4all.es` |

## 5. Modelo de datos

La aplicación central de la base de conocimiento es **BookStack**. Organiza el contenido en una jerarquía fija de cuatro niveles, que es la que se usa para la wiki del proyecto (ver [manual de usuario](user_manual.md)):

```mermaid
erDiagram
    SHELF ||--o{ SHELF_BOOK : agrupa
    BOOK  ||--o{ SHELF_BOOK : "está en"
    BOOK  ||--o{ CHAPTER : contiene
    BOOK  ||--o{ PAGE : contiene
    CHAPTER ||--o{ PAGE : contiene
    PAGE  ||--o{ PAGE_REVISION : "historial"
    USER  ||--o{ PAGE_REVISION : "escribe"
    ROLE  ||--o{ USER : "asigna permisos"

    SHELF {
        int id
        string name
    }
    BOOK {
        int id
        string name
    }
    CHAPTER {
        int id
        int book_id
        string name
    }
    PAGE {
        int id
        int book_id
        int chapter_id
        text html
        text markdown
    }
    PAGE_REVISION {
        int id
        int page_id
        int created_by
        datetime created_at
    }
    USER {
        int id
        string email
    }
    ROLE {
        int id
        string display_name
    }
```

Wiki.js guarda en PostgreSQL las páginas (con su ruta, por ejemplo `/adr/001`), su historial de versiones y los usuarios. Las imágenes de BookStack están en el volumen `bookstack_config`.

## 6. Decisiones de arquitectura

Las decisiones y las alternativas descartadas están en [`docs/adr/`](adr/ADR-001-herramientas-base-conocimiento.md).
