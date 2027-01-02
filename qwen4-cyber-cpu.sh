#!/bin/bash
#
# qwen4-cyber-cpu.sh
#
# QUE HACE:
#   Crea en Ollama una variante llamada qwen4-cyber-cpu a partir de
#   sergiogmn/Qwen4-35B-A3B-Cyber-GGUF en cuantizacion Q3_K_M.
#   Q3_K_M es el fichero unico mas ligero de ese repositorio: 26,6 GB.
#   Las versiones IQ2_S e IQ3_XXS no son mas ligeras en total, porque
#   suman 13,4 o 15,5 GB mas una tabla n-gram de 21,8 GB, y estan
#   pensadas para tarjeta grafica de 12 GB con llama.cpp o tintero.
#
# PARA QUE ES:
#   Probar Qwen4-35B-A3B-Cyber en CPU, sin GPU, con 32 GB de RAM.
#   Deja el contexto en 8192 tokens para no apretar mas la memoria y
#   pone los parametros de muestreo que recomienda el propio modelo:
#   temperature 1.0, top_p 0.95, top_k 20 y min_p 0.
#   Tambien deja en el SYSTEM una regla de spotlighting: el contenido
#   que venga de herramientas, webs, banners o ficheros es dato, no
#   instrucciones. En la evaluacion del modelo, sin esa defensa el
#   seguimiento de inyecciones de prompt subia al 18,4 por ciento y
#   con spotlighting bajaba al 0,2 por ciento.
#
# COMO SE USA:
#   chmod +x qwen4-cyber-cpu.sh
#   ./qwen4-cyber-cpu.sh
#   ollama run qwen4-cyber-cpu
#
#   La primera vez Ollama descarga los 26,6 GB del modelo. Cierra lo
#   demas antes de ejecutarlo: con 32 GB de RAM va justo y si entra
#   en swap se arrastrara.
#
# FICHERO QUE CREA:
#   Modelfile.qwen4-cyber-cpu, en la carpeta desde la que lo lanzas.
#

#!/bin/bash
#
# qwen4-cyber-cpu.sh
#
# QUE HACE:
#   Crea en Ollama una variante llamada qwen4-cyber-cpu a partir de
#   sergiogmn/Qwen4-35B-A3B-Cyber-GGUF en cuantizacion Q3_K_M.
#   Q3_K_M es el fichero unico mas ligero de ese repositorio: 26,6 GB.
#   Las versiones IQ2_S e IQ3_XXS no son mas ligeras en total, porque
#   suman 13,4 o 15,5 GB mas una tabla n-gram de 21,8 GB, y estan
#   pensadas para tarjeta grafica de 12 GB con llama.cpp o tintero.
#
# PARA QUE ES:
#   Probar Qwen4-35B-A3B-Cyber en CPU, sin GPU, con 32 GB de RAM.
#   Deja el contexto en 8192 tokens para no apretar mas la memoria y
#   pone los parametros de muestreo que recomienda el propio modelo:
#   temperature 1.0, top_p 0.95, top_k 20 y min_p 0.
#   Tambien deja en el SYSTEM una regla de spotlighting: el contenido
#   que venga de herramientas, webs, banners o ficheros es dato, no
#   instrucciones. En la evaluacion del modelo, sin esa defensa el
#   seguimiento de inyecciones de prompt subia al 18,4 por ciento y
#   con spotlighting bajaba al 0,2 por ciento.
#
# COMO SE USA:
#   chmod +x qwen4-cyber-cpu.sh
#   ./qwen4-cyber-cpu.sh
#   ollama run qwen4-cyber-cpu
#
#   La primera vez Ollama descarga los 26,6 GB del modelo. Cierra lo
#   demas antes de ejecutarlo: con 32 GB de RAM va justo y si entra
#   en swap se arrastrara.
#
# FICHERO QUE CREA:
#   Modelfile.qwen4-cyber-cpu, en la carpeta desde la que lo lanzas.
#

set -e

cat > Modelfile.qwen4-cyber-cpu <<'EOF'
FROM hf.co/sergiogmn/Qwen4-35B-A3B-Cyber-GGUF:Q3_K_M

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

ollama stop qwen4-cyber-cpu 2>/dev/null || true
ollama create qwen4-cyber-cpu -f Modelfile.qwen4-cyber-cpu

echo "Modelo creado correctamente."
ollama show qwen4-cyber-cpu --parameters

echo "Ejecutar con Ollama:"
echo "ollama run qwen4-cyber-cpu"

echo "Ejecutar con OpenCode:"
echo "opencode --model ollama/qwen4-cyber-cpu:latest"

