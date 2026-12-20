## SSA-linkding-DevSecOps-GRUPO_H
UC: Segurança de Software e Aplicacional
Grupo:
Diogo Lameiras, nº130963 
Luís Abreu, nº130962
Gonçalo Ferreira Rodrigues, nº130984 
Gabriel Martins, nº130983

Pipeline CI/CD com Jenkins e práticas DevSecOps para o [linkding v1.46.2](https://github.com/sissbruecker/linkding), integrando análise estática (SAST), análise de dependências (SCA), deteção de segredos e análise de vulnerabilidades em imagens/filesystem, com Security Gates que determinam se o pipeline deve prosseguir ou falhar.

---

## Índice

1. [Descrição](#1-descrição)
2. [Pré-requisitos](#2-pré-requisitos)
3. [Instalação e Arranque](#3-instalação-e-arranque)
4. [Configuração do Jenkins](#4-configuração-do-jenkins)
5. [Execução do Pipeline](#5-execução-do-pipeline)
6. [Ferramentas de Segurança](#6-ferramentas-de-segurança)
7. [Security Gates](#7-security-gates)
8. [Relatórios e Artefactos](#8-relatórios-e-artefactos)
9. [Relação com a Parte I e o CR-03](#9-relação-com-a-parte-i-e-o-cr-03)
10. [Limitações](#10-limitações)
11. [Estrutura do Repositório](#11-estrutura-do-repositório)
12. [Autores](#12-autores)

---

## 1. Descrição

Este repositório contém uma solução de CI/CD baseada em **Jenkins** para o projeto open source **linkding v1.46.2**, com integração de ferramentas de segurança em diferentes fases do ciclo de desenvolvimento. A solução aplica os princípios de **Shift Left Security** e **Continuous Security**, automatizando:

- Análise estática de código Python (SAST) com **Bandit**;
- Análise de vulnerabilidades em dependências (SCA) com **pip-audit** (usando `uv export` para gerar a lista de dependências a partir do `pyproject.toml` + `uv.lock` do linkding);
- Deteção de segredos no código com **Gitleaks**;
- Análise de vulnerabilidades no filesystem (dependências Python + Node.js) com **Trivy**;
- Execução da suite de testes do linkding com **pytest** (1300 testes + 58 subtests);
- **Security Gates** que bloqueiam o pipeline se forem detetados problemas acima dos thresholds definidos;
- Publicação dos relatórios como **artefactos Jenkins** (JSON, JUnit XML).

O objetivo é demonstrar como práticas DevSecOps podem ser integradas num pipeline real, com **Security Gates** que distinguem vulnerabilidades conhecidas (aceites e documentadas) de vulnerabilidades novas.

## 2. Pré-requisitos

| Requisito | Versão mínima | Notas |
|---|---|---|
| Docker | 20.10+ | [Instalar Docker](https://docs.docker.com/get-docker/) |
| Docker Compose | 2.0+ | Incluído no Docker Desktop |
| Git | 2.30+ | Para clonar o repositório |
| Sistema operativo | Linux, macOS, Windows (WSL2) | |
| Portas livres | 8080 (Jenkins), 50000 (agents) | |

## 3. Instalação e Arranque

### 3.1. Clonar o repositório

```bash
git clone https://github.com/LA594/DevSecOps-Parte-II.git
cd DevSecOps-Parte-II
```

### 3.2. Construir e arrancar o Jenkins

```bash
docker compose build
docker compose up -d
```

### 3.3. Verificar que o Jenkins está a correr

```bash
docker compose ps
docker compose logs -f jenkins
```

Esperar até aparecer `Jenkins is fully up and running`. Parar de ver os logs com `Ctrl+C`.

### 3.4. Obter a password inicial do Jenkins

```bash
cat jenkins_home/secrets/initialAdminPassword
```

### 3.5. Aceder ao Jenkins

Abrir o browser em `http://localhost:8080` e introduzir a password inicial. Seguir o assistente:

- **Install suggested plugins** (instala Pipeline, Git, etc.)
- Criar o utilizador administrador
- Confirmar o URL `http://localhost:8080/`

### 3.6. Parar o ambiente

```bash
docker compose down
```

---

## 4. Configuração do Jenkins

### 4.1. Plugins necessários

No assistente inicial, escolher **Install suggested plugins** — instala **Pipeline**, **Git**, **JUnit**, **Credentials Binding** e outros. Confirmar em **Manage Jenkins → Plugins → Installed plugins** que **Pipeline** (`workflow-aggregator`), **Git** e **JUnit** estão presentes (são os 3 usados pelo `Jenkinsfile`).

### 4.2. Criar o pipeline

1. No dashboard, clicar em **New Item**.
2. Nome: `SAST_Bandit_Grupo_H` (ou outro).
3. Tipo: **Pipeline** → OK.
4. Em **Pipeline**:
   - **Definition:** `Pipeline script from SCM`
   - **SCM:** `Git`
   - **Repository URL:** `https://github.com/LA594/DevSecOps-Parte-II.git`
   - **Branch Specifier:** `*/main`
   - **Script Path:** `Jenkinsfile`
5. **Save**.

---

## 5. Execução do Pipeline

1. Abrir o job criado.
2. Clicar em **Build Now**.
3. Acompanhar em **Console Output**.
4. O pipeline executa 8 stages sequenciais:
   - `Checkout` — clone do linkding v1.46.2 
   - `Criar o ambiente` — venv Python 
   - `SAST::Bandit` — análise estática 
   - `SCA::Instalar` — `uv export` + `pip-audit` 
   - `Secret leaks::Gitleaks` — scan do linkding 
   - `Trivy` — scan do filesystem 
   - `Security Gate` — decisão 
   - `Realização de testes` — instala dependências + pytest 

**Duração total aproximada:** ~7–8 minutos (excluindo a primeira execução do Trivy, que descarrega ~150 MB de DB).

**Resultado esperado:**

```text
[Gitleaks] 0 segredos
[Bandit] 0 findings HIGH/CRITICAL
[pip-audit] 0 vulnerabilidades novas, sem ser as originalmente encontradas!!
[Trivy] 0 novas vulnerabilidades de classificação CRITICAL, sem ser as originais já existentes
Security Gate
RESULTADO:SUCESSO
...
1300 passed, 58 subtests passed
Finished: SUCCESS
```

**Se o pipeline falhar:**

- **No Security Gate:** consultar o output do gate e os relatórios em **Build Artifacts** para identificar qual das 4 regras falhou.
- **Nos testes:** consultar `reports/junit.xml` ou o output do `pytest`.
- **No Trivy:** verificar a conectividade à Internet (o Trivy precisa de descarregar a DB).

---

## 6. Ferramentas de Segurança

| Ferramenta | Versão | Tipo | Stage | O que deteta | Justificação |
|---|---|---|---|---|---|
| **Bandit** | 1.7.8 | SAST | `SAST::Bandit` | Vulnerabilidades em código Python (uso de `eval`, `pickle`, `subprocess`, `assert`, etc.) | O linkding é Django/Python; o Bandit é a ferramenta de referência para SAST em Python. |
| **pip-audit** | 2.7.3 | SCA | `SCA::Instalar` | Vulnerabilidades em dependências Python (via `uv export` do `pyproject.toml` + `uv.lock`) | O linkding usa `pyproject.toml` + `uv.lock` (não tem `requirements.txt`). O `uv export` gera a lista de dependências resolvidas. |
| **Gitleaks** | 8.18.4 | Secrets | `Secret leaks::Gitleaks` | Credenciais, tokens, chaves e outros segredos no código do linkding | Previne a fuga de segredos para o repositório. Corre com `--source=linkding-src --no-git` para escanear apenas os ficheiros atuais do linkding. |
| **Trivy** | 0.77.0 | FS/Container | `Trivy` | Vulnerabilidades em dependências Python + Node.js do linkding (filesystem scan) | Cobre dependências que o pip-audit não vê (ex: `docs/node_modules` do linkding, dependências de sistema). |
| **pytest** | 9.0.3 | Testes | `Realização de testes` | Regressões funcionais (1300 testes + 58 subtests) | Valida que o código do linkding está funcional antes de ser considerado para entrega. |

---

## 7. Security Gates

Implementados em **`regras_seguranca/security_gate.sh`**. O script lê os relatórios JSON e faz `exit 1` se algum dos thresholds for violado.

### 7.1. Regras

| Gate | Condição de falha | Threshold atual | Estado no build |
|---|---|---|---|
| **Gitleaks** | > 0 segredos detetados | 0 |  0 |
| **Bandit** | > 0 findings HIGH ou CRITICAL | 0 |  0 |
| **pip-audit** | > 0 vulnerabilidades **novas** (fora da lista de 49 exceções) | 0 |  0 |
| **Trivy** | > 0 CRITICAL **novos** (fora da lista de 5 exceções) | 0 |  0 |

### 7.2. Lista de exceções

As exceções estão documentadas em **`configurar/excecoes.md`** e implementadas como listas hardcoded no `security_gate.sh`:

- **pip-audit (49 vulns em 6 packages):**
  - `certifi` 2025.11.12 (1)
  - `django` 6.0.7 (19 — incluindo `GHSA-8rmj-xgq5-w9qm`)
  - `djangorestframework` 3.16.1 (5)
  - `pyjwt` 2.13.0 (15)
  - `urllib3` 2.7.0 (3)
  - `soupsieve` 2.8.4 (6)

- **Trivy (5 CRITICAL):**
  - `GHSA-26w7-cxv4-gfx2` — astro 7.1.6 (docs)
  - `CVE-2026-140097` — vite 8.2.0 (docs)
  - `CVE-2026-144304` — certifi 2025.11.12
  - `CVE-2026-132092` — django 6.0.7
  - `CVE-2026-102268` — pyjwt 2.13.0

- **Gitleaks (allowlist em `configurar/gitleaks.toml`):**
  - `.*scripts/test-environments/.*` — ficheiros de teste OIDC do linkding (Authelia) com credenciais placeholder (`secret: 'this_is_a_secret_abc123...'` + chave privada do Authelia). Não são segredos reais.

**Justificação da aceitação:** o linkding v1.46.2 é a **versão de referência** do trabalho; a atualização de dependências está fora do âmbito do CR-03. O Security Gate distingue vulnerabilidades **conhecidas** (aceites) de vulnerabilidades **novas** (que falham o pipeline).

### 7.3. Como funciona o script

```bash
bash regras_seguranca/security_gate.sh
```

O script:

1. Lê `reports/gitleaks.json` → conta findings (`jq 'length'`)
2. Lê `reports/bandit.json` → conta findings com `issue_severity == "HIGH"` ou `"CRITICAL"`
3. Lê `reports/pip-audit.json` → conta vulns cujo `id` não está na lista `ACCEPTED` de 49 IDs
4. Lê `reports/trivy-fs.json` → conta CRITICAL cujo `VulnerabilityID` não está na lista `ACCEPTED_TRIVY` de 5 IDs
5. Se algum contador > 0 → `exit 1` (pipeline falha); caso contrário → `exit 0` (pipeline continua)

---

## 8. Relatórios e Artefactos

Em cada build, o bloco `post { always { archiveArtifacts } }` do `Jenkinsfile` guarda em **Build Artifacts**:

| Relatório | Formato | Onde consultar |
|---|---|---|
| `reports/bandit.json` | JSON | Jenkins → Build → Artifacts |
| `reports/pip-audit.json` | JSON | Jenkins → Build → Artifacts |
| `reports/requirements-linkding.txt` | Texto | Jenkins → Build → Artifacts |
| `reports/gitleaks.json` | JSON | Jenkins → Build → Artifacts |
| `reports/trivy-fs.json` | JSON | Jenkins → Build → Artifacts |
| `reports/junit.xml` | JUnit XML | Jenkins → Build → Test Result |

Os relatórios **não** são versionados no Git (estão no `.gitignore`). São gerados em cada build e arquivados como artefactos Jenkins.

---

## 9. Relação com a Parte I e o CR-03

### 9.1. Findings da Parte I mitigados pelo pipeline

| Finding (Parte I) | Evidência | Controlo no pipeline |
|---|---|---|
| P02 — token de API exposto | E5 | Gitleaks (se commitado) + Bandit |
| P04 — SSRF via Huey | 2.2 | Bandit (parcial) + revisão manual |
| P05 — IDOR em `/bookmarks/<id>/edit` | E16 | Não automatizado — exige teste de autorização |
| P03 — ausência de CSP | E3 | Não automatizado — exige DAST (ZAP) |
| P08 — `secretkey.txt` no volume | E6 | Gitleaks (se commitado) + `.gitignore` |
| P11 — ausência de HSTS | E3 | Não automatizado — exige DAST (ZAP) |
| P12 — dependências com CVEs | — | pip-audit (49 aceites) + Trivy (5 CRITICAL aceites) |
| P07 — /admin/ exposto | E5, E9 | Não automatizado — revisão manual |

**Nota:** as ameaças P01 (rate limiting), P07 (CSP), P11 (HSTS) e P13 (`/admin/` exposto) exigiriam **DAST** (OWASP ZAP) ou revisão manual — não são detetáveis pelas ferramentas SAST/SCA/Secrets/FS atualmente integradas. O DAST não foi implementado (ver Secção 10 — Limitações).

### 9.2. Requisitos do CR-03 — o que o pipeline valida e o que exigiria testes adicionais

| Requisito CR-03 | Controlo que ajuda | Exige teste adicional? |
|---|---|---|
| Token não previsível | Bandit (deteção de `random` inseguro) | Teste de entropia do token |
| Expiração validada server-side | — | Teste de integração com relógio simulado |
| Revogação imediata | — | Teste de integração |
| Modo read-only no endpoint público | — | Teste de autorização (ex: ZAP com auth) |
| Um link ativo por bookmark | — | Teste de integração |
| Token não exposto em logs | Gitleaks | Revisão de logs |

**Nota:** o pipeline corre sobre a **versão de referência do linkding v1.46.2** (sem o CR-03). Os controlos acima ajudariam a validar alguns requisitos do CR-03, mas a maioria exigiria **testes funcionais e de autorização** adicionais (não implementados).

---

## 10. Limitações

- **Não implementa o CR-03** — o pipeline corre sobre o linkding v1.46.2 (versão de referência), não sobre o CR-03 analisado na Parte I.
- **Sem DAST (OWASP ZAP)** — não foram detetadas vulnerabilidades em runtime (ex: ausência de CSP/HSTS, cookies sem `Secure`, métodos HTTP permitidos no endpoint público). O DAST seria o próximo passo natural.
- **Gitleaks com allowlist** — a allowlist em `configurar/gitleaks.toml` exclui `scripts/test-environments/` (2 falsos positivos em configurações de teste OIDC do linkding). Se aparecerem segredos reais noutros ficheiros, o Gitleaks deteta.
- **49 vulns pip-audit + 5 CRITICAL Trivy aceites** — são vulnerabilidades conhecidas do linkding v1.46.2. O gate distingue-as de vulnerabilidades **novas**, que falham o pipeline.
- **Dependências de ambiente de execução** — os testes do linkding exigem `mkdir -p linkding-src/data` (o Huey tenta abrir `data/tasks.sqlite3`) e `pip install -r reports/requirements-linkding.txt` (dependências do linkding). Isto está no `Jenkinsfile`.
- **Ambiente local sem HTTPS** — o Jenkins corre em HTTP (porta 8080). Em produção, exigiria TLS + reverse proxy.
- **Falsos positivos do Gitleaks documentados** — ao longo do desenvolvimento, o Gitleaks produziu 4 iterações de falsos positivos (typo `gitleak.json`, `pip-audit.json` commitado com JWTs de exemplo, histórico de 20 commits, credenciais placeholder do Authelia). As mitigações estão documentadas na Secção 6.4 do relatório da Parte I.
- **Trivy descarrega a DB na primeira execução** (~150 MB) — a primeira execução do pipeline demora ~2 min a mais; execuções subsequentes usam a cache do contentor.

---

## 11. Estrutura do Repositório

```text
.
├── Jenkinsfile                          # Definição do pipeline (8 stages)
├── Dockerfile                           # Imagem Jenkins com ferramentas de segurança
├── docker-compose.yml                   # Infraestrutura Jenkins (Docker-in-Docker)
├── README.md                            # Este ficheiro
├── .gitignore                           # Exclui jenkins_home/, reports/, venv/, linkding-src/
├── configurar/
│   ├── excecoes.md                    # Documentação das 49 vulnerabilidades pip-audit + 5 CRITICAL Trivy
│   └── gitleaks.toml                    # Allowlist do Gitleaks (scripts/test-environments/)
├── regras_seguranca/
│   └── security_gate.sh                 # Implementação dos Security Gates
```

**Nota:** `jenkins_home/`, `reports/`, `venv/` e `linkding-src/` são gerados em runtime e estão no `.gitignore` — **não devem ser versionados**. O `jenkins_home/` contém chaves de segurança do Jenkins (`secret.key`, `secrets/`, `identity.key.enc`) que **nunca** devem ser commitadas.

---

## 12. Autores

**Grupo H**

- Diogo Lameiras, nº 130963,
- Luís Abreu, nº 130962,
- Gonçalo Ferreira Rodrigues, nº 130984,
- Gabriel Martins, nº 130983

**UC:** Segurança de Software e Aplicacional
**Curso:** Licenciatura em Tecnologias Digitais e Segurança da Informação
**Instituição:** ISCTE — Instituto Universitário de Lisboa
**Ano letivo:** 2026/2027
