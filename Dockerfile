# vLLM GLM-5.3-Flash + sshd.
#
# Por que esta imagem existe: a RunPod nao permite trocar o entrypoint de uma
# imagem (runpod/runpod-python#338, aberto), e a vllm/vllm-openai:glm53-flash nao
# traz sshd. Sem sshd nao ha `ssh -L`, e sem tunel a unica saida seria expor o
# endpoint no proxy publico da RunPod. Esta imagem adiciona so o sshd e preserva
# o contrato de argumentos da imagem original (CMD = args do `vllm serve`).
FROM vllm/vllm-openai:glm53-flash

RUN apt-get update \
 && apt-get install -y --no-install-recommends openssh-server \
 && rm -rf /var/lib/apt/lists/* \
 && mkdir -p /var/run/sshd

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 22 8000
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
