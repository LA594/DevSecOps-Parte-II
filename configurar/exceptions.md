




## TER CUIDADO E REVER ESTA PARTE DO EXECPTIONS.MD SOBRE A EXPLICAÇÃO DE NÃO HAVER FIZ NUMA DAS VULNERABILIDADES






# Exceções para o Security Gates — pip-audit

## Justificação

As 48 vulnerabilidades abaixo são conhecidas e documentadas. Com esta listagem de vulnerabilidades o Security Gate (`scripts/security-gate.sh`) é utilizado para distinguir vulnerabilidades conhecidas de vulnerabilidades novas.

## Lista de exceções (48 vulnerabilidadess em 6 packages)

### certifi 2025.11.12 (1)
- PYSEC-2026-4320 -- fix: 2026.10.18+

### django 6.0.7 (19)
- PYSEC-2026-3717 -- fix: 5.2.17, 6.0.8
- PYSEC-2026-4035 -- fix: 5.2.17, 6.0.8
- GHSA-2f9m-qhxg-w5v5 -- fix: 5.2.17, 6.0.8, 6.1
- GHSA-cc89-hg86-h2hx -- fix: 5.2.19, 6.0.10, 6.1.3
- GHSA-gmp6-3w93-2w6x -- fix: 5.2.19, 6.0.10, 6.1.3
- GHSA-c7wh-8726-4mmj -- fix: 5.2.20, 6.0.11, 6.1.4
- GHSA-hp5x-9rj6-742r -- fix: 5.2.20, 6.0.11, 6.1.4
- GHSA-2q44-jvmf-fqjp -- fix: 5.2.20, 6.0.11, 6.1.4
- GHSA-863v-qwvv-xg3r -- fix: 5.2.20, 6.0.11, 6.1.4
- GHSA-fh3p-824r-m74q -- fix: 5.2.20, 6.0.11, 6.1.4
- GHSA-q4vj-h54x-h77f -- fix: 5.2.20, 6.0.11, 6.1.4
- GHSA-6v66-qxmf-99r3 -- fix: 5.2.20, 6.0.11, 6.1.4
- GHSA-mxcg-2f2x-4q92 -- fix: 5.2.18, 6.0.9, 6.1.2
- GHSA-x869-hccf-fv7r -- fix: 5.2.18, 6.0.9, 6.1.2
- GHSA-c37w-4pqp-2hm7 -- fix: 5.2.19, 6.0.10, 6.1.3
- GHSA-rpcg-ffqj-qpjw -- fix: 5.2.19, 6.0.10, 6.1.3
- GHSA-76g2-x83x-73r7 -- fix: 5.2.18, 6.0.9, 6.1.2
- GHSA-7cqx-w4gp-37v7 -- fix: 5.2.18, 6.0.9, 6.1.2
- GHSA-8rmj-xgq5-w9qm -- fix: 5.2.17, 6.0.8, 6.1

### djangorestframework 3.16.1 (5)
- PYSEC-2026-3827 -- fix: 3.17.2
- PYSEC-2026-3828 -- fix: 3.17.2
- GHSA-33wh-fxxf-88vv -- fix: 3.18.2
- GHSA-3547-9m27-7rxg -- fix: 3.18.2
- GHSA-xw6w-gcfp-cf8m -- fix: 3.18.2

### pyjwt 2.13.0 (15)
- PYSEC-2026-4145 -- fix: 2.14.0
- PYSEC-2026-4146 -- fix: (sem fix disponível)
- PYSEC-2026-4149 -- fix: 2.14.0
- PYSEC-2026-4152 -- fix: 2.14.0
- PYSEC-2026-4144 -- fix: 2.14.0
- PYSEC-2026-4143 -- fix: 2.14.0
- PYSEC-2026-4148 -- fix: 2.14.0
- PYSEC-2026-4140 -- fix: 2.14.0
- PYSEC-2026-4141 -- fix: 2.15.0
- PYSEC-2026-4147 -- fix: 2.14.0
- PYSEC-2026-4151 -- fix: 2.14.0
- PYSEC-2026-4150 -- fix: 2.14.0
- PYSEC-2026-4142 -- fix: 2.14.0
- PYSEC-2026-4183 -- fix: 2.15.0
- GHSA-pxh4-856f-4h89 -- fix: 2.14.0

### urllib3 2.7.0 (3)
- PYSEC-2026-4177
- PYSEC-2026-4176
- PYSEC-2026-4175

### soupsieve 2.8.4 (6)
- PYSEC-2026-4170
- PYSEC-2026-4171
- GHSA-4j63-6c4x-wfg4
- GHSA-mmhr-3c5m-f64f
- GHSA-7g44-g9rc-x53w
- GHSA-6655-6qjp-jx7x

## Trivy 5 CRITICAL aceites
- GHSA-26w7-cxv4-gfx2 -- astro 7.1.6 (docs): 7.2.8 
- CVE-2026-140097 -- vite 8.2.0 (docs): 8.3.7, 8.2.5, 8.1.7, 7.3.8, 6.4.6 
- CVE-2026-144304 -- certifi 2025.11.12: 2026.10.18 
- CVE-2026-132092 -- django 6.0.7: 5.2.20, 6.0.11, 6.1.4 
- CVE-2026-102268 -- pyjwt 2.13.0: 2.14.0 


## Nota sobre PYSEC-2026-4146
A vuln `PYSEC-2026-4146` (pyjwt — `options` dict mutation) não tem fix disponível.
É aceite como exceção porque:
- Requer que a aplicação reutilize o mesmo `options` dict mutável entre chamadas
  com `verify_signature=False` e depois `verify_signature=True`.
- O linkding não usa PyJWT diretamente com `options` mutável (usa OIDC via
  `mozilla-django-oidc`, que constrói o dict por chamada).
- Impacto condicional — documentado no relatório (Parte I, Secção 3.1).

