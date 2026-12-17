#!/bin/sh
# Qwen4-35B-A3B en CPU con Ollama, para un PC con 32 GB de RAM.
# Compatible con shells antiguos: sintaxis POSIX simple, sin arrays
# ni construcciones modernas de bash.
# hackingyseguridad.com 2026
#
# Uso:
#   sh qwen4-cpu.sh          descarga, crea la variante CPU y la arranca
#   sh qwen4-cpu.sh crear    solo descarga y crea la variante, sin arrancar

MODELO_BASE="qwen4:35b-a3b"
MODELO_CPU="qwen4-cpu"
CONTEXTO="16384"

# Comprobar que ollama existe
if ! command -v ollama >/dev/null 2>&1; then
    echo "Error: no se encuentra ollama en el PATH."
    echo "Instala Ollama 0.40.21 o posterior y vuelve a intentarlo."
    exit 1
fi

echo "Version de Ollama:"
ollama --version
echo "Se necesita Ollama 0.40.21 o posterior para este modelo."
echo ""

# Descargar el modelo base (unos 37 GB; si ya esta, no lo repite)
echo "Descargando $MODELO_BASE (puede tardar; son unos 37 GB)..."
ollama pull "$MODELO_BASE"
if [ $? -ne 0 ]; then
    echo "Error al descargar $MODELO_BASE"
    exit 1
fi

# Crear el Modelfile en un directorio temporal
DIR_TMP="/tmp/qwen4-cpu-$$"
mkdir -p "$DIR_TMP"
if [ $? -ne 0 ]; then
    echo "Error: no se pudo crear $DIR_TMP"
    exit 1
fi

# draft_num_predict 0 desactiva la decodificacion especulativa (MTP),
# que en CPU frena mucho. num_ctx limita el contexto para no
# reservar memoria para la ventana de un millon de tokens.
cat > "$DIR_TMP/Modelfile" <<EOF
FROM $MODELO_BASE
PARAMETER draft_num_predict 0
PARAMETER num_ctx $CONTEXTO
EOF

echo "Creando la variante $MODELO_CPU (reutiliza los mismos pesos)..."
ollama create "$MODELO_CPU" -f "$DIR_TMP/Modelfile"
ESTADO=$?
rm -rf "$DIR_TMP"
if [ $ESTADO -ne 0 ]; then
    echo "Error al crear $MODELO_CPU"
    exit 1
fi

echo ""
echo "Listo. Variante creada: $MODELO_CPU"
echo "Contexto: $CONTEXTO tokens. Decodificacion especulativa: desactivada."
echo ""

if [ "$1" = "crear" ]; then
    echo "Para arrancarlo cuando quieras:"
    echo "  ollama run $MODELO_CPU"
    exit 0
fi

echo "Arrancando $MODELO_CPU (Ctrl+D para salir)..."
exec ollama run "$MODELO_CPU"
