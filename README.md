# vllm-glm53-ssh

`vllm/vllm-openai:glm53-flash` + `openssh-server`, para rodar GLM-5.3-Flash em pods
RunPod com acesso por tunel SSH em vez do proxy HTTP publico.

**Motivo:** a RunPod nao permite sobrescrever o entrypoint de uma imagem
([runpod-python#338](https://github.com/runpod/runpod-python/issues/338)), e a imagem
oficial do vLLM nao traz sshd. Sem sshd nao ha `ssh -L`; sem tunel, so restaria expor
o endpoint na URL publica `<pod-id>-8000.proxy.runpod.net`, que nao tem autenticacao
propria.

## Contrato

Identico ao da imagem original: **o `CMD` sao os argumentos do `vllm serve`**, sendo o
primeiro o caminho do modelo.

```bash
runpodctl pod create \
  --image ghcr.io/syx-labs/vllm-glm53-ssh:1 \
  --ports "22/tcp" --ssh \
  --docker-args "/workspace/models/glm53-unc --tensor-parallel-size 4 ..."
```

Sem nenhum argumento, o container sobe **so o sshd** e fica ocioso — util para
hidratar o volume ou inspecionar o estado sem alocar o modelo.

O `entrypoint.sh` le as chaves de `$PUBLIC_KEY` (injetada pela RunPod), sobe o sshd
como daemon e so entao executa o `vllm serve`. O sshd sobrevive a morte do vLLM, de
proposito: da para entrar e ler o traceback sem recriar o pod.
