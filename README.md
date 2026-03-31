# Merhaba — Community Services Marketplace

A two-sided marketplace connecting customers with vetted service providers. Community-first, starting with Muslim communities across the US.

## Monorepo Structure

```
merhaba/
├── api/               # Spring Boot 3 backend (Java 21)
├── web/               # React + TypeScript frontend (Vite)
├── admin/             # Admin dashboard (React)
├── infrastructure/    # AWS CDK (TypeScript)
├── scripts/           # DB init and utility scripts
├── .github/workflows/ # GitHub Actions CI/CD
└── docker-compose.yml # Local development environment
```

## Quick Start (Local Dev)

### Prerequisites
- Java 21 (Temurin)
- Node.js 20 LTS
- Docker Desktop
- Git

### 1. Clone and configure environment
```bash
git clone <your-repo-url>
cd merhaba
cp .env.example .env
# Fill in your Stripe test keys and JWT secret in .env
```

### 2. Start infrastructure (Postgres + Redis)
```bash
docker compose up postgres redis -d
```

### 3. Run the API
```bash
cd api
./mvnw spring-boot:run -Dspring-boot.run.profiles=dev
# API runs at http://localhost:8080/api/v1
```

### 4. Run the web app
```bash
cd web
npm install
npm run dev
# Web runs at http://localhost:5173
```

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Backend | Spring Boot 3, Java 21 |
| Frontend | React 18, TypeScript, Vite, Tailwind CSS |
| Database | PostgreSQL 16 + Flyway migrations |
| Cache | Redis 7 |
| Payments | Stripe Connect Express |
| Auth | JWT (stateless) |
| Infrastructure | AWS CDK, ECS Fargate, RDS, S3, CloudFront |
| CI/CD | GitHub Actions |
| Local Dev | Docker Compose |

## Branch Strategy

- `main` — production
- `develop` — integration branch
- `feature/*` — feature branches (PR into develop)
- `hotfix/*` — critical fixes (PR into main + develop)
