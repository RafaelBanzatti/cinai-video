# 🎬 CinAI Studios · Template de VÍDEO

ComfyUI + **MiniMax H3** para RunPod. Anima as imagens do filme (início e fim de cada take) com movimento, som ambiente e **fala em português**, e finaliza os vídeos (suavizar, aumentar a resolução, voz igual).

## O que vem pronto
- 10 workflows no menu **Workflows** do ComfyUI (de `00_COMECE_AQUI` a `09_PRONTO_checklist_do_filme`)
- Download automático no primeiro boot:
  - MiniMax H3 (início/fim e referência), text encoder, VAEs e LoRAs turbo (Comfy-Org / lightx2v)
  - Real-ESRGAN
  - 8 LoRAs de vídeo do curso (huggingface.co/rbanzatti/cinai-studios → `video/loras/`)
  - SeedVR2 só com `DOWNLOAD_QUALIDADE_MAX=1`
- Nós extras: RIFE (suavizar) e Seed-VC (troca de voz), com os modelos guardados no volume
- JupyterLab para subir imagens e baixar os vídeos

## Configurar o template no RunPod
| Campo | Valor |
|---|---|
| Container image | `rafaelbanzatti/cinai-video:latest` |
| Container disk | 30 GB |
| Volume disk | **120 GB** em `/workspace` |
| HTTP ports | `8188` (ComfyUI), `8888` (JupyterLab) |
| TCP ports | `22` (SSH, opcional) |

**Variáveis de ambiente**
| Nome | Para que serve |
|---|---|
| `JUPYTER_PASSWORD` | senha do Jupyter |
| `DOWNLOAD_QUALIDADE_MAX` | `1` = baixa o SeedVR2 (workflow 07) |
| `EXTRA_LORAS` | opcional: links de LoRAs extras, separados por espaço |
| `CIVITAI_TOKEN` | opcional: só se usar LoRAs do Civitai em `EXTRA_LORAS` |
| `COMFY_ARGS` | opcional (padrão `--enable-cors-header`) |

**GPU:** RTX 5090 (recomendada) ou RTX 4090. Esta imagem usa **CUDA 13**: no deploy, em *Additional filters → CUDA Version*, marque **13.0**.
Acompanhe o download em `/workspace/download.log` até aparecer `=== DOWNLOADS FINALIZADOS ===`.

## Build da imagem (GitHub Actions)
1. Suba este repositório no GitHub (a pasta `.github` precisa ir junto, ou crie o `docker.yml` na mão).
2. Em *Settings → Secrets and variables → Actions*, crie `DOCKERHUB_USERNAME` e `DOCKERHUB_TOKEN`.
3. Cada push na `main` gera `rafaelbanzatti/cinai-video:latest`.

## Licenças
MiniMax H3 Community License: o uso comercial fora do território permitido (EUA, União Europeia, Reino Unido e Coreia do Sul) exige licença comercial. As LoRAs seguem as licenças de cada autor (créditos em huggingface.co/rbanzatti/cinai-studios). Seed-VC: GPL-3.0; use só vozes que você tem direito de usar.
