
#!/usr/bin/env bash
# (R) hackingyseguridad.com 2027
# OpenCode + Ollama + Qwen4 Cyber CPU
# Version 1.0.4
# Modelo local Q3_K_M - Contexto 16K
#
# Instalar Ollama:
# curl -fsSL https://ollama.com/install.sh | sh
#
# Instalar OpenCode:
# curl -fsSL https://opencode.ai/install | bash

set -e

BASE="hf.co/sergiogmn/Qwen4-35B-A3B-Cyber-GGUF:Q3_K_M"
MODELO="qwen4-cyber-cpu:latest"
MODELFILE="Modelfile.qwen4-cyber-cpu"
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
echo "OpenCode + Ollama + Qwen4 Cyber CPU"
echo "Modelo: $MODELO"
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

if ! ollama show "$BASE" >/dev/null 2>&1; then
    echo "Descargando modelo base..."
    ollama pull "$BASE"
fi

# Generar Modelfile

cat > "$MODELFILE" <<EOF
FROM $BASE
PARAMETER num_ctx $CONTEXTO
PARAMETER num_gpu 0
PARAMETER temperature 1.0
PARAMETER top_p 0.95
PARAMETER top_k 20
PARAMETER min_p 0
SYSTEM """Responde en castellano."""
EOF

# Crear o actualizar modelo CPU

echo
echo "Configurando $MODELO..."

ollama stop "$MODELO" 2>/dev/null || true
ollama create "$MODELO" -f "$MODELFILE"

echo
echo "Modelo preparado: $MODELO"
ollama show "$MODELO" --parameters

echo
echo "Iniciando OpenCode con Qwen4 Cyber CPU..."
echo

# Ejecutar OpenCode

exec ollama launch opencode --model "$MODELO"
