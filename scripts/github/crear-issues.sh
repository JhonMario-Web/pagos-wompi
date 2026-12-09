#!/bin/zsh
# Crea los 21 issues del proyecto con su etiqueta, su milestone y un cuerpo con la plantilla.
# Si un issue con el mismo título ya existe, lo salta (se puede correr varias veces).
# Correr después de preparar.sh.
set -e

PLAN="https://claude.ai/artifact/TquTHwYWmVtbkHFvKyWqWW"
existentes=$(gh issue list --state all --limit 200 --json title --jq '.[].title')

while IFS='|' read -r titulo etiquetas hito donde terminaste rama; do
  [[ -z "$titulo" ]] && continue
  if print -r -- "$existentes" | grep -qxF "$titulo"; then
    echo "Ya existe: $titulo"
    continue
  fi
  cuerpo="## Objetivo
$titulo. El paso a paso completo está en el plan del proyecto: $PLAN

## Dónde
$donde

## Terminaste cuando
- [ ] $terminaste

## Rama
\`$rama\`"
  gh issue create --title "$titulo" --label "$etiquetas" --milestone "$hito" --body "$cuerpo"
done <<'EOF'
Issue 1: Primer evento de Wompi|etapa-0,backend|Etapa 0: Pagos distribuidos|ms-pagos|Ves el JSON real de una transacción aprobada en la consola de ms-pagos.|feat/01-primer-evento
Issue 2: Validar la firma|etapa-0,backend|Etapa 0: Pagos distribuidos|ms-pagos|Eventos sin firma o con firma falsa dan 401 y explicas por qué `isEqual`.|feat/02-firma
Issue 3: Idempotencia y publicar el pago|etapa-0,backend|Etapa 0: Pagos distribuidos|ms-pagos|Tres envíos del mismo evento publican 3 mensajes sin protección y 1 con ella.|feat/03-idempotencia
Issue 4: Pedidos e inventario reaccionan al pago|etapa-0,backend|Etapa 0: Pagos distribuidos|ms-pedidos, ms-inventario|El stock queda en 7 sin protección y en 9 con ella, entre tres servicios.|feat/04-consumidores
Issue 5: Ack manual y reentrega silenciosa|etapa-0,backend|Etapa 0: Pagos distribuidos|ms-inventario|Provocas el doble descuento al caer antes del ack y lo evitas con idempotencia en el consumidor.|feat/05-reentrega
Issue 6: DLQ y mensaje envenenado|etapa-0,backend|Etapa 0: Pagos distribuidos|ms-inventario|Un mensaje defectuoso pasa a la DLQ sin frenar la fila y lo reprocesas desde `/admin/dlq`.|feat/06-dlq
Issue 7: Eventos fuera de orden|etapa-0,backend|Etapa 0: Pagos distribuidos|ms-pedidos|El estado final es correcto sin importar el orden de llegada (máquina de estados por timestamp).|feat/07-maquina-estados
Issue 8: Outbox|etapa-0,backend|Etapa 0: Pagos distribuidos|ms-pagos, ms-pedidos|Si RabbitMQ cae después de guardar, el evento sale igual cuando vuelve.|feat/08-outbox
Issue 9: Checkout en Angular|etapa-1,frontend,backend|Etapa 1: Frontends|web-checkout-angular, ms-pedidos|El usuario vuelve de Wompi y la pantalla refleja el estado, incluso mientras se confirma.|feat/09-checkout-angular
Issue 10: Checkout en React|etapa-1,frontend|Etapa 1: Frontends|web-checkout-react|Explicas tres diferencias conceptuales reales entre Angular y React.|feat/10-checkout-react
Issue 11: Catálogo en Next.js|etapa-1,frontend,backend|Etapa 1: Frontends|web-catalogo-next, ms-inventario|«Ver código fuente» ya trae el contenido y explicas por qué un e-commerce usa SSR.|feat/11-catalogo-next
Issue 12: Seguridad con JWT|etapa-2,backend|Etapa 2: Seguridad y empaquetado|ms-pedidos|Un operario recibe 403 al anular y explicas por qué el webhook no usa JWT.|feat/12-seguridad-jwt
Issue 13: Pruebas con Testcontainers|etapa-2,backend|Etapa 2: Seguridad y empaquetado|todos los ms|`./mvnw verify` levanta PostgreSQL y RabbitMQ reales y todo pasa.|test/13-integracion
Issue 14: Todo arranca con un comando|etapa-2,infra|Etapa 2: Seguridad y empaquetado|todos, .github|Alguien clona el repo, corre `docker compose up` y funciona; el CI pasa en cada push.|ci/14-docker-ci
Issue 15: Saga y compensación|etapa-3,backend|Etapa 3: Distribuidos avanzados|ms-pedidos, ms-inventario, ms-pagos|Si el pago se aprueba sin stock, el sistema anula el pago y avisa por correo, y explicas por qué no basta `@Transactional`.|feat/15-saga
Issue 16: Resiliencia y conciliación con Wompi|etapa-3,backend|Etapa 3: Distribuidos avanzados|ms-pagos|Con el webhook bloqueado el pago se aprueba igual por conciliación, y con Wompi caído el circuito se abre sin tumbar el servicio.|feat/16-resiliencia
Issue 17: Trazabilidad entre servicios|etapa-3,backend|Etapa 3: Distribuidos avanzados|todos los ms|Con el id de una transacción reconstruyes su recorrido en segundos.|feat/17-correlacion
Issue 18: Hexagonal en ms-pagos y PayU|etapa-4,backend|Etapa 4: Arquitectura e IA|ms-pagos|Agregas PayU sin tocar el dominio y lo pruebas sin base ni colas.|refactor/18-hexagonal
Issue 19: Decisiones de arquitectura|etapa-4|Etapa 4: Arquitectura e IA|docs/adr|Tienes cinco ADR que puedes defender.|docs/19-adr
Issue 20: Asistente de soporte con Spring AI|etapa-4,backend|Etapa 4: Arquitectura e IA|ms-soporte|Mides cuántas de 20 preguntas acierta antes y después de ajustar la recuperación.|feat/20-asistente
Issue 21: Un millón de pedidos|transversal,backend|Transversal|ms-pedidos|Tres consultas con tiempo antes y después del índice correcto.|perf/21-indices
EOF
