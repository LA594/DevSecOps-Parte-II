#!/bin/bash

set -e
FAIL=0

echo="Security Gate"

# Gitleaks

if [ -f reports/gitleaks.json ]; then
    COUNT=$(jq 'length' reports/gitleaks.json 2>/dev/null || echo 0)
    echo "[Gitleaks] $COUNT segredos"
    if [ "$COUNT" -gt 0 ]; then
        echo "Erro: foram encontrados secret leaks no repositório"
        FAIL=1
    fi 
fi 

# Bandit

if [ -f reports/bandit.json ]; then
    HIGH=$(jq '[.results[] | select(.issue_severity=="HIGH" or .issue_severity=="CRITICAL")] | length' reports/bandit.json 2>/dev/null | echo 0)
    echo "[Bandit] $HIGH findings HIGH/CRITICAL"
    if [ "$HIGH" -gt 0 ]; then
        echo "Erro: vulnerabilidades de categria HIGH ou CRITICAL na SAST"
        FAIL=1
    fi 
fi 

# SCA

if [ -f reports/pip-audit.json ]; then 
    ACCEPTED="PYSEC-2026-4320,PYSEC-2026-3717,PYSEC-2026-4035,GHSA-2f9m-qhxg-w5v5,GHSA-cc89-hg86-h2hx,GHSA-gmp6-3w93-2w6x,GHSA-c7wh-8726-4mmj,GHSA-hp5x-9rj6-742r,GHSA-2q44-jvmf-fqjp,GHSA-863v-qwvv-xg3r,GHSA-fh3p-824r-m74q,GHSA-q4vj-h54x-h77f,GHSA-6v66-qxmf-99r3,GHSA-mxcg-2f2x-4q92,GHSA-x869-hccf-fv7r,GHSA-c37w-4pqp-2hm7,GHSA-rpcg-ffqj-qpjw,GHSA-76g2-x83x-73r7,GHSA-7cqx-w4gp-37v7,PYSEC-2026-3827,PYSEC-2026-3828,GHSA-33wh-fxxf-88vv,GHSA-3547-9m27-7rxg,GHSA-xw6w-gcfp-cf8m,PYSEC-2026-4145,PYSEC-2026-4146,PYSEC-2026-4149,PYSEC-2026-4152,PYSEC-2026-4144,PYSEC-2026-4143,PYSEC-2026-4148,PYSEC-2026-4140,PYSEC-2026-4141,PYSEC-2026-4147,PYSEC-2026-4151,PYSEC-2026-4150,PYSEC-2026-4142,PYSEC-2026-4183,GHSA-pxh4-856f-4h89,PYSEC-2026-4177,PYSEC-2026-4176,PYSEC-2026-4175,PYSEC-2026-4170,PYSEC-2026-4171,GHSA-4j63-6c4x-wfg4,GHSA-mmhr-3c5m-f64f,GHSA-7g44-g9rc-x53w,GHSA-6655-6qjp-jx7x,GHSA-8rmj-xgq5-w9qm"

    NEW=$(jq --arg acc "$ACCEPTED" '[.dependencies[].vulns[] | select(.id as $id | ($acc | split(",") | index($id)) | not)] | length' reports/pip-audit.json 2>/dev/null || echo 0)
    echo "[pip-audit] $NEW vulnerabilidades novas, sem ser as originalmente encontradas!!"
    if [ "$NEW" -gt 0 ]; then
        echo "Erro: existem vulnerabilidades novas nas dependências"
        jq --arg acc "$ACCEPTED" '[.dependencies[].vulns[] | select(.id as $id | ($acc | split(",") | index($id)) | not)] | .[].id' reports/pip-audit.json 2>/dev/null || true
        FAIL=1
    fi
fi

# Trivy

if [ -f reports/trivy-fs.json ]; then
    ACCEPTED_TRIVY="GHSA-26w7-cxv4-gfx2,CVE-2026-140097,CVE-2026-144304,CVE-2026-132092,CVE-2026-102268"
    CRITICO=$(jq --arg acc "$ACCEPTED_TRIVY" '[.Results[]?.Vulnerabilities[]? | select(.Severity=="CRITICAL")] | select(.VulnerabilityID as $id | ($acc | split(",") | index($id)) | not)] | length' reports/trivy-fs.json 2>/dev/null || echo 0)
    echo "[Trivy] $CRITICO novas vulnerabilidades de clssificação CRITICAL, sem ser as originais já existentes"
    if [ "$CRITICO" -gt 0 ]; then
        echo "Erro: foram encontradas novas vulnerabilidades classificadas como "CRITICAL" "
        FAIL=1
    fi
fi

echo "Security Gate"
if [ "$FAIL" -eq 1 ]; then
    echo "RESULTADO:FALHOU"
    exit 1
fi

echo "RESULTADO:SUCESSO"
exit 0