#!/bin/sh
# (R) hackingyseguridad.com 2027
# Claude Code + Ollama + Qwen4 Cyber CPU
# Version 1.0.4
# Contexto: 32768 tokens
# Ejecucion local mediante CPU

set -e

MODELO_BASE="hf.co/sergiogmn/Qwen4-35B-A3B-Cyber-GGUF:Q3_K_M"
MODELO="qwen4-cyber-cpu:latest"
CONTEXTO="32768"
MODELFILE="Modelfile.qwen4-cyber-cpu"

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
echo "hackingyseguridad.com -- v1.0.4"
echo "Claude Code + Ollama + Qwen4 Cyber CPU"
echo "Modelo: $MODELO"
echo "Contexto: $CONTEXTO tokens"
echo

# Comprobar aplicaciones

command -v ollama >/dev/null 2>&1 || {
    echo "Error: Ollama no esta instalado."
    exit 1
}

command -v claude >/dev/null 2>&1 || {
    echo "Error: Claude Code no esta instalado."
    exit 1
}

ollama --version
claude --version

# Comprobar servidor Ollama

ollama list >/dev/null || {
    echo "Error: el servidor Ollama no esta disponible."
    exit 1
}

# Descargar modelo base solamente si no existe

if ! ollama show "$MODELO_BASE" >/dev/null 2>&1; then
    echo "Descargando modelo base..."
    ollama pull "$MODELO_BASE"
fi

# Configurar modelo para CPU y contexto de 32K

cat > "$MODELFILE" <<EOF
FROM $MODELO_BASE
PARAMETER num_ctx $CONTEXTO
PARAMETER num_gpu 0
PARAMETER temperature 1.0
PARAMETER top_p 0.95
PARAMETER top_k 20
PARAMETER min_p 0
SYSTEM """Responde en castellano."""
EOF

# Actualizar modelo

echo
echo "Configurando $MODELO..."

ollama stop "$MODELO" 2>/dev/null || true
ollama create "$MODELO" -f "$MODELFILE"

echo
ollama show "$MODELO" --parameters
echo

# Conexion local Claude Code + Ollama

unset ANTHROPIC_API_KEY

export ANTHROPIC_BASE_URL="http://127.0.0.1:11434"
export ANTHROPIC_AUTH_TOKEN="ollama"
export CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1

echo "Servidor: $ANTHROPIC_BASE_URL"
echo "Modelo: $MODELO"
echo "Contexto: $CONTEXTO"
echo
echo "Iniciando Claude Code..."
echo

exec claude --model "$MODELO"

