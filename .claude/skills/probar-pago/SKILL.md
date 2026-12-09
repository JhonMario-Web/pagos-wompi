---
name: probar-pago
description: Prueba de punta a punta el flujo de pago de pagos-wompi (evento firmado → ms-pagos → RabbitMQ → ms-pedidos → ms-inventario) y reporta en qué punto falla. Úsala después de cambiar cualquier ms-*, cuando el usuario diga "prueba el pago" o escriba /probar-pago.
---
# Probar el flujo de pago

Adapta la prueba a lo que ya existe en el repo: en los primeros issues no están todos los servicios ni todas las tablas. Revisa primero qué hay y salta lo que todavía no aplica, diciéndolo.

## 1. Infraestructura
- `docker compose ps`: PostgreSQL y RabbitMQ deben estar `healthy`. Si no, `docker compose up -d` y espera a que lo estén.
- Servicios: `curl -s localhost:8082/actuator/health` (ms-pagos), `:8081` (ms-pedidos), `:8083` (ms-inventario). Si alguno no responde, dile al usuario cuál debe arrancar; no lo arranques en segundo plano sin avisar.

## 2. Datos de partida
- Anota el estado inicial: `docker exec pg psql -U postgres -d inventario -c "select id, stock from producto"` y `docker exec pg psql -U postgres -d pedidos -c "select referencia, estado from pedido"`.
- Si el usuario pide empezar limpio, reinicia los datos con los comandos del issue 4 del artefacto, avisando antes de borrar.

## 3. Caso feliz
- Envía un evento aprobado: `./scripts/wompi/enviar-evento.sh tx-$(date +%s) APPROVED 5000000 $(date +%s) pedido-001` (usa la referencia y el monto de un pedido que exista).
- Espera unos segundos y comprueba: el pedido cambió de estado en la base `pedidos` y el stock bajó en la base `inventario`.

## 4. Duplicado
- Envía el mismo evento otra vez con el mismo timestamp. El estado y el stock no deben cambiar de nuevo.

## 5. Error
- Envía un evento con firma inválida: `SECRETO_FALSO=otro ./scripts/wompi/enviar-evento.sh` → debe responder 401.

## 6. Si algo falla, localízalo
- Revisa las colas en RabbitMQ: `curl -s -u tienda:tienda localhost:15672/api/queues | jq '.[] | {name, messages, messages_unacknowledged}'`. Mensajes acumulados en una cola indican qué consumidor no está procesando; mensajes en una `-dlq` indican errores repetidos.
- Revisa el outbox si existe: `select id, enviado_en from outbox order by id desc limit 5` en la base del servicio que publica.
- Pide al usuario el log del servicio sospechoso si no puedes leerlo.

## Reporte
Tabla con cada caso (feliz, duplicado, error): qué se esperaba, qué pasó y si pasó o falló. Si falló, en qué servicio y la causa probable explicada en español sencillo.
