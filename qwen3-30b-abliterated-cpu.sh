#!/bin/sh
#
# qwen3-30b-abliterated-cpu.sh
# -----------------------------
# QUE HACE:
#   Descarga con Ollama el modelo Qwen3-30B-A3B-Instruct-2507 en su
#   version abliterada (sin censura) de huihui_ai, en cuantizacion
#   Q4_K_M, y lo arranca en modo chat interactivo.
#
# PARA QUE ES:
#   Es la alternativa que SI cabe en un PC solo con CPU y 32 GB de
#   RAM, sin GPU. Es un MoE: 30.500 millones de parametros en total
#   pero solo unos 3.000 millones activos por token, asi que en CPU
#   se mueve como un modelo pequeno aunque ocupe como uno grande.
#   El fichero Q4_K_M pesa unos 18,6 GB y con contexto de 8192
#   tokens el consumo estimado es de unos 20,2 GB de RAM: quedan
#   unos 12 GB libres para el sistema y tus programas.
#   No es el DeepSeek gigante de 510 GB: ese no cabe ni de lejos.
#
# REQUISITOS:
#   - Ollama instalado y el servicio en marcha (ollama serve o el
#     servicio systemd, segun lo tengas).
#   - Unos 19 GB libres en disco para la descarga.
#   - 32 GB de RAM. Cierra lo que no uses si vas justo.
#
# COMO SE USA:
#   sh qwen3-30b-abliterated-cpu.sh
#
#   Sin argumentos. La primera vez descarga el modelo (tarda, son
#   18,6 GB) y despues entra directamente al chat. Las siguientes
#   veces la descarga ya esta hecha y entra al chat al momento.
#   Para salir del chat: /bye
#
# NOTAS:
#   - El contexto se deja en 8192 tokens a proposito: con mas
#     contexto la cache KV crece y en 32 GB se nota. Si quieres
#     probar con mas, cambia el 8192 de abajo por 16384 y vigila
#     la RAM con free -h en otra terminal.
#   - Es un modelo de terceros sin filtros de rechazo: lo que
#     responda es cosa tuya revisarlo, como siempre.
#   - Compatible con shell antiguo: sin bashismos.
#
# MODELO:
#   huihui_ai/qwen3-abliterated:30b-a3b-instruct-2507-q4_K_M
#

MODELO="huihui_ai/qwen3-abliterated:30b-a3b-instruct-2507-q4_K_M"
CONTEXTO=8192

echo "Modelo:   $MODELO"
echo "Contexto: $CONTEXTO tokens"
echo "Descargando si hace falta (18,6 GB la primera vez)..."
ollama pull "$MODELO"

echo "Creando variante local qwen3-abliterado-cpu con contexto $CONTEXTO..."
printf 'FROM %s\nPARAMETER num_ctx %s\n' "$MODELO" "$CONTEXTO" > /tmp/Modelfile-qwen3-abliterado
ollama create qwen3-abliterado-cpu -f /tmp/Modelfile-qwen3-abliterado

echo "Arrancando chat. Para salir: /bye"
ollama run qwen3-abliterado-cpu
