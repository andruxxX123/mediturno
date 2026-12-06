#!/usr/bin/env bash
set -euo pipefail

# Un solo publicador trabaja sobre el árbol de Pages a la vez.
base=https://andruxxx123.github.io/mediturno-nube
if [[ "$1" == preparar ]]; then
  if git ls-remote --exit-code --heads origin site-state >/dev/null; then
    git fetch origin site-state
    git worktree add -B site-state state FETCH_HEAD
  else
    git worktree add --detach state HEAD
    git -C state switch --orphan site-state
  fi
  mkdir -p state/public
  if [[ "$GITHUB_REF_NAME" == main ]]; then
    destination=state/public
    if [[ "$ROLLBACK" == true ]]; then
      test -s state/previous/health
      mkdir -p candidate
      cp state/previous/{index.html,style.css,health} candidate/
    fi
    if [[ -f state/public/health ]] && ! cmp -s candidate/health state/public/health; then
      mkdir -p state/previous
      cp state/public/{index.html,style.css,health} state/previous/
    fi
  else
    destination=state/public/staging
  fi
  mkdir -p "$destination"
  cp candidate/{index.html,style.css,health} "$destination/"
  touch state/public/.nojekyll
elif [[ "$1" == verificar ]]; then
  url="$base"
  [[ "$GITHUB_REF_NAME" == main ]] || url="$base/staging"
  expected=$(jq -er '.version' candidate/health)
  for attempt in {1..20}; do
    if [[ "$(curl -sS --max-time 5 -o response.json -w '%{http_code}' "$url/health?run=$GITHUB_RUN_ID-$attempt")" == 200 ]] &&
       jq -e --arg sha "$expected" '.status=="ok" and .version==$sha' response.json >/dev/null; then
      git -C state config user.name 'github-actions[bot]'
      git -C state config user.email '41898282+github-actions[bot]@users.noreply.github.com'
      git -C state add public previous 2>/dev/null || git -C state add public
      if ! git -C state diff --cached --quiet; then
        git -C state commit -m "Publica $GITHUB_REF_NAME en $expected"
        git -C state push origin HEAD:refs/heads/site-state
      fi
      echo "HTTP 200 · $url · $expected" >> "$GITHUB_STEP_SUMMARY"
      exit 0
    fi
    sleep 3
  done
  echo "El ambiente no devolvió HTTP 200 con el SHA previsto" >&2
  exit 1
else
  exit 2
fi

