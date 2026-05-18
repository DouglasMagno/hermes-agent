#!/usr/bin/env bash
# validate_tests.sh — Validação da suite de testes de carga + readiness
# Uso: ./validate_tests.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

ERRORS=0

echo "=== Validação da Suite F3-B-7 ==="
echo ""

# 1. Verifica se load-test.js existe e é sintaticamente válido (k6 inspect)
echo "[1/4] Verificando load-test.js..."
if [[ -f load-test.js ]]; then
  # Tenta validar com k6 inspect via Docker (sem precisar de serviço)
  if docker run --rm -v "$SCRIPT_DIR:/scripts" grafana/k6:latest inspect /scripts/load-test.js > /dev/null 2>&1; then
    echo "  PASS: load-test.js válido"
  else
    echo "  FAIL: load-test.js inválido ou k6 inspect falhou"
    ((ERRORS++))
  fi
else
  echo "  FAIL: load-test.js não encontrado"
  ((ERRORS++))
fi

# 2. Verifica se readiness.sh existe e é executável
echo "[2/4] Verificando readiness.sh..."
if [[ -f readiness.sh ]]; then
  if [[ -x readiness.sh ]]; then
    echo "  PASS: readiness.sh existe e é executável"
  else
    echo "  FAIL: readiness.sh não é executável"
    ((ERRORS++))
  fi
else
  echo "  FAIL: readiness.sh não encontrado"
  ((ERRORS++))
fi

# 3. Verifica se o script k6 greppable (k6 run ... | grep p99)
echo "[3/4] Verificando se 'k6 run load-test.js | grep p99' é possível..."
if grep -q "p(99)" load-test.js 2>/dev/null; then
  echo "  PASS: threshold p99 definido em load-test.js"
else
  echo "  FAIL: threshold p99 não encontrado em load-test.js"
  ((ERRORS++))
fi

# 4. Verifica se o teste de carga atinge 100 req/s por 30s
echo "[4/4] Verificando parâmetros de carga (100 VUs, 30s)..."
if grep -q "vus: 100" load-test.js && grep -q "duration: '30s'" load-test.js; then
  echo "  PASS: 100 VUs por 30s configurado"
else
  echo "  FAIL: configuração de carga incorreta"
  ((ERRORS++))
fi

echo ""
if [[ $ERRORS -eq 0 ]]; then
  echo "=== TODAS AS VALIDAÇÕES PASSARAM ==="
  exit 0
else
  echo "=== $ERRORS VALIDAÇÃO(S) FALHARAM ==="
  exit 1
fi
