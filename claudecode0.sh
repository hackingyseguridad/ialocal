#!/bin/sh
# (R) hackingyseguridad.com 2027
# Claude Code + Ollama + Qwen4 Cyber CPU
# Version 1.0.3
#
# Modelo original:
# hf.co/sergiogmn/Qwen4-35B-A3B-Cyber-GGUF:Q3_K_M

MODELO="qwen4-cyber-cpu:latest"

export PATH="$HOME/.local/bin:$PATH"
export LANG=es_ES.UTF-8
export LC_ALL=es_ES.UTF-8

clear
echo
cat <<'EOF'
 ██████  ██       █████  ██    ██ ██████  ███████
██       ██      ██   ██ ██    ██ ██   ██ ██
██       ██      ███████ ██    ██ ██   ██ █████
██       ██      ██   ██ ██    ██ ██   ██ ██
 ██████  ███████ ██   ██  ██████  ██████  ███████

 ██████  ██████  ██████  ███████
██       ██   ██ ██   ██ ██
██       ██   ██ ██   ██ █████
██       ██   ██ ██   ██ ██
 ██████  ██████  ██████  ███████
EOF

echo
echo "hackingyseguridad.com -- v1.0.3"
echo "Claude Code + Ollama"
echo "Modelo: $MODELO"
echo

ollama --version
claude --version

export ANTHROPIC_BASE_URL="http://127.0.0.1:11434"
export ANTHROPIC_AUTH_TOKEN="ollama"
export ANTHROPIC_API_KEY=""

echo
echo "Iniciando Claude Code con Qwen4 Cyber CPU..."
echo

exec claude --model "$MODELO"
