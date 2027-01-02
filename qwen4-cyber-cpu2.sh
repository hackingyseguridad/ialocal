#!/usr/bin/env bash
# qwen4-cyber-cpu.sh
# Crea y lanza la variante CPU de Qwen4-35B-A3B-Cyber (Q3_K_M) en Ollama,  con nombre qwen4-cyber-cpu
# lista para usarse con OpenCode (ollama launch opencode --model qwen4-cyber-cpu).
#
# Requiere: Ollama instalado y en PATH. ~29 GB de disco para el modelo base.
# Qwen4 Cyber CPU - Ollama - Contexto 16K

set -e

BASE="hf.co/sergiogmn/Qwen4-35B-A3B-Cyber-GGUF:Q3_K_M"
MODELO="qwen4-cyber-cpu"
MODELFILE="Modelfile.qwen4-cyber-cpu"

cat > "$MODELFILE" <<EOF
FROM $BASE
PARAMETER num_ctx 16384
PARAMETER temperature 1.0
PARAMETER top_p 0.95
PARAMETER top_k 20
PARAMETER min_p 0
SYSTEM """
Responde en castellano.

Eres qwen4-cyber-cpu, modelo local de hacking etico
adaptado para CPU sin GPU con 32 GB de RAM.
(R) hackingyseguridad.com, 2 de enero de 2027.
"""
EOF

ollama stop "$MODELO" 2>/dev/null || true
ollama create "$MODELO" -f "$MODELFILE"

echo "Modelo creado: $MODELO"
ollama show "$MODELO" --parameters

[ "${1:-}" = "crear" ] || ollama run "$MODELO"

