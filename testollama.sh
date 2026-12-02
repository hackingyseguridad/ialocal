#!/bin/sh

# Consulta mínima a api de Ollama (compatible shells antiguos)
# hackingyseguridad.com 2026

URL="http://localhost:11434/api/chat"
MODELO="${MODELO:-qwen2.5:1.5b}"

preguntar() {
  pregunta="$1"
  json="{\"model\":\"$MODELO\",\"stream\":false,\"options\":{\"temperature\":0,\"num_predict\":50},\"messages\":[{\"role\":\"user\",\"content\":\"$pregunta\"}]}"
  curl -s -X POST "$URL" \
    -H "Content-Type: application/json" \
    -d "$json" | sed -n 's/.*"content":"\([^"]*\)".*/\1/p'
}

echo "Modelo: $(preguntar "Qué modelo de IA eres")"
echo "Versión: $(preguntar "Qué versión del modelo eres")"
