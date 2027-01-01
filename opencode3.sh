#!/bin/sh
# (R) hackingyseguridad.com 2027
# OpenCode + Ollama + Qwen4 35B-A3B CPU
# Version 1.0.4
# Contexto 16K - Sin GPU - Inferencia local
#
# Instalar Ollama:
# curl -fsSL https://ollama.com/install.sh | sh
#
# Instalar OpenCode:
# curl -fsSL https://opencode.ai/install | bash

set -e

MODELO_BASE="qwen4:35b-a3b"
MODELO_CPU="qwen4-cpu:latest"
MODELFILE="Modelfile.qwen4-cpu"
CONTEXTO="16384"

export PATH="$HOME/.local/bin:$HOME/.opencode/bin:$PATH"
export LANG=es_ES.UTF-8
export LC_ALL=es_ES.UTF-8

clear
echo
cat <<'EOF'
                                   ▄
  █▀▀█ █▀▀█ █▀▀█ █▀▀▄ █▀▀▀ █▀▀█ █▀▀█ █▀▀█
  █  █ █  █ █▀▀▀ █  █ █    █  █ █  █ █▀▀▀
  ▀▀▀▀ █▀▀▀ ▀▀▀▀ ▀  ▀ ▀▀▀▀ ▀▀▀▀ ▀▀▀▀ ▀▀▀▀
EOF

echo
echo "hackingyseguridad.com -- v1.0.4"
echo "OpenCode + Ollama + Qwen4 35B-A3B CPU"
echo "Modelo base: $MODELO_BASE"
echo "Modelo CPU: $MODELO_CPU"
echo "Contexto: $CONTEXTO tokens"
echo

# Comprobar aplicaciones

command -v ollama >/dev/null 2>&1 || {
    echo "Error: Ollama no esta instalado."
    exit 1
}

command -v opencode >/dev/null 2>&1 || {
    echo "Error: OpenCode no esta instalado."
    exit 1
}

ollama --version
opencode --version

# Comprobar servidor Ollama

ollama list >/dev/null

# Descargar modelo base si no existe

if ! ollama show "$MODELO_BASE" >/dev/null 2>&1; then
    echo "Descargando $MODELO_BASE (unos 37 GB)..."
    ollama pull "$MODELO_BASE"
fi

# Generar Modelfile para CPU

cat > "$MODELFILE" <<EOF
FROM $MODELO_BASE
PARAMETER num_ctx $CONTEXTO
PARAMETER num_gpu 0
PARAMETER draft_num_predict 0
SYSTEM """Responde en castellano."""
EOF

# Crear o actualizar variante CPU

echo
echo "Configurando $MODELO_CPU..."

ollama stop "$MODELO_CPU" 2>/dev/null || true
ollama create "$MODELO_CPU" -f "$MODELFILE"

echo
echo "Modelo preparado: $MODELO_CPU"
ollama show "$MODELO_CPU" --parameters

echo
echo "Iniciando OpenCode con Qwen4 CPU..."
echo

# Ejecutar OpenCode

exec ollama launch opencode --model "$MODELO_CPU"
