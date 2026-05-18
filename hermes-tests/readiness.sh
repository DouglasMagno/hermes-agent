#!/usr/bin/env bash
# readiness.sh — 5 critérios de readiness para F3 (Hermes Agent)
# Uso: ./readiness.sh [--verbose]

set -euo pipefail

VERBOSE=0
if [[ "${1:-}" == "--verbose" ]]; then
  VERBOSE=1
fi

PASS=0
FAIL=0

check() {
  local name="$1"
  local cmd="$2"
  if eval "$cmd" >/dev/null 2>&1; then
    echo "[PASS] $name"
    PASS=$((PASS + 1))
  else
    echo "[FAIL] $name"
    FAIL=$((FAIL + 1))
  fi
}

# Critério 1: hermes CLI disponível no PATH
check "C1: hermes CLI no PATH" "command -v hermes"

# Critério 2: ambiente Python (venv ou .venv) ativo ou presente
check "C2: venv Python presente" "test -d .venv || test -d venv || test -n \"\${VIRTUAL_ENV:-}\""

# Critério 3: config.yaml do usuário existe
check "C3: config.yaml do usuário" "test -f \$HOME/.hermes/config.yaml"

# Critério 4: diretório de skills padrão existe e tem permissão de leitura
check "C4: diretório de skills" "test -d \$HOME/.hermes/skills && test -r \$HOME/.hermes/skills"

# Critério 5: Python consegue importar hermes_agent (módulo principal)
check "C5: módulo hermes_agent importável" "python3 -c 'import hermes_agent' 2>/dev/null || python3 -c 'import run_agent' 2>/dev/null"

if [[ $VERBOSE -eq 1 ]]; then
  echo ""
  echo "=== Resumo ==="
  echo "PASS: $PASS"
  echo "FAIL: $FAIL"
  echo "TOTAL: $((PASS + FAIL))"
fi

if [[ $FAIL -gt 0 ]]; then
  exit 1
fi

exit 0
