#!/usr/bin/env bash
# qwen4-cyber-cpu.sh
# Crea y lanza la variante CPU de Qwen4-35B-A3B-Cyber (Q3_K_M) en Ollama,
# lista para usarse con OpenCode (ollama launch opencode --model qwen4-cyber-cpu).
#
# Requiere: Ollama instalado y en PATH. ~29 GB de disco para el modelo base.

set -e

MODELO_BASE="hf.co/sergiogmn/Qwen4-35B-A3B-Cyber-GGUF:Q3_K_M"
MODELO_CPU="qwen4-cyber-cpu"
MODELFILE="Modelfile.qwen4-cyber-cpu"

cat > "$MODELFILE" <<EOF
FROM $MODELO_BASE
PARAMETER num_ctx 8192
PARAMETER temperature 1.0
PARAMETER top_p 0.95
PARAMETER top_k 20
PARAMETER min_p 0
SYSTEM """Responde en castellano."""
EOF

ollama create "$MODELO_CPU" -f "$MODELFILE"

if [ "$1" = "crear" ]; then
    echo "Modelo '$MODELO_CPU' creado. Para arrancarlo:"
    echo "  ollama run $MODELO_CPU"
    echo "  ollama launch opencode --model $MODELO_CPU"
    exit 0
fi

ollama run "$MODELO_CPU"
