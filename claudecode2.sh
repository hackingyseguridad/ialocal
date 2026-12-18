#!/bin/sh
# (R) hackingyseguridad.com 2026
# Script Bash Shell 1.0.x para ejecutar interface Claude Code, con ollama, impulsado por otro modelo offline
# Tenemos que instalar Ollama
#  curl -fsSL https://ollama.com/install.sh | sh
# Tenemos que instalar primero Claude , con API Gratuita, sin saldo ni inscripcion
#  curl -fsSL https://claude.ai/install.sh | bash
echo
echo "... "
echo
ollama -v
echo " "
cat << 'EOF'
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
~/.local/bin/./claude -V
claude doctor
echo
echo "Interface CLAUDE CODE , impulsado por otro modelo offline -- hackingyseguridad.com -- v1.0 "
echo "/"
export LANG=es_US.UTF-8
export LC_ALL=es_ES.UTF-8
sleep 3

# Ollama + qwen4:35b-a3b (A3B) en CPU, sin GPU, 32 GB de RAM,
# combinado con Claude Code como agente.
# Sintaxis shell antigua y simple, compatible con bash 1.0.x / sh.
# Necesita Ollama 0.40.21 o posterior y unos 37 GB libres en disco.
#
#   sh claudecode-qwen4-cpu.sh crear    solo descarga y crea, sin arrancar
#   sh claudecode-qwen4-cpu.sh chat     arranca solo el chat de Ollama


MODELO_BASE="qwen4:35b-a3b"
MODELO_CPU="qwen4-cpu"
CONTEXTO="16384"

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
    echo "Instala Ollama 0.40.21 o posterior y vuelve a intentarlo."
    exit 1
fi

# Ajustes que ayudan en CPU con contexto largo. OJO: las lee el
# servidor de Ollama al arrancar; si corre como servicio systemd,
# ponlas con: sudo systemctl edit ollama.service y reinicia el servicio.
OLLAMA_FLASH_ATTENTION="1"
OLLAMA_KV_CACHE_TYPE="q8_0"
export OLLAMA_FLASH_ATTENTION OLLAMA_KV_CACHE_TYPE

echo "Descargando $MODELO_BASE (unos 37 GB; si ya esta, no lo repite)..."
ollama pull "$MODELO_BASE"
if [ $? -ne 0 ]; then
    echo "Error al descargar $MODELO_BASE"
    exit 1
fi

# Crear la variante CPU: contexto limitado para 32 GB de RAM,
# hilos sensatos y decodificacion especulativa (MTP) desactivada,
# porque en CPU frena mucho en este modelo.
DIR_TMP="/tmp/ollama-claude-qwen4-cpu-$$"
mkdir -p "$DIR_TMP"
if [ $? -ne 0 ]; then
    echo "Error: no se pudo crear $DIR_TMP"
    exit 1
fi

cat > "$DIR_TMP/Modelfile" <<EOF
FROM $MODELO_BASE
PARAMETER draft_num_predict 0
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

if [ "$1" = "crear" ]; then
    echo "Para arrancar Claude Code con el modelo local:"
    echo "  ollama launch claude --model $MODELO_CPU"
    exit 0
fi

if [ "$1" = "chat" ]; then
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
