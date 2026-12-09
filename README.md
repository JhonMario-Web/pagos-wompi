# pagos-wompi

Tienda en línea de práctica con pagos en el sandbox de [Wompi](https://wompi.com/), construida como **microservicios desde el primer día** con Java 21, Spring Boot 4.1, RabbitMQ, PostgreSQL, Angular, React y Next.js.

> **Estado:** en construcción. Va en la Fase 0 (esqueleto del monorepo). El avance se ve en los [issues](../../issues) y en la sección [Hoja de ruta](#hoja-de-ruta).
>
> Todo ocurre en el ambiente de pruebas de Wompi, con dinero de prueba: ninguna operación mueve dinero real.

## Qué hace

Una persona elige un producto, paga con tarjeta, Nequi o PSE a través de Wompi y recibe la confirmación por pantalla y por correo. Quien administra la tienda ve los pedidos en un panel con usuario y roles, y un asistente responde preguntas como «¿dónde está mi pedido?».

Lo difícil es que **el pago no ocurre dentro de la tienda**: ocurre en Wompi, que luego avisa por webhook. Ese aviso puede llegar dos veces, tarde, en desorden o ser falso. El sistema está diseñado para que, pase lo que pase, nadie pague dos veces, el inventario no se descuente de más y ningún aviso se pierda.

## Arquitectura

```mermaid
flowchart LR
    subgraph Frontends
        NEXT[web-catalogo-next<br/>Next.js :3000]
        ANG[web-checkout-angular<br/>Angular :4200]
        REACT[web-checkout-react<br/>React :5173]
    end

    WOMPI[(Wompi sandbox)]

    subgraph Backend [Backend · Java 21 + Spring Boot 4.1]
        PAG[ms-pagos :8082<br/>webhook · idempotencia · conciliación]
        PED[ms-pedidos :8081<br/>checkout · saga · JWT]
        INV[ms-inventario :8083<br/>productos · reservas]
        SOP[ms-soporte :8084<br/>asistente RAG]
        MQ{{RabbitMQ}}
    end

    DB[(PostgreSQL + pgvector<br/>una base por servicio)]

    ANG -- REST --> PED
    REACT -- REST --> PED
    NEXT -- REST --> INV
    ANG -. paga en .-> WOMPI
    REACT -. paga en .-> WOMPI
    WOMPI -- webhook --> PAG
    PAG -- consulta / anula --> WOMPI
    PAG <--> MQ
    PED <--> MQ
    INV <--> MQ
    SOP -- HTTP --> PED
    PAG --- DB
    PED --- DB
    INV --- DB
    SOP --- DB
```

- El navegador paga directamente en Wompi; la tienda nunca ve los datos de la tarjeta.
- Wompi avisa a **ms-pagos** por webhook. Desde ahí, los servicios se coordinan **solo por RabbitMQ**: ningún servicio de negocio llama a otro por HTTP ni lee su base de datos.
- **ms-pedidos** guarda una copia local del catálogo a partir de los eventos de **ms-inventario**, así que el checkout funciona aunque inventario esté caído.
- **ms-soporte** es la única excepción: consulta a ms-pedidos en vivo para responder sobre un pedido concreto.

## Lo que demuestra

| Problema | Solución | Dónde |
|---|---|---|
| Avisos falsos de pago | Verificación de la firma SHA-256 de Wompi con comparación en tiempo constante | ms-pagos |
| El mismo aviso llega varias veces | Idempotencia por llave en cada servicio que consume | todos |
| Un consumidor se cae antes de confirmar | Ack manual de RabbitMQ y consumidores idempotentes | ms-inventario |
| Un mensaje defectuoso bloquea la cola | Colas quorum con límite de entregas y cola de mensajes muertos (DLQ) | ms-inventario |
| Los avisos llegan en desorden | Máquina de estados que decide por el timestamp del evento | ms-pedidos |
| Guardar en la base y publicar en la cola no es atómico | Patrón outbox transaccional | ms-pagos, ms-pedidos |
| Pago aprobado pero ya no había stock | Saga con compensación: anula el pago y avisa al cliente | ms-pedidos |
| El webhook nunca llega o Wompi está caído | Conciliación periódica con reintentos y circuit breaker (Resilience4j) | ms-pagos |
| Seguir una compra entre servicios | Correlation ID en logs estructurados y mensajes | todos |

## Tecnologías

| Área | Tecnologías |
|---|---|
| Backend | Java 21, Spring Boot 4.1, Spring Data JPA, Flyway, Spring AMQP, Spring Security con JWT, Resilience4j, Spring AI |
| Mensajería | RabbitMQ 4 (colas quorum, dead-letter exchange, ack manual) |
| Datos | PostgreSQL 17 con pgvector |
| Frontend | Angular (signals, RxJS), React con Vite, Next.js (SSR/SSG), TypeScript |
| Pruebas | JUnit 5, Testcontainers, Awaitility, ArchUnit |
| Infraestructura | Docker, Docker Compose, GitHub Actions |
| IA | Spring AI con Ollama (modelos locales), RAG sobre pgvector, tool calling |

## Proyectos

| Proyecto | Tipo | Puerto | Responsabilidad |
|---|---|---|---|
| `backend/lib-contratos` | Librería Java | — | Eventos, comandos y nombres de colas compartidos |
| `backend/ms-pagos` | Spring Boot | 8082 | Webhook de Wompi, firma, idempotencia, outbox, conciliación |
| `backend/ms-pedidos` | Spring Boot | 8081 | Checkout, estados del pedido, saga, panel con JWT, correo |
| `backend/ms-inventario` | Spring Boot | 8083 | Catálogo, reservas de stock, DLQ |
| `backend/ms-soporte` | Spring Boot | 8084 | Asistente de soporte con RAG y herramientas |
| `frontend/web-checkout-angular` | Angular | 4200 | Checkout del comprador |
| `frontend/web-checkout-react` | React | 5173 | El mismo checkout en React |
| `frontend/web-catalogo-next` | Next.js | 3000 | Catálogo público con renderizado en servidor |

Infraestructura compartida: PostgreSQL `:5432`, RabbitMQ `:5672` (consola `:15672`), Mailpit `:1025` / `:8025`.

## Estructura del repositorio

```
pagos-wompi/
├── backend/          agregador Maven, lib-contratos y los microservicios
├── frontend/         los tres frontends
├── infra/            scripts de PostgreSQL y configuración de RabbitMQ
├── scripts/          utilidades: eventos firmados de Wompi, SQL, GitHub
├── docs/
│   ├── adr/          decisiones de arquitectura
│   └── evidencias/   capturas y mediciones de cada historia
├── .claude/          agentes y skills de Claude Code del proyecto
├── .github/          CI y plantillas de issues y pull requests
└── docker-compose.yml
```

## Cómo correrlo

> Disponible al cerrar el issue 14. Mientras tanto, cada servicio se arranca desde el IDE siguiendo su issue.

Requisitos: Docker Desktop y una cuenta en el sandbox de Wompi.

```bash
git clone https://github.com/JhonMario-Web/pagos-wompi.git
cd pagos-wompi
cp .env.example .env        # llena tus llaves de prueba de Wompi
docker compose up --build
```

| Qué | Dónde |
|---|---|
| Catálogo | http://localhost:3000 |
| Checkout (Angular) | http://localhost:4200 |
| Checkout (React) | http://localhost:5173 |
| Consola de RabbitMQ | http://localhost:15672 |
| Correos de prueba (Mailpit) | http://localhost:8025 |

## Hoja de ruta

| Etapa | Contenido | Estado |
|---|---|---|
| Fase 0 | Monorepo, infraestructura y los ocho proyectos base | En curso |
| Etapa 0 · Pagos distribuidos | Webhook y firma, idempotencia, ack manual, DLQ, orden de eventos, outbox | Pendiente |
| Etapa 1 · Frontends | Checkout en Angular y en React, catálogo en Next.js | Pendiente |
| Etapa 2 · Seguridad y empaquetado | JWT con roles, Testcontainers, Docker Compose y CI | Pendiente |
| Etapa 3 · Distribuidos avanzados | Saga y compensación, resiliencia y conciliación, trazabilidad | Pendiente |
| Etapa 4 · Arquitectura e IA | Hexagonal con una segunda pasarela, ADR, asistente con Spring AI | Pendiente |
| Transversal | Un millón de pedidos y optimización con índices | Pendiente |

## Decisiones de arquitectura

Cada decisión importante queda registrada en [`docs/adr/`](docs/adr) con su contexto, las alternativas y lo que se sacrificó: microservicios desde el inicio, RabbitMQ para la comunicación, una base por servicio, saga con compensación, outbox transaccional y arquitectura hexagonal en ms-pagos.

## Forma de trabajo

- Un issue por actividad, una rama por issue y un pull request por rama.
- Commits en [Conventional Commits](https://www.conventionalcommits.org/es/) con el proyecto como alcance: `feat(ms-pagos): valida la firma de Wompi`.
- Las evidencias de cada historia (capturas, tiempos antes y después) quedan en [`docs/evidencias/`](docs/evidencias).

## Autor

**Jhon Mario Argumedo** · [GitHub](https://github.com/JhonMario-Web)
