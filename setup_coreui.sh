#!/bin/bash
# =============================================================================
# setup.sh - Installation et build des templates dans des conteneurs Node récents
# =============================================================================

set -e

echo "🚀 Installation des templates pour benchmarking (avec builds dans conteneurs Node 22)"


DIR=frontends/coreui
mkdir -p $DIR
# ======================
# Fonction helper pour builder dans un conteneur
# ======================
build_in_container() {
    local repo_url=$1
    local target_dir=$2
    local build_cmd=$3

    echo "→ Cloning and building $target_dir ..."

    # Clone si pas déjà présent
    if [ ! -d "$target_dir" ]; then
        git clone --depth 1 "$repo_url" "$target_dir"
    else
        echo "   (déjà cloné)"
    fi

    # Build dans un conteneur Node 22
    podman run --rm \
        -v "$(pwd)/$target_dir:/app" \
        -w /app \
        node:22 \
        bash -c "npm ci --silent && $build_cmd"
    
    echo "   ✅ Build terminé pour $target_dir"
}

# ======================
# 1. TailAdmin HTML
# ======================
build_in_container \
    "https://github.com/TailAdmin/tailadmin-free-tailwind-dashboard-template.git" \
    "$DIR/tailadmin-html" \
    "npm run build"

# ======================
# 2. CoreUI Free Templates
# ======================

# CoreUI HTML / Bootstrap
build_in_container \
    "https://github.com/coreui/coreui-free-bootstrap-admin-template.git" \
    "$DIR/coreui-html" \
    "npm run build"

# CoreUI React
build_in_container \
    "https://github.com/coreui/coreui-free-react-admin-template.git" \
    "$DIR/coreui-react" \
    "npm run build"

# CoreUI Vue
build_in_container \
    "https://github.com/coreui/coreui-free-vue-admin-template.git" \
    "$DIR/coreui-vue" \
    "npm run build"

# CoreUI Angular (version production)
build_in_container \
    "https://github.com/coreui/coreui-free-angular-admin-template.git" \
    "$DIR/coreui-angular" \
    "npm run build -- --configuration production"

echo ""
echo "✅ Tous les templates ont été clonés et buildés avec succès dans des conteneurs Node 22 !"
echo ""
echo "Dossiers disponibles dans ./frontends :"
echo "   • tailadmin-html"
echo "   • coreui-html         ← Très lourd, recommandé pour bench"
echo "   • coreui-react"
echo "   • coreui-vue"
echo "   • coreui-angular"
echo ""
echo "Tu peux maintenant lancer tes benchmarks avec :"
echo "   ./bench-coreui.sh"