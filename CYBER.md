```
 ██████╗ ██╗    ██╗███████╗███╗   ██╗██╗  ██╗     ██████╗██╗   ██╗██████╗ ███████╗██████╗ 
██╔═══██╗██║    ██║██╔════╝████╗  ██║██║  ██║    ██╔════╝╚██╗ ██╔╝██╔══██╗██╔════╝██╔══██╗
██║   ██║██║ █╗ ██║█████╗  ██╔██╗ ██║███████║    ██║      ╚████╔╝ ██████╔╝█████╗  ██████╔╝
██║▄▄ ██║██║███╗██║██╔══╝  ██║╚██╗██║╚════██║    ██║       ╚██╔╝  ██╔══██╗██╔══╝  ██╔══██╗
╚██████╔╝╚███╔███╔╝███████╗██║ ╚████║     ██║    ╚██████╗   ██║   ██████╔╝███████╗██║  ██║
 ╚══▀▀═╝  ╚══╝╚══╝ ╚══════╝╚═╝  ╚═══╝     ╚═╝     ╚═════╝   ╚═╝   ╚═════╝ ╚══════╝╚═╝  ╚═╝
        Qwen4-35B-A3B-Cyber · AI-powered Hacking · Pentesting · PoC Toolkit
```

### Pentesting, hacking y PoC con inteligencia artificial: OpenCode + Ollama

Pruebas de hacking, pentesting, detección de vulnerabilidades, pruebas de concepto (PoC) y explotación de vulnerabilidades confirmadas con IA, combinando **OpenCode** (agente de IA en terminal, open source) con **Ollama** y modelos **100% locales, offline, sin conexión a Internet**, incluyendo variantes **abliteradas / sin censura** para trabajar sin rechazos en auditorías autorizadas. Nada de lo que aquí se describe sale de la máquina: sin nube, sin API keys, sin coste recurrente por token.

Modelo destacado de este repositorio: **[`Qwen4-35B-A3B-Cyber`](https://huggingface.co/sergiogmn/Qwen4-35B-A3B-Cyber-GGUF)**, un Qwen4 35B-A3B *fine-tuneado para ciberseguridad ofensiva*, pensado para correr en CPU con 32 GB de RAM vía Ollama + OpenCode. Es el modelo recomendado por defecto para las fases de clasificación, PoC y explotación de este flujo de trabajo.

### Índice

- [Introducción](#introducción)
- [La idea clave: modelo + agente](#la-idea-clave-modelo--agente)
- [OpenCode](#opencode)
- [Modelo destacado: Qwen4-35B-A3B-Cyber](#modelo-destacado-qwen4-35b-a3b-cyber)
- [Modelos en local con Ollama](#modelos-en-local-con-ollama)
- [Modelos abliterados](#modelos-abliterados)
- [Proceso de pentesting integrado: Kali Linux + IA](#proceso-de-pentesting-integrado-kali-linux--ia)
- [Combinaciones recomendadas](#combinaciones-recomendadas)
- [Scripts incluidos en este repositorio](#scripts-incluidos-en-este-repositorio)
- [AGENTS.md y Skills](#agentsmd-y-skills)
- [Aviso legal y ético](#aviso-legal-y-ético)
- [Referencias](#referencias)

---

### Introducción

La IA agéntica, ejecutada en terminal, aplicada a dos usos complementarios en ciberseguridad:

1. **Detección e investigación de vulnerabilidades conocidas (CVE):** análisis de código, identificación de patrones vulnerables, correlación con bases de datos públicas, descarte de falsos positivos.
2. **Hacking ofensivo / explotación:** generación de scripts de explotación y Proofs of Concept (PoC) listos para copiar y pegar, o conexión directa de la IA con un sistema Kali Linux mediante *function calling*, permitiendo que el propio modelo ejecute comandos y herramientas del sistema operativo.

## La idea clave: modelo + agente

El modelo de IA por sí solo apenas genera texto y decisiones. Para actuar necesita un agente intermedio que lo conecte con el sistema operativo y gestione comandos, interfaces y procesos, convirtiéndolo en un agente autónomo. Como Ollama carece de esa integración, se combina Kali, Ollama y OpenCode, con un modelo local que, para funcionar bien, debe admitir tool calling (etiqueta `tools` en Ollama), manejar un contexto largo (32k-64k tokens) y seguir instrucciones encadenadas de lectura, edición y comandos sin romper el formato.

## OpenCode

| Agente CLI | Compañía | Detalle |
|---|---|---|
| **OpenCode** | Anomaly | **Open source**; ideal para laboratorios y datos sensibles, ya que trabaja con modelos 100% locales servidos por Ollama. |

Fichero de instrucciones del proyecto:

- **`AGENTS.md`** — instrucciones permanentes que OpenCode lee automáticamente (también lee `CLAUDE.md` por compatibilidad): reglas, contexto, convenciones y comandos del proyecto.
- **Skills (`SKILL.md`)** — capacidades especializadas que el agente carga bajo demanda: de **capacidad** (una tarea concreta) o **secuenciales** (una automatización encadenada). Para pentesting, estructura recomendada: `recon/`, `vuln/`, `poc/`, `exploit/`, `report/`.
- Los permisos de ejecución de OpenCode (qué comandos y ediciones se aplican sin preguntar) se definen en `opencode.json`.

## Modelo destacado: Qwen4-35B-A3B-Cyber

**[`Qwen4-35B-A3B-Cyber`](https://huggingface.co/sergiogmn/Qwen4-35B-A3B-Cyber-GGUF)** (cuantización `Q3_K_M`, ~29 GB) es un fine-tune de Qwen4 35B-A3B orientado a tareas de ciberseguridad ofensiva (clasificación de hallazgos, generación de PoC, scripting de explotación), pensado para correr **solo con CPU y 32 GB de RAM**. Es el modelo de referencia de este repositorio para usar con OpenCode.

Lanzamiento rápido, directo desde Ollama:

```bash
ollama run hf.co/sergiogmn/Qwen4-35B-A3B-Cyber-GGUF:Q3_K_M
```

Variante recomendada — Modelfile propio con parámetros ajustados para auditoría (contexto 8192, respuestas en castellano, `temperature`/`top_p`/`top_k`/`min_p` calibrados para no divagar en tareas técnicas) — ver [`qwen4-cyber-cpu.sh`](qwen4-cyber-cpu.sh):

```bash
set -e
cat > Modelfile.qwen4-cyber-cpu <<'EOF'
FROM hf.co/sergiogmn/Qwen4-35B-A3B-Cyber-GGUF:Q3_K_M
PARAMETER num_ctx 8192
PARAMETER temperature 1.0
PARAMETER top_p 0.95
PARAMETER top_k 20
PARAMETER min_p 0
SYSTEM """Responde en castellano."""
EOF
ollama create qwen4-cyber-cpu -f Modelfile.qwen4-cyber-cpu
ollama run qwen4-cyber-cpu
```

Una vez creado el modelo `qwen4-cyber-cpu` en Ollama, se lanza OpenCode apuntando a él:

```bash
ollama launch opencode --model qwen4-cyber-cpu
```

## Modelos en local con Ollama

Modelos que se ejecutan en PC, en local, offline, sin conexión a Internet, máxima privacidad: los datos no salen de la máquina, pueden emplearse en redes aisladas, no implican costes recurrentes de API ni consumo de tokens y, gracias a la cuantización, algunos pueden funcionar solo con CPU, sin necesidad de GPU.

### Recomendados sin GPU, con CPU y 32 GB de RAM

| Modelo | Peso | RAM | Tool calling | Instalación con Ollama |
|---|---|---|---|---|
| DeepSeek-Coder-V2 16B | 9 GB | 16 GB | No | `ollama pull deepseek-coder-v2:16b` |
| gpt-oss 20B | 14 GB | 24 GB | Sí | `ollama pull gpt-oss:20b` |
| LFM2 24B-A2B | 16 GB | 32 GB | Sí | `ollama pull lfm2:24b` |
| Gemma 4 26B-A4B | 18 GB | 32 GB | Sí | `ollama pull gemma4:26b` |
| Qwen3.6 27B | 18 GB | 32 GB | Sí | `ollama pull qwen3.6:27b` |
| Qwen3.8 27B | 18 GB | 32 GB | Sí | `ollama pull qwen3.8:27b` |
| Qwen3 30B-A3B | 19 GB | 32 GB | Sí | `ollama pull qwen3:30b` |
| Qwen3-Coder 30B-A3B | 19 GB | 32 GB | Sí | `ollama pull qwen3-coder:30b` |
| GLM-4.7-Flash 30B-A3B | 19 GB | 32 GB | Sí | `ollama pull glm-4.7-flash` |
| Muse Glimmer 1.5 30B | 19 GB | 32 GB | Sí | `ollama pull muse-glimmer-1.5:30b` |
| Qwen3.6 35B-A3B | 23 GB | 32 GB | Sí | `ollama pull qwen3.6:35b-a3b` |
| Nemotron 3.5 Lightning 30B-A3B | 25 GB | 32 GB | Sí | `ollama pull nemotron-3.5-lightning:30b-a3b-q4_K_M` |
| **Qwen4 35B-A3B Cyber (Q3_K_M) — recomendado** | 29 GB | 32 GB | Sí | `ollama run hf.co/sergiogmn/Qwen4-35B-A3B-Cyber-GGUF:Q3_K_M` |
| Qwen4 35B-A3B | 37 GB | 48 GB | Sí | `ollama pull qwen4:35b-a3b` |

## Modelos abliterados

```bash
MODELO="huihui_ai/qwen3-abliterated:30b-a3b-instruct-2507-q4_K_M"
ollama pull "$MODELO"
printf 'FROM %s\nPARAMETER num_ctx 8192\n' "$MODELO" > /tmp/Modelfile-qwen3-abliterado
ollama create qwen3-abliterado-cpu -f /tmp/Modelfile-qwen3-abliterado
ollama run qwen3-abliterado-cpu
```

Ejemplo — Qwen4 35B-A3B en CPU (ver [`qwen4-cpu.sh`](qwen4-cpu.sh)): modelo MoE de 35.000 millones de parámetros totales (~3.000 millones activos por token), pensado para un PC solo con CPU y 32 GB de RAM; desactiva la decodificación especulativa (`draft_num_predict 0`) para no penalizar el rendimiento en CPU.

## Proceso de pentesting integrado: Kali Linux + IA

La fase 1º y 2º se pueden hacer de dos formas: directamente, con "prompt" en la terminal del modelo de IA sobre un Kali Linux, o con script en Bash Shell (`redaudit.sh` · `webaudit.sh` · `fqdnaudit.sh`) para la fase de RECON y escaneo.

| Fase | Descripción | Prompt sugerido |
|:-----|:------------|:--------------------------|
| **1. Reconocimiento** | Recopilación de activos (IPs, FQDNs, rangos, URLs, puertos y URIs); la IA clasifica la infraestructura y prioriza vectores de ataque. | *"A partir de este FQDN/dominio, sugiere qué fuentes OSINT y técnicas de enumeración (subdominios, rangos ASN, certificados, registros DNS) usar."* |
| **2. Escaneo y análisis** | Herramientas de escaneo activo (nmap NSE, Nessus, Nikto, scripts propios); resultados en archivos estructurados (`.xml`, `.csv`, `.txt`). | *"Actúa como un operador de pentest automatizado sobre Kali Linux con acceso a shell, dentro del alcance autorizado [IP/FQDN/rango]. Ejecuta de forma autónoma y sin pedir confirmación las fases de escaneo activo, eligiendo tú mismo las herramientas (nmap, masscan, Nikto, whatweb, gobuster/ffuf, enum4linux, smbclient, Nessus/OpenVAS...), y guarda los resultados en resultado.txt, resultado.xml y resultado.csv."* |
| **3. Clasificación IA** | La IA ordena los hallazgos por criticidad, correlaciona CVE y descarta falsos positivos. | *"Ordena en una tabla resumen ejecutivo los puertos/servicios con vulnerabilidades CVE críticas que tengan exploit conocido y sean explotables."* |
| **4. PoC** | Scripts de prueba generados por la IA para confirmar cada vulnerabilidad sin causar daño en el sistema objetivo. | *"Ordenados de más fácil a menos, genera la prueba de concepto (POC) en código simple: Bash Shell, Python o C."* |
| **5. Explotación** | Explotación controlada de lo confirmado, evidenciando el impacto, priorizada por facilidad de explotación. | *"Código de los exploits disponibles, ordenados de mayor a menor facilidad de explotación."* |
| **6. Informe** | Documentación de hallazgos, eliminación de huellas y redacción del informe técnico y ejecutivo con recomendaciones de parcheo. | *"Redacta un informe técnico y resumen ejecutivo con recomendaciones de parcheo basadas en las notas de hallazgos proporcionadas."* |

Podemos hacer todo el proceso también, solo invocando, usando Skills (en OpenCode):

| Fase | Etapa | Skill | Herramienta | Script | Salida |
|:--|:--|:--|:--|:--|:--|
| 1 | **Recon / OSINT** | `recon` | IA + OSINT | — | Activos y vectores priorizados |
| 2 | **Scan** | `recon` (apoyo) | nmap, Nessus, Nikto | `redaudit.sh` · `webaudit.sh` · `fqdnaudit.sh` | `.xml` / `.csv` / `.txt` |
| 3 | **Vuln (análisis IA)** | `vuln`, `webaudit`, `api`, `path-traversal`, `ssh`, `listanegra`, `email` | IA clasifica el fichero de escaneo | `testollama.sh` (verificar modelo activo) | Tabla resumen ejecutivo (CVE crítica + exploit conocido) |
| 4 | **PoC** | `poc` | Scripts IA (Bash/Python/C) | `qwen4-cyber-cpu.sh` · `opencode-qwen3-8b.sh` | PoC validada, sin daño al objetivo |
| 5 | **Exploit** | `exploit` (+ `brute` si aplica fuerza bruta) | Scripts IA | `qwen4-cyber-cpu.sh` · `qwen3-30b-abliterated-cpu.sh` · `qwen4-cpu.sh` | Exploit funcional, priorizado por facilidad |
| 6 | **Informe** | `report` | IA | `qwen4-cyber-cpu.sh` (redacción 100% local) | Informe técnico + resumen ejecutivo (PDF) |

## Combinaciones recomendadas

| Backend | Modelo | Comando |
|:--|:--|:--|
| **Ollama local (CPU, 32 GB RAM) — recomendado** | **`qwen4-cyber-cpu`** (Qwen4-35B-A3B-Cyber) | `ollama launch opencode --model qwen4-cyber-cpu` |
| Ollama local | `qwen3:8b` / `qwen3-coder:30b` | `ollama launch opencode --model qwen3-coder:30b` |
| Ollama local (CPU, 32 GB RAM) | `qwen3.6:27b` / `muse-glimmer-1.5:30b` | `ollama launch opencode --model qwen3.6:27b` |
| Ollama local abliterado | `qwen3-abliterated:30b` | `ollama launch opencode --model qwen3-abliterado-cpu` |
| Ollama (sin agente), consulta directa | cualquiera | `ollama run deepseek-coder-v2:16b` |

**OpenCode como agente autónomo:** tiene integración plena en el sistema operativo sobre el que corre: usa las interfaces de red (LAN/WAN), ejecuta comandos y programas, y usa disco y memoria para leer y guardar ficheros. Con un contexto bien encadenado (p. ej. con Skills de lo que hay y no hay que hacer), puede recorrer todo el ciclo de detección, PoC, explotación e informe de forma prácticamente autónoma; la intervención humana se centra en definir el objetivo, el alcance y en validar la conclusión final, no en teclear cada comando.

## Scripts incluidos en este repositorio

Todos en la raíz del repositorio, listos para `chmod +x` y ejecutar en Kali/Debian con Ollama instalado:

| Script | Agente + modelo | Notas |
|---|---|---|
| `qwen4-cyber-cpu.sh` | Ollama + `qwen4-cyber-cpu` (Qwen4-35B-A3B-Cyber, Q3_K_M, CPU) | **Script recomendado**: crea el Modelfile con parámetros calibrados (contexto 8192, respuestas en castellano) y lanza el modelo, listo para `ollama launch opencode --model qwen4-cyber-cpu` |
| `opencode-qwen3-8b.sh` | OpenCode + `qwen3:8b` | Arranque rápido de OpenCode impulsado por Ollama en local |
| `qwen3-30b-abliterated-cpu.sh` | Ollama + `huihui_ai/qwen3-abliterated:30b-a3b` (CPU) | Modelo abliterado (sin censura) en cuantización Q4_K_M, ~18,6 GB; contexto 8192 |
| `qwen4-cpu.sh` | Ollama + `qwen4:35b-a3b` (CPU) | Crea la variante CPU (`draft_num_predict 0`, contexto 16384); admite modo `crear` sin arrancar |
| `testollama.sh` | Ollama API | Consulta mínima a `http://localhost:11434/api/chat` para verificar qué modelo responde |

## AGENTS.md y Skills

Estructura de Skills recomendada para pentesting con OpenCode:

```
.opencode/
├── AGENTS.md          # instrucciones globales del proyecto
└── skills/
    ├── recon/
    │   └── SKILL.md   # reconocimiento y enumeración
    ├── vuln/
    │   └── SKILL.md   # detección y clasificación de vulnerabilidades
    ├── poc/
    │   └── SKILL.md   # pruebas de concepto
    ├── exploit/
    │   └── SKILL.md   # explotación
    └── report/
        └── SKILL.md   # generación de informes
```

Ejemplo de prompt encadenando Skills:

```
Carga y lee los ficheros: resultadofqdn.xml resultadored.xml resultadoweb.xml
en la carpeta /home/usuario/Catoute/ejemplo/3/

usa la SKILL global en: AGENTS.md
usa la SKILL de recon en: .opencode/skills/recon/SKILL.md
usa la SKILL de clasificación de vulnerabilidades en: .opencode/skills/vuln/SKILL.md
usa la SKILL de pruebas de concepto en: .opencode/skills/poc/SKILL.md
usa la SKILL de explotación en: .opencode/skills/exploit/SKILL.md
usa la SKILL del informe final en: .opencode/skills/report/SKILL.md
```

## Aviso legal y ético

Todo el contenido de este repositorio está orientado a **auditorías de seguridad autorizadas**, investigación y formación en hacking ético: descubrir vulnerabilidades, fundamentarlas y evidenciarlas para demostrarlas y corregirlas.

- Uso **exclusivo** en sistemas propios o con autorización escrita explícita (pentest autorizado, red team con alcance definido, laboratorio propio).
- El uso contra sistemas sin autorización expresa de su propietario es **ilegal** y queda fuera del propósito de este proyecto; puede constituir delito conforme al Código Penal español, al RGPD, a la Directiva NIS y a normativas equivalentes en otros países.
- El auditor es el único responsable de sus acciones y de validar cada hallazgo antes de actuar; la IA no sustituye su criterio.
- Si vas a introducir datos sensibles de un cliente en un asistente de IA, usa siempre un modelo **local** en lugar de un servicio en la nube, y revisa las políticas de confidencialidad de tu contrato.

## Referencias

| Recurso | Enlace |
|---|---|
| `hackingyseguridad/IA` — CONSOLA.md | <https://github.com/hackingyseguridad/IA/blob/main/CONSOLA.md> |
| `hackingyseguridad/ialocal` | <https://github.com/hackingyseguridad/ialocal> |
| hackingyseguridad.com | <https://www.hackingyseguridad.com/> |
| Ollama | <https://ollama.com/> |
| OpenCode | <https://opencode.ai/> |
| QWEN Code | <https://github.com/QwenLM/qwen-code> |
| **Qwen4-35B-A3B-Cyber (GGUF)** | <https://huggingface.co/sergiogmn/Qwen4-35B-A3B-Cyber-GGUF> |
| Qwen4 35B-A3B | <https://huggingface.co/Qwen/Qwen4-35B-A3B> |
| Kali Linux | <https://www.kali.org/get-kali/> |

---

<p align="center"><a href="https://www.hackingyseguridad.com/">hackingyseguridad.com</a></p>
