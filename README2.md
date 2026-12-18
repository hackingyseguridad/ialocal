# ialocal

**Asistentes de IA 100% locales (Ollama + Claude Code / OpenCode / Codex) para apoyo en hacking ético y pentesting, sin enviar datos a la nube.**

<img style="float:left" alt="Banner del proyecto ialocal — IA local para hacking ético" src="https://github.com/hackingyseguridad/ialocal/blob/main/banner2.png">

Scripts en Bash/Python3 para **Linux/Debian/Kali** que automatizan la instalación de un asistente de IA funcionando **100% en local**, offline y aislado, pensado como apoyo en auditorías de seguridad y pruebas de penetración autorizadas: análisis de CVEs, generación de pruebas de concepto (POC) y scripts de explotación, sin que los datos del cliente salgan de la máquina.

<img style="float:left" alt="Esquema del proyecto ialocal" src="https://github.com/hackingyseguridad/ialocal/blob/main/ialocal.png">

---

## Tabla de contenidos

1. [¿Por qué IA local?](#por-qué-ia-local)
2. [Aviso legal y ético](#aviso-legal-y-ético)
3. [Requisitos](#requisitos)
4. [Quick start](#quick-start)
5. [Instalación](#instalación)
6. [Arquitectura](#arquitectura)
7. [Modelos recomendados](#modelos-recomendados)
8. [Adaptar un modelo para CPU (32 GB RAM)](#adaptar-un-modelo-para-cpu-32-gb-ram)
9. [Flujo de trabajo típico](#flujo-de-trabajo-típico)
10. [IA aplicada al pentesting: fases](#ia-aplicada-al-pentesting-fases)
11. [Scripts incluidos](#scripts-incluidos)
12. [Configuración de agentes](#configuración-de-agentes)
13. [Modelos de IA compatibles](#modelos-de-ia-compatibles)
14. [Solución de problemas](#solución-de-problemas)
15. [Referencias](#referencias)

---

## ¿Por qué IA local?

Cuando se trabaja con datos de clientes, resultados de escaneos, vulnerabilidades CVE, IPs internas o hallazgos de una auditoría, enviar esa información a un proveedor de IA en la nube puede ser un problema de **confidencialidad** y privacidad.

| | IA en la nube | IA local (este proyecto) |
|---|---|---|
| Privacidad | Los datos salen de la máquina | Nada sale del equipo; funciona aislado, sin salida a internet |
| Redes aisladas / air-gapped | No | Sí |
| Coste recurrente | API + consumo de tokens | Ninguno (modelos OpenSource) |
| Rendimiento | Depende del proveedor | Depende solo del hardware local (funciona incluso **sin GPU**, con modelos pequeños en CPU) |
| Capacidad analítica | Modelos grandes, más capaces en POC/exploit | Los modelos locales más ligeros o antiguos pueden tener menos capacidad analítica que los grandes modelos en la nube |
| Integración con el sistema | Variable | Agentes como Claude Code, OpenCode, Codex o Harness sí tienen integración alta con el sistema operativo (ejecutan comandos, leen/escriben ficheros, usan la red). Ollama por sí solo **no** la tiene: necesita uno de estos agentes como puente para poder "actuar" sobre el sistema |
| Compatibilidad | Alta | Los modelos pequeños y antiguos a menudo carecen de *tool calling* / *function calling*, imprescindible para combinarse con un agente |

Requiere hardware de altas prestaciones: CPU, GPU (si la hay) y memoria RAM — ver [Requisitos](#requisitos).

---

## Aviso legal y ético

Este proyecto se distribuye junto con un [descargo de responsabilidad](./DISCLAMER.md) y un [código de conducta](./CODIGODECONDUCTA.md) que **debes leer antes de usarlo**. En resumen:

- Uso **exclusivo** en sistemas propios o con autorización escrita explícita (pentest autorizado, red team con alcance definido, laboratorio propio).
- El usuario es el único responsable del cumplimiento legal en su jurisdicción.
- El autor no asume ninguna responsabilidad por el uso indebido de estas herramientas.
- Si vas a introducir datos sensibles de un cliente en un asistente de IA, usa siempre un modelo **local** (como el que instala este repositorio) en lugar de un servicio en la nube, y revisa las políticas de confidencialidad de tu contrato.

**El uso no autorizado de estas herramientas contra sistemas de terceros es ilegal** y puede constituir un delito conforme al Código Penal español, al RGPD, a la Directiva NIS y a normativas equivalentes en otros países (ver detalle completo en [`LICENSE`](./LICENSE)).

> La IA no sustituye todavía el criterio humano en una auditoría. El auditor sigue siendo quien rige el proceso y el único responsable de validar hallazgos, acciones y conclusiones.

---

## Requisitos

- Sistema operativo: **Kali Linux** (Debian) u otra distribución Linux/Debian.
- CPU/GPU con buenas prestaciones; funciona sin GPU con modelos pequeños, pero el rendimiento depende del hardware disponible.
- Memoria RAM: desde 8 GB (modelos de 7B) hasta 32 GB+ para los modelos más grandes — ver la tabla de [Modelos recomendados](#modelos-recomendados).
- Espacio en disco suficiente para el/los modelo(s) que vayas a descargar con Ollama.
- [Ollama](https://ollama.com/) instalado (lo instala `instalar.sh` si no lo tienes).
- Uno de los agentes soportados: Claude Code, OpenCode, Codex CLI o Harness.

---

## Quick start

```bash
git clone https://github.com/hackingyseguridad/ialocal.git
cd ialocal
chmod +x *.sh
sudo sh instalar.sh                     # instala Ollama, Claude Code, Codex CLI, OpenCode
ollama pull deepseek-r1:1.5b            # descarga un modelo pequeño para probar
ollama launch claude --model deepseek-r1:1.5b   # lánzalo integrado con tu agente
```

El resto de este documento explica cada paso, los modelos recomendados según tu hardware y el flujo de trabajo completo.

---

## Instalación

Clona el repositorio y da permisos de ejecución a los scripts:

```bash
git clone https://github.com/hackingyseguridad/ialocal.git
cd ialocal
chmod +x *.sh
```

### Instalación completa (`instalar.sh`)

Instala todo el stack: Ollama, ajustes de fecha/hora y actualización del sistema, Claude Code, Codex CLI, OpenCode.

```bash
sudo sh instalar.sh
```

### Modelos offline con Ollama (`ollama.sh`)

El script `ollama.sh` documenta cómo lanzar un modelo local **sin GPU**, usando solo CPU, integrado con distintos front-ends de agente:

```bash
# Ejemplo: lanzar deepseek-r1:1.5b con Ollama
ollama run deepseek-r1:1.5b

# Otros modelos offline, en local
ollama run gemma3:1b
ollama run hf.co/josephmayo/Qwen2.5-0.5B-Unfettered
ollama run llama3.2:1b
```

También es posible integrarlo en combinación con Claude Code como front-end, con OpenCode o con Codex, siguiendo el mismo patrón de comando.

---

## Arquitectura

El flujo combina Kali Linux, Ollama (sirviendo el modelo en local) y un agente intermedio (Claude Code, OpenCode, Codex o Harness) que traduce las respuestas del modelo en acciones reales sobre el sistema: lectura/escritura de ficheros, ejecución de comandos y uso de la red.

[![Diagrama de arquitectura: Kali Linux + Ollama + Agente + Modelo local](https://github.com/hackingyseguridad/ialocal/raw/main/arquitectura.png)](https://github.com/hackingyseguridad/ialocal/blob/main/arquitectura.png)

<img style="float:left" alt="Mini PC usado como servidor de IA local" src="https://github.com/hackingyseguridad/ialocal/blob/main/minipc.png">

---

## Modelos recomendados

**Tool calling** permite ejecutar de forma externa al modelo comandos en el sistema operativo sobre el que corre. Para usar un modelo local con un agente necesitas: **tool calling** (etiqueta `tools` en [ollama.com/library](https://ollama.com/library)), **contexto largo** (32k–64k tokens) y buena capacidad de seguir instrucciones agénticas (encadenar lectura/edición/ejecución sin romper el JSON).

Top de modelos para **Cyber, Pentesting, Hacking y análisis de vulnerabilidades**, sin GPU, con CPU y &lt;32 GB de RAM:

| Modelo | Peso | RAM mínima | Tool Calling | Comando | Agente recomendado |
|---|---|---|---|---|---|
| `deepseek-coder-v2:16b` | 10 GB | 16 GB | Sí | `ollama launch claude --model deepseek-coder-v2:16b` | Claude Code, OpenCode, Harness |
| `qwen3.8:27b` | — | — | — | `ollama launch opencode --model qwen3.8:27b` | OpenCode |
| Qwen2.5-Coder 7B | 5 GB | 8 GB | Parcial | `ollama launch claude --model qwen2.5-coder:7b` | Claude Code |
| Llama 3.1 8B | 5 GB | 8 GB | Sí | `ollama launch claude --model llama3.1:8b` | Claude Code |
| Qwen2.5-Coder 14B | 10 GB | 16 GB | Parcial | `ollama launch claude --model qwen2.5-coder:14b` | Claude Code |
| gpt-oss 20B | 14 GB | 24 GB | Sí | `codex --oss --local-provider ollama --model gpt-oss:20b` | Codex CLI |
| Qwen3 30B-A3B | 19 GB | 32 GB | Sí | `ollama launch claude --model qwen3:30b` | Claude Code |
| Qwen3-Coder 30B-A3B | 19 GB | 32 GB | Sí | `ollama launch claude --model qwen3-coder:30b` | Claude Code |
| Nemotron 3.5 Lightning 30B-A3B | 25 GB | 32 GB | Sí | `ollama launch claude --model nemotron-3.5-lightning:30b` | Claude Code |
| Qwen3.6 35B-A3B | 22 GB | 32 GB | Sí | `ollama launch claude --model qwen3.6:35b-a3b` | Claude Code |
| Qwen4 35B-A3B | 37 GB | 32 GB | Sí | `ollama launch claude --model qwen4:35b-a3b` | Claude Code |

**Modelos recomendados por compatibilidad avanzada:** `deepseek-coder-v2`, `hf.co/moophlo/Qwen3-Coder-30B-A3B-Instruct-GGUF` y `gpt-oss:20b` destacan por soportar *function calling* de forma más robusta, siendo mejores candidatos para combinarse con agentes en flujos de pentesting local.

Para pruebas rápidas sin agente, también sirven modelos muy ligeros vía `ollama run` (`gemma3:1b`, `llama3.2:1b`, `deepseek-r1:1.5b`), aunque no son aptos para flujos agénticos por su contexto y capacidad limitados.

---

## Adaptar un modelo para CPU (32 GB RAM)

```bash
ollama pull qwen3-coder:30b

# Crear el Modelfile con los ajustes de CPU
cat > Modelfile << 'EOF'
FROM qwen3-coder:30b
PARAMETER num_ctx 32768
PARAMETER num_thread 8
EOF
ollama create qwen3-coder-cpu -f Modelfile

ollama launch claude --model qwen3-coder-cpu
```

```bash
ollama pull qwen4:35b-a3b

# Crear el Modelfile con los ajustes de CPU
cat > Modelfile << 'EOF'
FROM qwen4:35b-a3b
PARAMETER draft_num_predict 0
PARAMETER num_ctx 16384
PARAMETER num_thread 8
EOF
ollama create qwen4-cpu -f Modelfile

ollama launch claude --model qwen4-cpu
```

---

## Flujo de trabajo típico

1. `sudo sh instalar.sh` (o `instalarollama.sh` si solo quieres Ollama).
2. Descargar el modelo elegido: `ollama pull deepseek-r1:1.5b` (u otro de la tabla de [Modelos recomendados](#modelos-recomendados)).
3. Lanzar el modelo integrado con tu CLI de agente preferida (`ollama launch opencode --model ...` o `ollama launch claude --model ...`).
4. Trabajar completamente offline: los prompts, resultados de escaneos y hallazgos no salen de tu máquina.
5. Documentar y reportar los hallazgos siguiendo las prácticas de divulgación responsable descritas en `DISCLAMER.md`.

---

## IA aplicada al pentesting: fases

> ***Inteligencia Artificial aplicada a la detección y explotación de vulnerabilidades en entornos de auditoría de seguridad autorizada, usando Claude Code, OpenCode u otros agentes de codificación compatibles.***

La IA actúa como un **asistente experto especializado** con alto nivel de conocimiento en programación y ciberseguridad:

- **Conocimiento de vulnerabilidades:** evalúa y describe CVEs, sugiere vectores de ataque y analiza código en busca de fallos de lógica que herramientas tradicionales ignoran.
- **Generación de scripts:** produce código de prueba en múltiples lenguajes (Bash, Python, C) para detección, POC y explotación de vulnerabilidades confirmadas.
- **Aceleración del proceso:** ayuda a ejecutar las pruebas de forma más rápida y eficiente, reduciendo el tiempo en tareas repetitivas o de análisis masivo de datos.

| Fase | Descripción | Herramientas / Scripts | Prompt sugerido |
|---|---|---|---|
| **1. Reconocimiento** (RECON / OSINT) | Recopilación de activos: IPs, FQDNs, rangos, URLs, puertos y URIs. La IA analiza y clasifica los datos proporcionados por el auditor, identificando superficies de ataque potenciales. | IA + OSINT | *"Clasifica la infraestructura y prioriza los vectores de ataque a partir de este listado de activos."* |
| **2. Escaneo** (SCAN) | Ejecución de herramientas de escaneo activo (nmap NSE, Nessus, Nikto, scripts personalizados). Los resultados se guardan en archivos estructurados (`.xml`, `.csv`, `.txt`) para su posterior análisis. | `redaudit.sh`, `webaudit.sh`, `fqdnaudit.sh` | — |
| **3. Clasificación y análisis IA** (VULN) | La IA analiza y clasifica las vulnerabilidades a partir de los ficheros de escaneo. Según el [modo de acceso a la IA](https://github.com/hackingyseguridad/IA/blob/main/INTRODUCCION.md#privacidad-de-los-datos-del-usuario-ia-modos): web o [consola/terminal](https://github.com/hackingyseguridad/IA/blob/main/CONSOLA.md), anexando el fichero (`resultado.xml`) al agente con la instrucción de [Prompt](https://github.com/hackingyseguridad/IA/blob/main/PROMPTS.md). | IA analiza `.xml/.csv/.txt` | *"Ordena en una tabla resumen ejecutivo los puertos/servicios con vulnerabilidades CVE críticas que tengan exploit conocido y sean explotables."* |
| **4. Prueba de Concepto** (POC) | Generación de scripts sencillos para verificar la existencia real de cada vulnerabilidad y descartar falsos positivos, sin causar daño en el sistema objetivo. | Scripts IA | *"Ordenados de más fácil a menos, genera la prueba de concepto (POC) en código simple: Bash Shell, Python o C."* |
| **5. Explotación** (EXPLOIT) | Desarrollo o adaptación de exploits para las vulnerabilidades confirmadas, priorizadas por facilidad de explotación. | Scripts IA | *"Código de los exploits disponibles, ordenados de mayor a menor facilidad de explotación."* |
| **6. Informe final** (REPORT) | Documentación de hallazgos, eliminación de huellas, redacción de recomendaciones de mitigación y generación del informe técnico y ejecutivo en PDF. | Informe PDF con IA | *"Redacta un informe técnico y resumen ejecutivo con recomendaciones de parcheo basadas en las notas de hallazgos proporcionadas."* |

---

## Scripts incluidos

| Script | Función |
|---|---|
| `instalar.sh` | Instalación completa del stack: Ollama, Claude Code, Codex CLI, OpenCode, ajustes del sistema. |
| `ollama.sh` | Lanza modelos locales (con o sin GPU) integrados con el front-end de agente elegido. |
| `redaudit.sh` | Escaneo de puertos y servicios de red. |
| `webaudit.sh` | Auditoría de aplicaciones web y APIs. |
| `fqdnaudit.sh` | Análisis a partir de un FQDN. |

---

## Configuración de agentes

| Agente | Fichero de instrucciones | Fichero de permisos |
|---|---|---|
| **OpenCode** | [`AGENTS.md`](./AGENTS.md) — se carga automáticamente al arrancar en este directorio; es la convención nativa y portable entre agentes | `opencode.json` — define qué comandos y ediciones se aplican sin preguntar |
| **Claude Code** | `CLAUDE.md` (OpenCode también lo lee por compatibilidad si existe) | Configuración propia de Claude Code |
| **Codex CLI / Harness** | No documentado en este repositorio todavía | — |

Ver la sección "Modo de permisos" de `AGENTS.md` para el detalle de las reglas.

---

## Modelos de IA compatibles

La metodología es agnóstica al modelo y al agente de codificación. Puede utilizarse con:

- **Agentes de codificación:** OpenCode, Claude Code, y otros compatibles con `AGENTS.md`
- **Modelos en la nube:** Claude (Anthropic), Gemini (Google), GPT-4 (OpenAI), Grok (xAI)
- **Modelos locales (privacidad total):** Llama, Mistral, DeepSeek, Qwen — ejecutados en local vía Ollama u otras interfaces

---

## Solución de problemas

- **El modelo no responde a comandos / no ejecuta nada:** comprueba que el modelo tiene la etiqueta `tools` en [ollama.com/library](https://ollama.com/library) — sin *tool calling* el agente no puede actuar sobre el sistema.
- **Se queda sin memoria o va muy lento:** baja a un modelo más pequeño de la tabla de [Modelos recomendados](#modelos-recomendados) o reduce `num_ctx`/`num_thread` en el `Modelfile` como en [Adaptar un modelo para CPU](#adaptar-un-modelo-para-cpu-32-gb-ram).
- **El agente "rompe" el JSON o pierde el hilo de las instrucciones:** usa un modelo con contexto largo (32k–64k tokens) y buena capacidad agéntica; los modelos marcados como "Parcial" en tool calling son los más propensos a esto.
- **Ollama no encuentra el modelo:** asegúrate de haberlo descargado antes con `ollama pull <modelo>`.

---

## Referencias

| Recurso | Enlace |
|---|---|
| Anthropic knowledge-work-plugins | <https://github.com/anthropics/knowledge-work-plugins> |
| Claude Security (beta pública) | <https://claude.com/product/claude-security#public-beta> |
| DeepSeek API Key | <https://platform.deepseek.com/api_keys> |
| Codex DeepSeek | <https://api-docs.deepseek.com/quick_start/agent_integrations/codex/> |
| DeepSeek Code Harness | <https://github.com/deepseek-ai/deepseek-harness> |
| DeepSeek-Coder (repositorio) | <https://github.com/deepseek-ai/DeepSeek-Coder/> |
| Gemini-Cli en Kali Linux | <https://www.kali.org/tools/gemini-cli/> |
| Integración Ollama + Claude Code | <https://docs.ollama.com/integrations/claude-code#recommended-models> |
| KIMI K3 | <https://www.kimi.com/es-419/help/kimi-code/cli-getting-started/> |
| Offensive-Claude | <https://github.com/hypnguyen1209/offensive-claude> |
| Ollama | <https://ollama.com/> |
| Codex Cli GPT de OpenIA | <https://github.com/openai/codex/> |
| OpenAI Codex CLI (documentación oficial) | <https://developers.openai.com/codex/cli> |
| OpenCode | <https://opencode.ai/> |
| QWEN Code | <https://qwen.ai/qwencode> |
| Qwen3.8-27B | <https://huggingface.co/Qwen/Qwen3.8-27B> |
| Qwen4 35B-A3B | <https://huggingface.co/Qwen/Qwen4-35B-A3B> |
| cabalbl4/qwen4-35b-a3b:q4_K_M-mtp | <https://ollama.com/cabalbl4/qwen4-35b-a3b:q4_K_M-mtp> |
| Repositorio OpenAI Codex (Apache-2.0, Rust) | <https://github.com/openai/codex> |
| Kali Linux | <https://kali.org/get-kali/> |
| Enlace adicional | <http://goo.gl/ID8XBX> |

---

<p align="center">
  <img src="https://github.com/hackingyseguridad/ialocal/blob/main/opencode.png" alt="Captura: DeepSeek 1.5b corriendo con OpenCode">
</p>

<p align="center">
  <img src="https://github.com/hackingyseguridad/ialocal/blob/main/qwen2.png" alt="Captura: Qwen2.5 en ejecución local">
</p>

<p align="center">
  <img src="https://github.com/hackingyseguridad/ialocal/blob/main/qwen4.png" alt="Captura: Qwen4 35B-A3B abliterado en ejecución local">
</p>

<p align="center">
  <img src="https://github.com/hackingyseguridad/ialocal/blob/main/autor.png" alt="@antonio_taboada">
</p>

<p align="center">
  <a href="http://www.hackingyseguridad.com/">http://www.hackingyseguridad.com/</a>
</p>
