#!/usr/bin/env bash
# Sobe o sshd e entrega o controle ao `vllm serve` com os argumentos recebidos.
#
# O sshd sobe ANTES e independe do vLLM: se o servidor morrer, ainda da para
# entrar e diagnosticar em vez de perder o pod (e os ~306 GiB ja carregados na
# VRAM) so para ler um traceback.
set -uo pipefail

# A RunPod injeta as chaves autorizadas na env PUBLIC_KEY.
if [ -n "${PUBLIC_KEY:-}" ]; then
  mkdir -p /root/.ssh && chmod 700 /root/.ssh
  printf '%s\n' "$PUBLIC_KEY" > /root/.ssh/authorized_keys
  chmod 600 /root/.ssh/authorized_keys
  echo "[entrypoint] authorized_keys: $(wc -l < /root/.ssh/authorized_keys) chave(s)"
else
  echo "[entrypoint] AVISO: PUBLIC_KEY vazia — nao havera acesso ssh"
fi

ssh-keygen -A
/usr/sbin/sshd && echo "[entrypoint] sshd ouvindo na 22"

# Sem args = pod de manutencao (hidratar volume, inspecionar) sem subir modelo.
if [ "$#" -eq 0 ]; then
  echo "[entrypoint] sem args: modo manutencao, apenas sshd"
  exec sleep infinity
fi

# pipefail para o `tee` nao mascarar a morte do vLLM: um `| tail` ja escondeu o
# exit code de um download nesta linha de trabalho e produziu um "OK" falso.
set -o pipefail
echo "[entrypoint] vllm serve $*"
vllm serve "$@" 2>&1 | tee -a /workspace/vllm.log
rc=${PIPESTATUS[0]}
echo "[entrypoint] vllm saiu com rc=$rc"
exit "$rc"
