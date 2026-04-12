#!/bin/bash
#set -e

RESULTS="results/$(date +%Y%m%d-%H%M%S).json"

for framework in html react nextjs vue angular; do
  DIST_PATH="../frontends/$framework/dist"
  if [ "$framework" = "nextjs" ]; then DIST_PATH="../frontends/$framework/out"; fi
  if [ "$framework" = "vue" ]; then DIST_PATH="../frontends/$framework"; fi
  if [ "$framework" = "react" ]; then DIST_PATH="../frontends/$framework/dist"; fi
  if [ "$framework" = "angular" ]; then DIST_PATH="../frontends/$framework/src"; fi
  if [ "$framework" = "html" ]; then DIST_PATH="../frontends/$framework/src"; fi

  for server in nginx axum; do
    echo "🔥 Benchmark $framework derrière $server..."

    # Lancement du conteneur (volume mount)
    if [ "$server" = "nginx" ]; then
      podman run -d --rm --name bench-$server-$framework \
        -v "$(pwd)/$DIST_PATH:/usr/share/nginx/html:ro" \
        -p 8080:8080 \
        bench-nginx
    else
      podman run -d --rm --name bench-$server-$framework \
        -v "$(pwd)/$DIST_PATH:/app/static:ro" \
        -e STATIC_DIR=/app/static \
        -p 3000:3000 \
        bench-axum:latest
    fi

    if podman container exists bench-$server-$framework ; then

      # Parsing + enregistrement (exemple simplifié)
      if [ ! -f $RESULTS ]; then
        echo "{ \"results\":[" >> $RESULTS
      else
        echo -n "," >> $RESULTS
      fi
      echo "{ \"name\":\"bench-$server-$framework\", \"results\": [" >>$RESULTS
      for i in $(seq 1 50); do
        [ $i -ne 1 ] && echo "," >> $RESULTS
        podman stats --no-stream bench-$server-$framework  --format json |jq '.[]'>> $RESULTS
      done
      echo "]}" >> $RESULTS

      podman stop bench-$server-$framework
    fi
  done

done
echo "]}" >>$RESULTS

echo "✅ Benchmarks terminés → $RESULTS"

python3 json_to_md.py $RESULTS
