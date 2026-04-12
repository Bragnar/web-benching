#!/bin/bash
# =============================================
# Bench CoreUI Free Templates
# =============================================

ROOTDIR=$(realpath $(dirname $0))/..
RESULTS="results/$(date +%Y%m%d-%H%M%S).json"
mkdir -p results

echo "{ \"results\": [" > "$RESULTS"

FIRST=true

# for framework in coreui-html coreui-react coreui-vue coreui-angular; do
for framework in coreui-angular; do
  case $framework in
    "coreui-html")   DIST_PATH="$ROOTDIR/frontends/coreui/coreui-html/build" ;;
    "coreui-react")  DIST_PATH="$ROOTDIR/frontends/coreui/coreui-react/build" ;;
    "coreui-vue")    DIST_PATH="$ROOTDIR/frontends/coreui/coreui-vue/dist" ;;
    "coreui-angular") DIST_PATH="$ROOTDIR/frontends/coreui/coreui-angular/dist/coreui-free-angular-admin-template/browser" ;;
    *) DIST_PATH="$ROOTDIR/frontends/coreui/$framework/dist" ;;
  esac

  for server in nginx axum; do
    NAME="bench-$server-$framework"

    echo "🔥 Lancement du benchmark : $framework derrière $server..."

    # Lancement du conteneur
    if [ "$server" = "nginx" ]; then
      podman run -d --rm --name "$NAME" \
        -v "$DIST_PATH:/usr/share/nginx/html:ro" \
        -p 8080:8080 \
        bench-nginx
      URL="http://localhost:8080"
    else
      podman run -d --rm --name "$NAME" \
        -v "$DIST_PATH:/app/static:ro" \
        -e STATIC_DIR=static \
        -p 3000:3000 \
        bench-axum:latest
      URL="http://localhost:3000"
    fi

    # Attente que le conteneur soit vraiment prêt
    sleep 4

    if podman ps --filter "name=^$NAME$" --quiet | grep -q .; then
      echo "   → Conteneur $NAME démarré, mesure en cours..."

      # Mesures (50 échantillons)
      if [ "$FIRST" = false ]; then
        echo "," >> "$RESULTS"
      fi
      FIRST=false

      # === Lancement de la boucle curl en tâche de fond ===
      CURL_PID=""
      {
        while true; do
          curl -s -o /dev/null -H "Cache-Control: no-cache" \
               -H "User-Agent: BenchBot/1.0" \
               "$URL" >/dev/null  || true
          # sleep 0.3   # ~3 requêtes par seconde (ajuste si tu veux plus ou moins de charge)
        done
      } & 
      CURL_PID=$!


      echo "{ \"name\": \"$NAME\", \"framework\": \"$framework\", \"server\": \"$server\", \"results\": [" >> "$RESULTS"

      
      # === Mesures combinées : podman stats + chargement de pages ===
      for i in $(seq 1 150); do   # 30 échantillons
        [ $i -ne 1 ] && echo -n "," >> "$RESULTS"

        # Mesure podman stats
        STATS=$(podman stats --no-stream --format=json "$NAME" 2>/dev/null | jq -c '.[]' || echo '{}')

        # Combinaison des deux dans un objet JSON
        echo "$STATS" | jq '
          . + {
            "timestamp": (now | strftime("%Y-%m-%d %H:%M:%S"))
          }
        ' >> "$RESULTS"

      done

      # Arrêt de la boucle curl en arrière-plan
      if [ -n "$CURL_PID" ]; then
        kill $CURL_PID 2>/dev/null || true
        wait $CURL_PID 2>/dev/null || true
      fi

      echo "]}" >> "$RESULTS"

      # Arrêt propre du conteneur
      podman stop "$NAME" >/dev/null 2>&1
    else
      echo "   ⚠️  Erreur : conteneur $NAME n'a pas démarré correctement"
    fi

  done
done

echo "]}" >> "$RESULTS"

echo ""
echo "✅ Benchmarks CoreUI terminés !"
echo "   Résultats → $RESULTS"

# Conversion en Markdown (si ton script python est prêt)
if [ -f "json_to_graphs.py" ]; then
  python3 json_to_graphs.py "$RESULTS"
else
  echo "⚠️  Script json_to_graphs.py non trouvé."
fi