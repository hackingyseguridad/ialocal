#!/bin/sh
# Ollama + qwen3-coder:30b (A3B) en CPU, sin GPU, 32 GB de RAM,
# combinado con Claude Code como agente.
# Sintaxis shell antigua y simple, compatible con bash 1.0.x / sh.
#
# Uso:
#   sh ollama-claude-cpu.sh          descarga, crea la variante CPU y
#                                    arranca Claude Code con ella
#   sh ollama-claude-cpu.sh crear    solo descarga y crea, sin arrancar
#   sh ollama-claude-cpu.sh chat     arranca solo el chat de Ollama
#   sh ollama-claude-cpu.sh servidor arranca el servidor de Ollama con
#                                    flash attention y cache KV q8_0
#                                    (solo si no corre ya como servicio)
#
# OJO: OLLAMA_FLASH_ATTENTION y OLLAMA_KV_CACHE_TYPE las lee el
# servidor de Ollama al arrancar, no el cliente. Exportarlas aqui no
# cambia un Ollama que ya este corriendo como servicio. En Linux con
# systemd: sudo systemctl edit ollama.service, anade bajo [Service]
#   Environment="OLLAMA_FLASH_ATTENTION=1"
#   Environment="OLLAMA_KV_CACHE_TYPE=q8_0"
# y despues: sudo systemctl daemon-reload
#            sudo systemctl restart ollama

ACCION="$1"
MODELO_BASE="qwen3-coder:30b"
MODELO_CPU="qwen3-coder-cpu"
CONTEXTO="32768"

# Hilos: nucleos FISICOS, no hilos logicos. nproc cuenta los logicos
# (con hyperthreading, el doble), y mas hilos que nucleos va peor.
HILOS=""
if command -v lscpu >/dev/null 2>&1; then
    # Sin usar "set --": pisaria los argumentos $1, $2... del script
    HILOS=`lscpu -p=CORE,SOCKET 2>/dev/null | grep -v '^#' | sort -u | wc -l | tr -d ' '`
    if [ "$HILOS" = "0" ]; then
        HILOS=""
    fi
fi
if [ -z "$HILOS" ] && command -v nproc >/dev/null 2>&1; then
    HILOS=`nproc`
fi
if [ -z "$HILOS" ]; then
    HILOS="8"
fi

# Comprobar que ollama existe
if ! command -v ollama >/dev/null 2>&1; then
    echo "Error: no se encuentra ollama en el PATH."
    echo "Instala Ollama y vuelve a intentarlo."
    exit 1
fi

# Ajustes que ayudan en CPU con contexto largo. Solo surten efecto
# si el servidor arranca con ellas (ver cabecera y modo servidor).
OLLAMA_FLASH_ATTENTION="1"
OLLAMA_KV_CACHE_TYPE="q8_0"
export OLLAMA_FLASH_ATTENTION OLLAMA_KV_CACHE_TYPE

if [ "$ACCION" = "servidor" ]; then
    echo "Arrancando el servidor de Ollama con flash attention y q8_0."
    echo "Si ya corre como servicio, esto fallara por puerto ocupado:"
    echo "en ese caso pon las variables en el servicio y reinicialo."
    exec ollama serve
fi

echo "Aviso: flash attention y cache q8_0 solo valen si el servidor"
echo "de Ollama arranco con esas variables. Si corre como servicio,"
echo "ponlas en el servicio y reinicialo (ver cabecera del script)."
echo ""
echo "Descargando $MODELO_BASE (unos 19 GB; si ya esta, no lo repite)..."
ollama pull "$MODELO_BASE"
if [ $? -ne 0 ]; then
    echo "Error al descargar $MODELO_BASE"
    exit 1
fi

# Crear la variante CPU con contexto e hilos sensatos
DIR_TMP="/tmp/ollama-claude-cpu-$$"
mkdir -p "$DIR_TMP"
if [ $? -ne 0 ]; then
    echo "Error: no se pudo crear $DIR_TMP"
    exit 1
fi

cat > "$DIR_TMP/Modelfile" <<EOF
FROM $MODELO_BASE
PARAMETER num_ctx $CONTEXTO
PARAMETER num_thread $HILOS
EOF

echo "Creando la variante $MODELO_CPU (contexto $CONTEXTO, $HILOS hilos)..."
ollama create "$MODELO_CPU" -f "$DIR_TMP/Modelfile"
ESTADO=$?
rm -rf "$DIR_TMP"
if [ $ESTADO -ne 0 ]; then
    echo "Error al crear $MODELO_CPU"
    exit 1
fi

echo ""
echo "Listo: $MODELO_CPU en CPU, sin GPU."
echo "Recuerda no exponer el puerto 11434 a la red."
echo ""

if [ "$ACCION" = "crear" ]; then
    echo "Para arrancar Claude Code con el modelo local:"
    echo "  ollama launch claude --model $MODELO_CPU"
    exit 0
fi

if [ "$ACCION" = "chat" ]; then
    echo "Arrancando el chat de Ollama (Ctrl+D para salir)..."
    exec ollama run "$MODELO_CPU"
fi

# Por defecto: Claude Code como agente contra Ollama en local
if command -v claude >/dev/null 2>&1; then
    echo "Arrancando Claude Code con $MODELO_CPU..."
    exec ollama launch claude --model "$MODELO_CPU"
else
    echo "No se encuentra Claude Code (claude) en el PATH."
    echo "Arranco solo el chat de Ollama (Ctrl+D para salir)..."
    exec ollama run "$MODELO_CPU"
fi
