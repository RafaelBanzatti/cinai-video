#!/usr/bin/env bash
set -u
mkdir -p /workspace/{models,input,output,workflows}

# SSH (usa a chave pública cadastrada na sua conta RunPod)
if [ -n "${PUBLIC_KEY:-}" ]; then
  mkdir -p ~/.ssh && echo "$PUBLIC_KEY" >> ~/.ssh/authorized_keys && chmod 700 ~/.ssh && chmod 600 ~/.ssh/authorized_keys
  ssh-keygen -A >/dev/null 2>&1; mkdir -p /run/sshd; /usr/sbin/sshd
fi

# Workflows aparecem direto no menu Workflows do ComfyUI
mkdir -p /workspace/user/default/workflows
cp -n /opt/workflows/*.json /workspace/user/default/workflows/ 2>/dev/null || true

# Imagens "suba sua imagem aqui" usadas como padrão nos workflows
cp -n /opt/input/*.png /workspace/input/ 2>/dev/null || true

# Modelos da troca de voz (Seed-VC) e do RIFE ficam no volume (não baixam de novo)
mkdir -p /workspace/models/seedvc /workspace/models/rife
rm -rf /opt/ComfyUI/models/seedvc /opt/ComfyUI/custom_nodes/ComfyUI-Frame-Interpolation/ckpts/rife
mkdir -p /opt/ComfyUI/custom_nodes/ComfyUI-Frame-Interpolation/ckpts
ln -sfn /workspace/models/seedvc /opt/ComfyUI/models/seedvc
ln -sfn /workspace/models/rife /opt/ComfyUI/custom_nodes/ComfyUI-Frame-Interpolation/ckpts/rife

# Downloads em segundo plano (acompanhe em /workspace/download.log)
nohup /opt/scripts/download_models.sh > /workspace/download.log 2>&1 &

# JupyterLab na porta 8888. Token = JUPYTER_PASSWORD; se não definir, gera um aleatório
JTOKEN="${JUPYTER_PASSWORD:-$(python -c 'import secrets;print(secrets.token_hex(16))')}"
echo "$JTOKEN" > /workspace/jupyter_token.txt
nohup jupyter lab --ip=0.0.0.0 --port=8888 --no-browser --allow-root \
  --ServerApp.root_dir=/workspace --ServerApp.token="$JTOKEN" \
  --ServerApp.allow_origin='*' > /workspace/jupyter.log 2>&1 &

# ComfyUI na porta 8188
cd /opt/ComfyUI
exec python main.py --listen 0.0.0.0 --port 8188 \
  --input-directory /workspace/input \
  --output-directory /workspace/output \
  --user-directory /workspace/user \
  ${COMFY_ARGS:---enable-cors-header}
