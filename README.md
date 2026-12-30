# YMS Platform Infra

[![CI](https://github.com/maxter9595/yms-platform-infra/actions/workflows/terraform-ci.yml/badge.svg?branch=main)](https://github.com/maxter9595/yms-platform-infra/actions/workflows/terraform-ci.yml)

Инфраструктура платформы YMS: **Terraform** (AWS) + **GitOps (ArgoCD)** + **Helm-чарты**
для трёх сервисов — YMS Visit Orchestrator, YMS Knowledge Assistant, Rate-Limited API Gateway.

---

## Platform

Разворачивает и доставляет в кластер три сервиса платформы YMS:

| Репозиторий | Роль |
|-------------|------|
| [yms-visit-orchestrator](https://github.com/maxter9595/yms-visit-orchestrator) | событийный сервис управления визитами (PostgreSQL, Kafka, Redis) |
| [yms-knowledge-assistant](https://github.com/maxter9595/yms-knowledge-assistant) | RAG-ассистент (pgvector, Spring AI, Redis) |
| [rate-limited-api-gateway](https://github.com/maxter9595/rate-limited-api-gateway) | шлюз с rate limiting (Bucket4j + Redis) |

---

## Архитектура

```mermaid
flowchart TB
    subgraph AWS["AWS (eu-west-1)"]
        VPC["VPC (3 AZ, public/private)"]
        EKS["EKS (managed node group)"]
        RDS[("PostgreSQL 16 (encrypted, multi-AZ)")]
        REDIS[("Redis 7 (encrypted)")]
        ECR[("ECR (3 repos)")]
    end

    subgraph K8s["Kubernetes (namespace: yms)"]
        ORCH["Orchestrator"]
        ASSIST["Assistant"]
        GATEWAY["Gateway"]
    end

    ARGO["ArgoCD"]
    GHA["GitHub Actions (OIDC)"]

    GHA -->|"terraform plan/apply"| AWS
    GHA -->|"docker push"| ECR
    ECR --> K8s
    VPC --> EKS
    EKS --> RDS
    EKS --> REDIS
    ARGO -->|"sync (Helm charts)"| K8s
```

---

## Стек

| Слой | Технология |
|------|-----------|
| IaC | Terraform >= 1.5, AWS provider ~> 5.0 |
| State | S3 + DynamoDB (lock) |
| K8s | Amazon EKS (AL2023, managed node group, OIDC/IRSA) |
| БД | RDS PostgreSQL 16 (encrypted, multi-AZ в prod), ElastiCache Redis 7 |
| Образы | ECR (3 репозитория, scan on push, lifecycle policy) |
| GitOps | ArgoCD (app-of-apps, automated sync, self-heal, prune) |
| Деплой | Helm-чарты (3 штуки) + HPA + ServiceMonitor + Ingress |
| CI | GitHub Actions (fmt, validate, tfsec, plan на PR, apply на dispatch) |

---

## Trade-offs

- **Почему Terraform?** Декларативное, воспроизводимое управление AWS-ресурсами;
  environment-first + переиспользуемые child-модули; state в S3+DynamoDB (lock) без
  локальных файлов.
- **Почему EKS?** Единая платформа для трёх Java-сервисов (одинаковый рантайм,
  деплой, observability); managed control plane + node groups; IRSA — нативный способ
  дать pod'ам IAM-права без статических ключей.
- **Почему ArgoCD?** GitOps — источник истины в git, автоматический sync (self-heal,
  prune), откат = revert коммита.
- **Почему GitHub OIDC?** IAM-роль для GitHub Actions через OIDC trust (без
  статических AWS-ключей в репозитории) — безопаснее и проще ротации.

---

## Быстрый старт

```bash
# 1) Один раз: создать state-бэкенд (S3 + DynamoDB)
./scripts/bootstrap-state.sh

# 2) Terraform для окружения
cd terraform/environments/dev
terraform init -reconfigure
terraform plan
terraform apply

# 3) ArgoCD app-of-apps
kubectl apply -f argocd/app-of-apps.yaml

# 4) Teardown (осторожно!)
./scripts/teardown.sh dev
```

> Локально без AWS-аккаунта: `terraform init -backend=false && terraform validate`
> (валидация без apply).

---

## Testing

Пирамида тестирования IaC — от дешёвого к дорогому:

1. **Static Analysis (Cheap)** — `terraform fmt`, `terraform validate`, `tflint`, `tfsec`.
   Выполняются на каждом push/PR (job `fmt + validate + security`) — ловят синтаксис,
   структурные ошибки и misconfiguration-паттерны без AWS.

2. **Native Unit Tests (Free)** — `terraform test` с `mock_provider "aws"` (Terraform 1.7+).
   Проверяют логику модулей (naming, tags, conditional logic dev/staging/prod) за секунды
   и **без AWS-credentials** — mock-провайдер создаёт ресурсы в памяти. Покрывают все
   **7 модулей** (`vpc`, `eks`, `ecr`, `rds`, `elasticache`, `iam`, `github-oidc`) —
   **10 run-блоков**.

   ```bash
   cd terraform/tests
   terraform init -backend=false
   terraform test
   ```

3. **Integration Tests (Optional, Cost)** — Terratest (Go): реальное развёртывание в AWS.
   Требует аккаунт и деньги (создание реальной VPC/EKS/RDS). **Не включено в CI**,
   но доступно как опциональный слой для проверки end-to-end поведения в песочнице.

---

## Структура

```
yms-platform-infra/
├── terraform/
│   ├── modules/           # переиспользуемые child-модули (без env-специфики)
│   │   ├── vpc/           # VPC, subnets, NAT, security groups
│   │   ├── eks/           # EKS, managed node group, OIDC, IRSA
│   │   ├── ecr/           # ECR (3 repos), lifecycle, scan on push
│   │   ├── rds/           # PostgreSQL 16, encrypted, multi-AZ, Secrets Manager
│   │   ├── elasticache/   # Redis 7, encrypted
│   │   ├── iam/           # IRSA-роли для сервисов
│   │   └── github-oidc/   # OIDC trust + IAM-роль для GitHub Actions
│   ├── tests/             # native terraform test (mock providers, без AWS)
│   │   ├── vpc.tftest.hcl
│   │   ├── eks.tftest.hcl
│   │   ├── ecr.tftest.hcl
│   │   ├── rds.tftest.hcl
│   │   ├── elasticache.tftest.hcl
│   │   ├── iam.tftest.hcl
│   │   └── github-oidc.tftest.hcl
│   └── environments/
│       ├── dev/           # root-модуль (main.tf, backend.tf, variables.tf)
│       ├── staging/
│       └── prod/
├── helm/
│   └── yms-platform/      # 3 чарта (orchestrator, assistant, gateway) + umbrella values
├── argocd/
│   ├── app-of-apps.yaml
│   └── applications/      # orchestrator.yaml, assistant.yaml, gateway.yaml
├── scripts/
│   ├── bootstrap-state.sh
│   └── teardown.sh
├── .github/workflows/
│   └── terraform-ci.yml
└── README.md
```

---

## Примечания

- **Секреты** не хранятся в `.tfvars` — RDS-пароль в AWS Secrets Manager, в K8s —
  External Secrets Operator (`external-secrets`).
- **OIDC** для GitHub Actions — роль `github-actions-<env>`, scoped на
  `repo:maxter9595/*:ref:refs/heads/main`.
- **Без AWS-аккаунта** — репозиторий валидируется `terraform fmt/validate` + `tfsec`
  (без apply).
