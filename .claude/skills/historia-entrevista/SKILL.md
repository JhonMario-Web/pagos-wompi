---
name: historia-entrevista
description: Convierte un issue terminado de pagos-wompi en una historia para entrevista técnica (formato STAR) con preguntas de práctica. Úsala cuando el usuario diga "prepara la historia del issue N", "cómo cuento esto en una entrevista" o escriba /historia-entrevista N.
---
# Historia de entrevista de un issue

El número del issue viene en la petición. Si no viene, pregúntalo.

## 1. Reunir la evidencia
- La sección del issue en el artefacto del proyecto (qué problema resuelve y su «Terminaste cuando»).
- Lo que se hizo de verdad: `git log --oneline` de la rama o del merge del issue, y los archivos principales que cambió.
- Las evidencias en `docs/evidencias/` (capturas, tiempos, conteos antes y después).
- Si falta evidencia que la historia necesita (por ejemplo, el número antes/después), pídesela al usuario. No inventes cifras ni resultados.

## 2. Escribir la historia
Crea `docs/evidencias/historias/issue-NN.md` con:

- **Situación** (2 frases): el problema real, contado como pasaría en una empresa. Ejemplo: "La pasarela reintenta los avisos de pago y el mismo pago llegaba varias veces".
- **Tarea** (1 frase): qué había que garantizar.
- **Acción** (4 a 6 viñetas): qué decidiste y por qué, nombrando la técnica (idempotencia por checksum, ack manual, outbox…) y la alternativa que descartaste.
- **Resultado** (1 a 2 frases): con el número medido ("el stock quedaba en 7 sin protección y en 9 con ella").
- **Lo que aprendí** (1 frase).
- **Versión de 60 segundos**: la historia completa en un párrafo, para decirla en voz alta.

## 3. Preguntas de práctica
Agrega 5 preguntas que un entrevistador haría sobre ese issue (incluida una de "¿qué harías distinto en producción?" y una de "¿qué pasa si…?"), cada una con una respuesta corta y correcta basada en lo que el usuario construyó.

## 4. Cierre
Muestra la versión de 60 segundos en el chat y ofrece hacer un simulacro: tú preguntas como entrevistador y el usuario responde.

Escribe todo en español claro, en primera persona, sin exagerar lo que se hizo.
