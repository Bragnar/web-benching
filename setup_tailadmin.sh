#!/bin/bash
# set -e

echo "🚀 Installation des 5 versions TailAdmin..."

DIR=frontends/tailadmin/
mkdir -p $DIR

# 1. HTML
git clone https://github.com/TailAdmin/tailadmin-free-tailwind-dashboard-template.git $DIR/html
(cd $DIR/html && npm install && npm run build) || echo "HTML déjà prêt"

# 2. React
git clone https://github.com/TailAdmin/free-react-tailwind-admin-dashboard.git $DIR/react
(cd $DIR/react && npm install && npm run build)

# 3. Next.js (statique)
git clone https://github.com/TailAdmin/free-nextjs-admin-dashboard.git $DIR/nextjs
(cd $DIR/nextjs && npm install)
# Activation export statique (important !)
echo 'output: "export"' >> $DIR/nextjs/next.config.mjs 2>/dev/null || true
(cd $DIR/nextjs && npm run build)

# 4. Vue
git clone https://github.com/TailAdmin/vue-tailwind-admin-dashboard.git $DIR/vue
(cd $DIR/vue && npm install && npm run build)

# 5. Angular
git clone https://github.com/TailAdmin/free-angular-tailwind-dashboard.git $DIR/angular
(cd $DIR/angular && npm install && ng build --configuration production)

echo "✅ Tous les frontends sont buildés dans $DIR"
