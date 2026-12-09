#!/bin/zsh
# Crea las etiquetas y los milestones del proyecto. Se puede correr varias veces.
set -e

for l in etapa-0 etapa-1 etapa-2 etapa-3 etapa-4 transversal backend frontend infra; do
  gh label create $l --force
done

existentes=$(gh api 'repos/{owner}/{repo}/milestones?state=all' --jq '.[].title')
for m in "Etapa 0: Pagos distribuidos" "Etapa 1: Frontends" "Etapa 2: Seguridad y empaquetado" \
         "Etapa 3: Distribuidos avanzados" "Etapa 4: Arquitectura e IA" "Transversal"; do
  if print -r -- "$existentes" | grep -qxF "$m"; then
    echo "Milestone ya existe: $m"
  else
    gh api 'repos/{owner}/{repo}/milestones' -f title="$m" > /dev/null && echo "Milestone creado: $m"
  fi
done
