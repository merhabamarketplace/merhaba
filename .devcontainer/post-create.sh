#!/bin/bash
# ─── Merhaba Dev Container — Post-Create Setup ───────────────────────────────
# Runs once after the container is first created.
# Sets up all tools inside the Linux container.

set -e
echo "🚀 Setting up Merhaba development environment..."

# ─── Node.js (via nvm) ────────────────────────────────────────────────────────
echo "📦 Installing Node.js 20 LTS..."
curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
nvm install 20
nvm use 20
nvm alias default 20

# ─── Install web dependencies ─────────────────────────────────────────────────
echo "📦 Installing web dependencies..."
cd /workspace/merhaba/web && npm install
cd /workspace

# ─── Maven wrapper permissions ────────────────────────────────────────────────
echo "🔧 Setting up Maven wrapper..."
chmod +x /workspace/merhaba/api/mvnw 2>/dev/null || true

# ─── Git config ───────────────────────────────────────────────────────────────
echo "🔧 Configuring git..."
git config --global --add safe.directory /workspace

# ─── Done ─────────────────────────────────────────────────────────────────────
echo ""
echo "✅ Dev container setup complete!"
echo ""
echo "   Start the API:  cd api && ./mvnw spring-boot:run -Dspring-boot.run.profiles=dev"
echo "   Start the Web:  cd web && npm run dev"
echo "   API health:     http://localhost:8080/api/v1/health"
echo "   Web app:        http://localhost:5173"
echo ""
