# Pagos Wompi

Tienda en línea de práctica con pagos en el sandbox de Wompi, construida como microservicios desde el primer día. Es un proyecto de aprendizaje para el CV: el objetivo es dominar estas tecnologías y poder defender cada decisión en una entrevista. Explica el porqué de lo que hagas en español sencillo.

El plan completo (arquitectura, ruta, los 21 issues con su paso a paso y las convenciones) está en el artefacto del proyecto: https://claude.ai/artifact/TquTHwYWmVtbkHFvKyWqWW — léelo con la herramienta Artifact (acción `read`) cuando necesites el detalle de un issue. Es la fuente de verdad; si este archivo y el artefacto se contradicen, avisa.

## Estado actual

Fase 0 terminada (sin commit aún): infraestructura en Docker (puertos solo en 127.0.0.1), agregador Maven, lib-contratos vacía, los 4 ms-* generados (Spring Boot 4.1.3, Spring AI 2.0.3 en ms-soporte) y los 3 frontends (Angular 22, React 19 + Vite 8, Next 16). Los 21 issues existen en GitHub (#1–#21). Las pruebas `contextLoads` están con `@Disabled` hasta el issue 13. El PostgreSQL nativo del Mac (EDB) está desactivado para liberar el 5432. Siguiente: issue 1. Actualiza esta sección al cerrar cada issue.

## Estructura

```
backend/     agregador Maven (pom.xml, mvnw) + lib-contratos y ms-*
  lib-contratos/   Java puro: records de eventos/comandos y Mensajeria (nombres de exchanges)
  ms-pagos/        :8082  webhook de Wompi, firma, idempotencia, outbox, conciliación
  ms-pedidos/      :8081  checkout, saga, panel con JWT, correo
  ms-inventario/   :8083  productos, reservas, DLQ
  ms-soporte/      :8084  asistente con Spring AI (RAG + tools)
frontend/    web-checkout-angular :4200 · web-checkout-react :5173 · web-catalogo-next :3000
infra/       postgres/01-bases.sql · rabbitmq/rabbitmq.conf
scripts/     wompi/ (checkout.html, enviar-evento.sh) · sql/ · github/
docs/        adr/ · evidencias/
```

Infraestructura en Docker: PostgreSQL 17 + pgvector :5432 (bases pagos, pedidos, inventario, soporte), RabbitMQ :5672 con consola :15672 (usuario tienda/tienda), Mailpit :1025/:8025.

## Decisiones tomadas (no las reabras sin que el usuario lo pida)

- Microservicios desde el día 1; el monolito queda para otro proyecto.
- Colas con RabbitMQ (Spring AMQP, colas quorum, DLX/DLQ, ack manual). No AWS SQS, ElasticMQ ni LocalStack.
- Ningún servicio de negocio llama a otro por HTTP ni lee su base: se comunican por RabbitMQ. Excepción: ms-soporte consulta ms-pedidos en vivo.
- ms-pedidos guarda una copia local del catálogo con los eventos `ProductoActualizado` de ms-inventario.
- ms-pagos es el único que llama a la API de Wompi (anular y conciliar, con Resilience4j).
- Java 21, Spring Boot 4.1, Jackson 3 (`tools.jackson.databind`).

## Convenciones de backend

- Paquete `co.jhonargumedo.<servicio>`; una carpeta por parte del negocio; lo técnico en `config/`, `outbox/`, `compartido/`.
- Inyección por constructor con `private final` + `@RequiredArgsConstructor`. Nunca `@Autowired` en campos.
- Controladores delgados; reglas en la entidad o el servicio; `@Transactional` solo en servicios.
- Entidades con comportamiento, sin setters; solo `@Getter` de Lombok, nunca `@Data`.
- Dinero en centavos con `long`; fechas con `Instant` y `TIMESTAMPTZ`.
- Esquema solo con Flyway en `src/main/resources/db/migration/`; una migración aplicada nunca se edita.
- Todo consumidor de cola es idempotente; todo evento se publica por el outbox (desde el issue 8).
- Errores con `ProblemDetail`; nunca trazas al cliente. Logs con marcadores, nunca llaves ni datos de tarjeta.
- Pruebas: unitarias `*Test`, integración `*IT` con Testcontainers contra PostgreSQL y RabbitMQ reales; nunca H2.

## Convenciones de frontend

TypeScript estricto sin `any`; la URL de la API sale de configuración; ningún secreto en el navegador; pesos con `Intl.NumberFormat('es-CO', {style: 'currency', currency: 'COP'})`; cada pantalla maneja cargando, error, vacío y con datos.

## Comandos

```
docker compose up -d                       # infraestructura
cd backend && ./mvnw -q install -DskipTests # compilar todo
cd backend && ./mvnw -pl ms-pagos -am verify # pruebas de un servicio (-am compila también lib-contratos)
./scripts/wompi/enviar-evento.sh [TX] [ESTADO] [MONTO] [TS] [REF]   # evento firmado a ms-pagos
```

## Flujo de trabajo

- Un issue de GitHub por actividad, una rama por issue (`feat/03-idempotencia`), un pull request con `Closes #N`, fusión con squash.
- Commits en Conventional Commits con el proyecto como alcance: `feat(ms-pagos): valida la firma de Wompi`.
- `main` siempre compila. Nunca hagas commit, push ni fusiones sin que el usuario lo pida.
- El `.env` nunca entra a Git; revisa `git status` antes de cada commit.
- Evidencias de cada historia (capturas, tiempos antes/después) en `docs/evidencias/`.

## Agentes y skills del proyecto

- Agentes en `.claude/agents/`: `dev-back`, `dev-front`, `qa`, `devops`, `revisor`.
- Skills en `.claude/skills/`: `/implementar-issue N`, `/probar-pago`, `/historia-entrevista N`.
