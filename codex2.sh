
#!/bin/sh

set -e

BASE="qwen4:35b-a3b"
MODELO="qwen4-35b-cpu"
MODELFILE="Modelfile.qwen4-35b-cpu"

# Descargar modelo base si no existe
if ollama show "$BASE" >/dev/null 2>&1
then
    echo "Modelo base disponible: $BASE"
else
    ollama pull "$BASE"
fi

# Crear Modelfile
cat > "$MODELFILE" <<EOF
FROM $BASE
PARAMETER num_ctx 16384
PARAMETER temperature 1.0
PARAMETER top_p 0.95
PARAMETER top_k 20
PARAMETER min_p 0
SYSTEM """Responde en castellano."""
EOF

# Detener modelo anterior
ollama stop "$MODELO" 2>/dev/null || true

# Crear modelo personalizado
ollama create "$MODELO" -f "$MODELFILE"

echo "Modelo creado: $MODELO"

ollama show "$MODELO" --parameters

# Opcion de crear sin ejecutar
if test "$1" = "crear"
then
    exit 0
fi

# Ejecutar Codex con Ollama
echo "Iniciando Codex CLI..."

exec codex --oss --local-provider ollama --model "$MODELO:latest"
