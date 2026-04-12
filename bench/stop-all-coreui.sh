#!/bin/bash
# =============================================
# Bench CoreUI Free Templates
# =============================================

for framework in coreui-html coreui-react coreui-vue coreui-angular; do
  for server in nginx axum; do
    NAME="bench-$server-$framework"

    echo "🔥 Arrêt du pod : $framework derrière $server..."
    
    podman stop $NAME
    
  done
done
