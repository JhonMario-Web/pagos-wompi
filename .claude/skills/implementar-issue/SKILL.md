---
name: implementar-issue
description: Guía la implementación de un issue de pagos-wompi de principio a fin (rama, plan, código, pruebas, revisión y pull request). Úsala cuando el usuario diga "implementa el issue N", "empecemos el issue N" o escriba /implementar-issue N.
---
# Implementar un issue de pagos-wompi

El número del issue viene en la petición del usuario (por ejemplo `/implementar-issue 3`). Si no viene, pregúntalo. La "Fase 0" también cuenta como issue.

El objetivo del proyecto es que el usuario aprenda. Trabaja con él, no por él: explica cada paso en español sencillo y deja que decida quién escribe cada parte.

## 1. Entender el issue
- Lee CLAUDE.md y la sección del issue en el artefacto del proyecto (enlace en CLAUDE.md; usa la herramienta Artifact con la acción `read`). Toma de ahí los archivos que toca, los pasos y la condición de «Terminaste cuando».
- Revisa el estado real del repo (`git status`, el código del servicio afectado). Si el issue anterior no está terminado, avísalo antes de seguir.
- Resume al usuario en 4 a 6 líneas: qué problema resuelve el issue, qué se va a construir y qué concepto nuevo se aprende (por ejemplo: idempotencia, ack manual, outbox).

## 2. Plan y reparto
- Propón el plan como lista numerada de pasos.
- Marca cuáles son el **núcleo del aprendizaje** (la lógica que el usuario debe poder defender en una entrevista) y cuáles son **trabajo repetitivo** (DTO, configuración, plantillas).
- Pregunta al usuario quién escribe el núcleo: él (tú lo guías y revisas) o tú (tú lo escribes y se lo explicas línea por línea). No avances sin su respuesta.

## 3. Rama
- Crea la rama del issue con el nombre de la tabla de issues del artefacto: `git switch -c feat/NN-tema` (desde `main` actualizado).

## 4. Implementación
- Lo repetitivo de backend puedes delegarlo al agente `dev-back`; lo de frontend, a `dev-front`; Docker y CI, a `devops`. Dales la tarea concreta, los archivos y las reglas del issue.
- Cada vez que algo quede funcionando, muéstrale al usuario cómo comprobarlo con un comando.

## 5. Verificación
- Pide al agente `qa` que pruebe el issue contra su condición de «Terminaste cuando», incluidos el caso de error y el duplicado si aplica.
- Pide al agente `revisor` que revise el diff de la rama. Corrige lo crítico y lo importante.
- Si el issue pide evidencia (capturas, tiempos, mediciones), recuérdale al usuario guardarla en `docs/evidencias/`.

## 6. Cierre
- Muestra el resumen: qué se hizo, cómo se probó y qué aprendió.
- Propón el mensaje de commit (Conventional Commits) y los comandos para el pull request (`git add`, `git commit`, `git push -u origin <rama>`, `gh pr create --fill --body "Closes #N"`). **No hagas commit, push ni fusión sin que el usuario lo pida explícitamente.**
- Actualiza la sección «Estado actual» de CLAUDE.md.
- Sugiere correr `/historia-entrevista N` para preparar la historia de este issue.
