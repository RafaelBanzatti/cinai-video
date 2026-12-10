#!/usr/bin/env bash
# CinAI Studios · Template de VÍDEO
# Baixa o MiniMax H3 e as LoRAs do curso para /workspace/models. Arquivos que já existem são pulados.
set -u
M=/workspace/models
mkdir -p $M/{diffusion_models,text_encoders,vae,loras/qualidade,loras/camera,loras/estilo,upscale_models}

dl() {  # dl <url> <pasta> [nome_do_arquivo]
  local url="$1" dir="$2" name="${3:-}"
  [ -z "$name" ] && name="$(basename "${url%%\?*}")"
  if [ -s "$dir/$name" ] && [ ! -f "$dir/$name.aria2" ]; then
    echo "[ok] $name já existe"; return
  fi
  echo "[baixando] $name"
  aria2c -x16 -s16 -k1M --continue=true --console-log-level=warn --summary-interval=30 \
         -d "$dir" -o "$name" "$url" \
    && echo "[ok] $name" || echo "[ERRO] falhou: $name"
}

H3=https://huggingface.co/Comfy-Org/MiniMax-H3/resolve/main

# --- MiniMax H3: text encoder + VAEs de vídeo e áudio ---
dl "$H3/text_encoders/qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors"  $M/text_encoders
dl "$H3/vae/minimax_h3_video_vae_int8_convrot.safetensors"           $M/vae
dl "$H3/vae/minimax_h3_audio_vae_fp32.safetensors"                   $M/vae

# --- Início e fim / imagem / texto → vídeo (FL2VA) + turbo 8 passos (workflows 01, 02, 03) ---
dl "$H3/diffusion_models/minimax_h3_fl2va_pruned_int8_convrot.safetensors" $M/diffusion_models
dl "https://huggingface.co/lightx2v/Minimax-h3-Turbo/resolve/main/minimax_h3_fl2v_turbo_8step_v1.0_comfyui_bf16.safetensors" $M/loras

# --- Personagem em cena nova (REF2VA) + turbo 4 passos (workflow 04) ---
dl "$H3/diffusion_models/minimax_h3_ref2va_pruned_int8_convrot.safetensors" $M/diffusion_models
dl "$H3/loras/minimax_h3_ref2v_turbo_4step_v0.1_comfyui_bf16.safetensors"   $M/loras

# --- Qualidade rápida: Real-ESRGAN (workflow 06) ---
dl "https://huggingface.co/Comfy-Org/Real-ESRGAN_repackaged/resolve/main/RealESRGAN_x4plus.safetensors" $M/upscale_models

# --- Qualidade máxima: SeedVR2 (workflow 07). Só com DOWNLOAD_QUALIDADE_MAX=1 no template ---
if [ "${DOWNLOAD_QUALIDADE_MAX:-0}" = "1" ]; then
  dl "https://huggingface.co/Comfy-Org/SeedVR2/resolve/main/diffusion_models/seedvr2_3b_int8_convrot.safetensors" $M/diffusion_models
  dl "https://huggingface.co/Comfy-Org/SeedVR2/resolve/main/vae/seedvr2_ema_vae_fp16.safetensors" $M/vae
fi

# --- LoRAs de vídeo do curso (rbanzatti/cinai-studios) ---
CINAI=https://huggingface.co/rbanzatti/cinai-studios/resolve/main/video/loras
dl "$CINAI/qualidade/h3-realism-people-t2v-i2v-r2v.safetensors"   $M/loras/qualidade
dl "$CINAI/qualidade/H3-Licon-VBVR-I2V.safetensors"                $M/loras/qualidade
dl "$CINAI/camera/oculos_h3_v1.safetensors"                        $M/loras/camera
dl "$CINAI/camera/friends-pov-h3_h3-v1.safetensors"                $M/loras/camera
dl "$CINAI/camera/MMH3-MPOV.safetensors"                           $M/loras/camera
dl "$CINAI/estilo/cinemagrade_style_h3_ep50.safetensors"           $M/loras/estilo
dl "$CINAI/estilo/h3_cinematic_v2.safetensors"                     $M/loras/estilo
dl "$CINAI/estilo/GOLDENBOY_H3_V3-step00004500.safetensors"        $M/loras/estilo
dl "$CINAI/estilo/ObsidianNightmare-LucidTrauma-H3.safetensors"    $M/loras/estilo

# --- LoRAs extras: EXTRA_LORAS="url1 url2 ..." (Hugging Face ou Civitai) ---
mkdir -p $M/loras/.baixados
for u in ${EXTRA_LORAS:-}; do
  if [[ "$u" == *civitai.* ]]; then
    mark="$M/loras/.baixados/$(echo -n "$u" | md5sum | cut -c1-16)"
    [ -f "$mark" ] && { echo "[ok] LoRA Civitai já baixada: $u"; continue; }
    url="$u"
    if [ -n "${CIVITAI_TOKEN:-}" ]; then
      [[ "$url" == *\?* ]] && url="$url&token=$CIVITAI_TOKEN" || url="$url?token=$CIVITAI_TOKEN"
    fi
    echo "[baixando] LoRA Civitai: $u"
    aria2c -x16 -s16 -k1M --console-log-level=warn --content-disposition-default-utf8=true \
           --auto-file-renaming=false --allow-overwrite=true -d $M/loras "$url" \
      && touch "$mark" && echo "[ok] $u" || echo "[ERRO] falhou: $u (a LoRA pode exigir CIVITAI_TOKEN)"
  else
    dl "$u" $M/loras
  fi
done

echo "=== DOWNLOADS FINALIZADOS === (no ComfyUI, aperte R para atualizar a lista de modelos)"
