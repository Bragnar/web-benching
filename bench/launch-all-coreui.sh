#!/bin/bash
# =============================================
# Bench CoreUI Free Templates
# =============================================

RESULTS="results/$(date +%Y%m%d-%H%M%S).json"
mkdir -p results

echo "{ \"results\": [" > "$RESULTS"

PORT=8080

for framework in coreui-html coreui-react coreui-vue coreui-angular; do
  case $framework in
    "coreui-html")   DIST_PATH="../frontends/coreui/coreui-html/build" ;;
    "coreui-react")  DIST_PATH="../frontends/coreui/coreui-react/build" ;;
    "coreui-vue")    DIST_PATH="../frontends/coreui/coreui-vue/dist" ;;
    "coreui-angular") DIST_PATH="../frontends/coreui/coreui-angular/dist/coreui-free-angular-admin-template/browser" ;;
    *) DIST_PATH="../frontends/coreui/$framework/dist" ;;
  esac

  for server in nginx axum; do
    NAME="bench-$server-$framework"

    echo "🔥 Lancement du pod : $framework derrière $server..."

    # Lancement du conteneur
    if [ "$server" = "nginx" ]; then
      # set -x
      podman run -d --rm --name "$NAME" \
        -v "$(pwd)/$DIST_PATH:/usr/share/nginx/html:ro" \
        -p $PORT:8080 \
        bench-nginx
      # set +x
    else
      # set -x
      podman run -d --rm --name "$NAME" \
        -v "$(pwd)/$DIST_PATH:/app/static:ro" \
        -e STATIC_DIR=static \
        -p $PORT:3000 \
        bench-axum:latest
      # set +x
    fi
    PORT=$(($PORT + 1))
  done
  PORT=$(($PORT + 1))
done
