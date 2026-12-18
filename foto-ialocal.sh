#!/bin/sh
# (R) hackingyseguridad.com 2026
# Crear y modificar fotos en local, sin GPU, solo CPU y 32 GB de RAM.
# Motor: stable-diffusion.cpp. Modelos: Z-Image-Turbo (crear, 3 pasos)
# y FLUX.2 Klein 4B (crear y editar, 4 pasos), en GGUF Q4.
# Sintaxis shell antigua y simple, compatible con bash 1.0.x / sh.
# Requisitos: git, cmake, compilador C/C++ y unos 10 GB libres en disco.
#
# Uso:
#   sh foto-ialocal.sh instalar
#   sh foto-ialocal.sh crear "un gato en una ventana, luz dorada"
#   sh foto-ialocal.sh editar foto.jpg "ponle un sombrero rojo"
#
# En CPU cada foto tarda minutos: unos 6 a 512x512 y 11-15 a 1024x576
# en un portatil Ryzen de gama media. Paciencia.

BASE="$HOME/ia-fotos"
SD_DIR="$BASE/stable-diffusion.cpp"
SD_BIN="$SD_DIR/build-cpu/bin/sd-cli"
MODELOS="$BASE/modelos"
SALIDA="$BASE/salida"

# Hilos: nucleos FISICOS, no hilos logicos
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

descargar() {
    # descargar URL DESTINO
    if [ -f "$2" ]; then
        echo "Ya esta: $2"
        return 0
    fi
    echo "Descargando $2 ..."
    mkdir -p "$(dirname "$2")"
    if command -v curl >/dev/null 2>&1; then
        curl -fL -o "$2.tmp" "$1"
    elif command -v wget >/dev/null 2>&1; then
        wget -O "$2.tmp" "$1"
    else
        echo "Error: hace falta curl o wget."
        exit 1
    fi
    if [ $? -ne 0 ]; then
        echo "Error al descargar $1"
        rm -f "$2.tmp"
        exit 1
    fi
    mv "$2.tmp" "$2"
}

instalar() {
    for HERRAMIENTA in git cmake; do
        if ! command -v $HERRAMIENTA >/dev/null 2>&1; then
            echo "Error: falta $HERRAMIENTA."
            echo "En Debian/Kali: sudo apt install git cmake build-essential curl"
            exit 1
        fi
    done

    mkdir -p "$BASE" "$MODELOS" "$SALIDA"

    if [ ! -d "$SD_DIR" ]; then
        echo "Clonando stable-diffusion.cpp ..."
        git clone --recursive https://github.com/leejet/stable-diffusion.cpp "$SD_DIR"
        if [ $? -ne 0 ]; then
            echo "Error al clonar stable-diffusion.cpp"
            exit 1
        fi
    fi

    if [ ! -f "$SD_BIN" ]; then
        echo "Compilando para CPU (AVX2, FMA, F16C) ..."
        mkdir -p "$SD_DIR/build-cpu"
        cd "$SD_DIR/build-cpu" || exit 1
        cmake .. -DGGML_VULKAN=OFF -DGGML_AVX2=ON -DGGML_FMA=ON \
            -DGGML_F16C=ON -DCMAKE_BUILD_TYPE=Release
        if [ $? -ne 0 ]; then
            echo "Error en cmake. Si tu CPU no tiene AVX2, quita esas opciones."
            exit 1
        fi
        cmake --build . --config Release -j$HILOS
        if [ $? -ne 0 ]; then
            echo "Error al compilar."
            exit 1
        fi
    fi

    HF="https://huggingface.co"
    descargar "$HF/leejet/Z-Image-Turbo-GGUF/resolve/main/z_image_turbo-Q4_K.gguf" \
        "$MODELOS/z_image_turbo-Q4_K.gguf"
    descargar "$HF/Comfy-Org/z_image_turbo/resolve/main/split_files/vae/ae.safetensors" \
        "$MODELOS/ae.safetensors"
    descargar "$HF/unsloth/Qwen3-4B-Instruct-2507-GGUF/resolve/main/Qwen3-4B-Instruct-2507-Q4_K_M.gguf" \
        "$MODELOS/Qwen3-4B-Instruct-2507-Q4_K_M.gguf"
    descargar "$HF/unsloth/FLUX.2-klein-4B-GGUF/resolve/main/flux-2-klein-4b-Q4_K_M.gguf" \
        "$MODELOS/flux-2-klein-4b-Q4_K_M.gguf"
    descargar "$HF/Comfy-Org/vae-text-encorder-for-flux-klein-4b/resolve/main/split_files/vae/flux2-vae.safetensors" \
        "$MODELOS/flux2-vae.safetensors"

    echo ""
    echo "Listo. Todo en $BASE (unos 10 GB en disco)."
    echo "Crear:  sh foto-ialocal.sh crear \"tu descripcion\""
    echo "Editar: sh foto-ialocal.sh editar foto.jpg \"que cambiar\""
}

comprobar() {
    if [ ! -f "$SD_BIN" ]; then
        echo "Primero instala: sh foto-ialocal.sh instalar"
        exit 1
    fi
    mkdir -p "$SALIDA"
}

crear() {
    comprobar
    if [ -z "$1" ]; then
        echo "Uso: sh foto-ialocal.sh crear \"descripcion de la foto\""
        exit 1
    fi
    FECHA=`date +%Y%m%d-%H%M%S`
    echo "Creando con Z-Image-Turbo en CPU, $HILOS hilos. Tarda minutos..."
    "$SD_BIN" \
        --diffusion-model "$MODELOS/z_image_turbo-Q4_K.gguf" \
        --vae "$MODELOS/ae.safetensors" \
        --llm "$MODELOS/Qwen3-4B-Instruct-2507-Q4_K_M.gguf" \
        --cfg-scale 1.0 --steps 3 \
        -p "$1" -H 576 -W 1024 -t $HILOS \
        -o "$SALIDA/foto-$FECHA.png"
    if [ $? -eq 0 ]; then
        echo "Foto guardada en $SALIDA/foto-$FECHA.png"
    fi
}

editar() {
    comprobar
    if [ -z "$1" ] || [ -z "$2" ]; then
        echo "Uso: sh foto-ialocal.sh editar foto.jpg \"que cambiar\""
        exit 1
    fi
    if [ ! -f "$1" ]; then
        echo "Error: no existe $1"
        exit 1
    fi
    FECHA=`date +%Y%m%d-%H%M%S`
    echo "Editando con FLUX.2 Klein 4B en CPU, $HILOS hilos. Tarda minutos..."
    "$SD_BIN" \
        --diffusion-model "$MODELOS/flux-2-klein-4b-Q4_K_M.gguf" \
        --vae "$MODELOS/flux2-vae.safetensors" \
        --llm "$MODELOS/Qwen3-4B-Instruct-2507-Q4_K_M.gguf" \
        --cfg-scale 1.0 --steps 4 \
        -r "$1" -p "$2" -H 576 -W 1024 -t $HILOS \
        -o "$SALIDA/editada-$FECHA.png"
    if [ $? -eq 0 ]; then
        echo "Foto guardada en $SALIDA/editada-$FECHA.png"
    fi
}

case "$1" in
    instalar)
        instalar
        ;;
    crear)
        crear "$2"
        ;;
    editar)
        editar "$2" "$3"
        ;;
    *)
        echo "Uso:"
        echo "  sh foto-ialocal.sh instalar"
        echo "  sh foto-ialocal.sh crear \"descripcion de la foto\""
        echo "  sh foto-ialocal.sh editar foto.jpg \"que cambiar\""
        exit 1
        ;;
esac
