# Suite de Testes F3-B-7

Testes de carga (k6) e readiness para o Hermes Agent.

## Arquivos

- **load-test.js** — Teste de carga com k6: 100 VUs, 30s, p99 < 30s
- **readiness.sh** — Script de readiness com 5 critérios F3
- **validate_tests.sh** — Validação da suite (verifica sintaxe e critérios)

## Uso

### Validar a suite (sem serviço)

```bash
./validate_tests.sh
```

### Teste de carga (requer serviço)

```bash
# Com Docker (sem k6 local)
docker run --rm -v "$(pwd):/scripts" grafana/k6:latest run /scripts/load-test.js

# Ou com k6 instalado localmente
k6 run load-test.js
```

O teste atinge 100 req/s durante 30 segundos. O threshold `p99<30s` garante que 99% das requisições respondam em menos de 30 segundos.

### Readiness

```bash
./readiness.sh [--verbose]
```

Critérios F3:
1. hermes CLI disponível no PATH
2. Ambiente Python (venv/.venv) presente
3. Configuração do usuário (`~/.hermes/config.yaml`)
4. Diretório de skills acessível (`~/.hermes/skills`)
5. Módulo `hermes_agent` importável pelo Python

## Variáveis de ambiente

- `HERMES_BASE_URL` — URL base para o teste de carga (default: `http://localhost:8000`)
