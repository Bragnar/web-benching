#!/bin/bash
set -e

echo "🚀 Installation des templates pour benchmarking (TailAdmin + CoreUI Free)..."

DIR=frontends/coreui
mkdir -p $DIR

# ======================
# 1. TailAdmin (version de base)
# ======================
echo "📥 Installation TailAdmin HTML..."
git clone https://github.com/TailAdmin/tailadmin-free-tailwind-dashboard-template.git $DIR/tailadmin-html || echo "TailAdmin HTML déjà présent"
(cd $DIR/tailadmin-html && npm install --silent && npm run build) || echo "TailAdmin HTML déjà buildé"

# ======================
# 2. CoreUI Free Templates (plus lourds et riches en graphiques)
# ======================
echo "📥 Installation CoreUI Free Templates..."

# CoreUI HTML / Bootstrap (le plus lourd en éléments graphiques)
echo "→ CoreUI Free Bootstrap (HTML)..."
git clone https://github.com/coreui/coreui-free-bootstrap-admin-template.git $DIR/coreui-html || echo "CoreUI HTML déjà présent"
(cd $DIR/coreui-html && npm install --silent && npm run build) || echo "CoreUI HTML déjà buildé"

# CoreUI React
echo "→ CoreUI Free React..."
git clone https://github.com/coreui/coreui-free-react-admin-template.git $DIR/coreui-react || echo "CoreUI React déjà présent"
(cd $DIR/coreui-react && npm install --silent && npm run build) || echo "CoreUI React déjà buildé"

# CoreUI Vue
echo "→ CoreUI Free Vue..."
git clone https://github.com/coreui/coreui-free-vue-admin-template.git $DIR/coreui-vue || echo "CoreUI Vue déjà présent"
(cd $DIR/coreui-vue && npm install --silent && npm run build) || echo "CoreUI Vue déjà buildé"

# CoreUI Angular
echo "→ CoreUI Free Angular..."
git clone https://github.com/coreui/coreui-free-angular-admin-template.git $DIR/coreui-angular || echo "CoreUI Angular déjà présent"
(cd $DIR/coreui-angular && npm install --silent && npm run build --configuration coreui-free-angular-admin-template) || echo "CoreUI Angular déjà buildé"

echo ""
echo "✅ Installation terminée !"
echo ""
echo "Dossiers créés dans ./$DIR :"
echo "   • tailadmin-html      (Tailwind)"
echo "   • coreui-html         (Bootstrap - très lourd)"
echo "   • coreui-react"
echo "   • coreui-vue"
echo "   • coreui-angular"
echo ""
echo "Les builds se trouvent généralement dans :"
echo "   - coreui-html/dist ou build/"
echo "   - coreui-react/build/"
echo "   - coreui-vue/dist/"
echo "   - coreui-angular/dist/"
echo ""
echo "Tu peux maintenant les servir avec Nginx ou Axum pour tes benchmarks."