
#!/bin/bash

set -e

BASE="hf.co/sergiogmn/Qwen4-35B-A3B-Cyber-GGUF:Q3_K_M"
MODELO="qwen4-cyber-cpu"
MODELFILE="Modelfile.qwen4-cyber-cpu"

# Crear Modelfile personalizado
cat > "$MODELFILE" <<EOF
FROM $BASE
PARAMETER num_ctx 16384
PARAMETER temperature 1.0
PARAMETER top_p 0.95
PARAMETER top_k 20
PARAMETER min_p 0
SYSTEM """Responde en castellano."""
EOF

# Detener el modelo si está cargado
ollama stop "$MODELO" 2>/dev/null || true

# Crear el modelo personalizado
ollama create "$MODELO" -f "$MODELFILE"

echo "Modelo creado: $MODELO"

# Mostrar parámetros
ollama show "$MODELO" --parameters

# Si se indica "crear", no ejecutar Codex
if [ "${1:-}" = "crear" ]; then
    exit 0
fi

# Ejecutar Codex CLI con Ollama local
echo "Iniciando Codex con ${MODELO}:latest..."

exec codex --oss \
    --local-provider ollama \
    --model "${MODELO}:latest"




