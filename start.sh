#!/usr/bin/env bash
# Arranca el servidor SWI-Prolog con el motor experto
set -e

cd "$(dirname "$0")"

PORT="${PORT:-8090}"
export PORT

echo ""
echo "  ╔══════════════════════════════════════════╗"
echo "  ║   Sistema Experto — Asesor Hardware       ║"
printf "  ║   Motor: SWI-Prolog · Puerto: %-10s ║\n" "$PORT"
echo "  ╚══════════════════════════════════════════╝"
echo ""

swipl server.pl
