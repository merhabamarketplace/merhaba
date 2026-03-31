# Merhaba — Dev Environment Setup Guide
### WSL 2 + Dev Containers (Windows & Mac)

This setup gives you a genuine Linux development environment on Windows that is **byte-for-byte identical** to what you'll use on Mac. No manual Java/Node/Maven installs — everything lives inside a container defined in the repo.

---

## How it works

```
Windows Machine
│
├── WSL 2 (Ubuntu)          ← Linux kernel, terminal, filesystem
│   └── Docker Engine       ← runs containers
│
└── VS Code (Windows app)
    └── Remote - Containers ← VS Code "teleports" into the Linux container
        └── Dev Container   ← Java 21 + Node 20 + all tools + extensions
            ├── postgres     ← from docker-compose
            └── redis        ← from docker-compose
```

On Mac, WSL 2 is not needed — Docker Desktop runs natively. Steps 1–3 are Windows-only. Steps 4+ are identical on both platforms.

---

## Step 1 (Windows only) — Enable WSL 2

Open **PowerShell as Administrator** and run:

```powershell
wsl --install
```

This installs WSL 2 with Ubuntu automatically. When it finishes, **restart your computer**.

After restart, Ubuntu will open and ask you to create a username and password — use something simple (e.g., your first name, password `dev`). This is just your local Linux user, not connected to anything external.

Verify WSL 2 is running:
```powershell
wsl --list --verbose
# Should show Ubuntu with VERSION 2
```

---

## Step 2 (Windows only) — Install Windows Terminal (recommended)

Download **Windows Terminal** from the Microsoft Store — it gives you a proper tabbed terminal with Ubuntu, PowerShell, and CMD all in one place.

Once installed, set **Ubuntu** as your default profile:
Settings → Startup → Default profile → Ubuntu

---

## Step 3 (Windows only) — Install Docker Desktop with WSL 2 backend

1. Download from: **https://www.docker.com/products/docker-desktop/**
2. Run the installer
3. During setup, make sure **"Use WSL 2 instead of Hyper-V"** is checked
4. After install, open Docker Desktop → Settings → Resources → WSL Integration
   - Enable integration with your Ubuntu distro
5. Verify in your Ubuntu terminal:
   ```bash
   docker --version
   docker compose version
   ```

---

## Step 4 (Mac) — Install Docker Desktop

1. Download from: **https://www.docker.com/products/docker-desktop/**
2. Choose Apple Silicon or Intel depending on your Mac
3. Run and start Docker Desktop
4. Verify in Terminal:
   ```bash
   docker --version
   docker compose version
   ```

---

## Step 5 — Install VS Code Extensions (two required)

In VS Code, install these two extensions — they're the bridge that connects VS Code to your Linux environment:

- **Remote - WSL** (`ms-vscode-remote.remote-wsl`) — Windows only
- **Dev Containers** (`ms-vscode-remote.remote-containers`) — both platforms

You can install both at once from the VS Code terminal:
```bash
code --install-extension ms-vscode-remote.remote-wsl
code --install-extension ms-vscode-remote.remote-containers
```

Or install the full **Remote Development** extension pack which includes both:
```
Name: Remote Development
ID: ms-vscode-remote.vscode-remote-extensionpack
```

---

## Step 6 — Clone the Repository into Linux (Windows) or locally (Mac)

### On Windows — clone INSIDE WSL (important!)
Open your **Ubuntu terminal** (not PowerShell) and run:
```bash
# Navigate to your Linux home directory (NOT /mnt/c — keep files in Linux)
cd ~
mkdir projects && cd projects

# Configure git with your GitHub credentials
git config --global user.name "Your Name"
git config --global user.email "your@email.com"

# Clone the repo
git clone https://github.com/YOUR_USERNAME/merhaba.git
cd merhaba
```

> **Why clone inside WSL?** File I/O on `/mnt/c/...` (Windows filesystem accessed from Linux) is ~10x slower. Keeping code in Linux (`~/projects/`) gives you full native speed.

### On Mac — clone normally
```bash
cd ~/projects   # or wherever you keep code
git clone https://github.com/YOUR_USERNAME/merhaba.git
cd merhaba
```

---

## Step 7 — Set up Environment Variables

Inside the `merhaba` folder:
```bash
cp .env.example .env
```

Open `.env` in any editor and fill in:
- **JWT_SECRET** — generate one:
  ```bash
  openssl rand -hex 32
  ```
- **Stripe test keys** — from https://dashboard.stripe.com/test/apikeys
  (copy `sk_test_...` and `pk_test_...`)
- Leave database/Redis values as-is — Docker handles those

---

## Step 8 — Open in Dev Container

### On Windows:
1. Open **VS Code**
2. Press `F1` → type **"WSL: Open Folder in WSL"** → navigate to `~/projects/merhaba`
3. VS Code reconnects into Ubuntu — you'll see **WSL: Ubuntu** in the bottom-left corner
4. Press `F1` → **"Dev Containers: Reopen in Container"**

### On Mac:
1. Open VS Code
2. `File → Open Folder` → select your `merhaba` folder
3. VS Code will detect `.devcontainer/devcontainer.json` and show a notification:
   **"Reopen in Container"** — click it
   (or press `F1` → "Dev Containers: Reopen in Container")

VS Code will now build the container — **this takes 3–5 minutes the first time** (downloading images, installing extensions). After that, reopens are instant.

When it finishes, you'll see **"Dev Container: Merhaba Dev"** in the bottom-left corner of VS Code. You're now running inside Linux with everything installed.

---

## Step 9 — Start the Development Servers

In the VS Code terminal (which is now a Linux bash shell inside the container):

```bash
# Terminal 1 — Spring Boot API
cd api
./mvnw spring-boot:run -Dspring-boot.run.profiles=dev
# Runs at http://localhost:8080
```

Open a second terminal (`Ctrl+Shift+5`):
```bash
# Terminal 2 — React web app
cd web
npm run dev
# Runs at http://localhost:5173
```

VS Code will automatically prompt to open the browser when the web app starts.

**Verify everything is running:**
- Web app: http://localhost:5173 → should show the Merhaba landing page
- API health: http://localhost:8080/api/v1/health → should return `{"status":"UP"}`

---

## Step 10 — Make Your Initial Commit

If you haven't pushed the scaffolded files yet, from inside the container terminal:

```bash
cd /workspace/merhaba

git add .

git commit -m "chore: initial project scaffold

- Monorepo: api (Spring Boot 3/Java 21), web (React 18/TS/Vite)
- Docker Compose for local Postgres 16 + Redis 7
- Dev Container for identical Linux env on Windows + Mac
- GitHub Actions CI (API tests + web lint/test)
- Flyway migrations, Tailwind, react-query, Zustand, Stripe"

git push origin main
```

---

## Daily Workflow (after initial setup)

```bash
# Open VS Code to the project
code ~/projects/merhaba      # Windows (from Ubuntu terminal)
code ~/projects/merhaba      # Mac (from any terminal)

# VS Code will ask: "Reopen in Container?" → click Yes
# That's it — your full Linux environment is ready in ~5 seconds
```

All your tools, extensions, and dependencies live in the container — nothing pollutes your host machine.

---

## Cheat Sheet — Common Commands (run inside container terminal)

| Task | Command |
|------|---------|
| Start API | `cd api && ./mvnw spring-boot:run -Dspring-boot.run.profiles=dev` |
| Start web | `cd web && npm run dev` |
| Run API tests | `cd api && ./mvnw test` |
| Run web tests | `cd web && npm test` |
| New DB migration | Create `api/src/main/resources/db/migration/V{n}__description.sql` |
| Add npm package | `cd web && npm install <package>` |
| Add Maven dep | Edit `api/pom.xml`, then `./mvnw dependency:resolve` |
| Docker logs | `docker compose logs -f postgres` |

---

## Why this is the right setup

| Concern | This setup |
|---------|-----------|
| Windows/Mac parity | ✅ Identical Linux container on both |
| Tool version consistency | ✅ Pinned in `devcontainer.json` — no "works on my machine" |
| Onboarding new devs | ✅ One command: "Reopen in Container" |
| Host machine cleanliness | ✅ No Java/Node/Maven on your host OS |
| Performance on Windows | ✅ WSL 2 + files in Linux filesystem = native speed |
| Extensions auto-installed | ✅ All 20 extensions install automatically |
