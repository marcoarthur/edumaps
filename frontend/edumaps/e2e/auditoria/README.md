# Auditoria de telas (#1015)

A verificação que segura a **página-depósito**: cada funcionalidade nova
ganhando uma seção no fim (ou no meio) de uma página que já existia, até a
página virar o índice do produto e não a resposta à pergunta do público. O
diagnóstico de origem, com os números de antes, está em
[`docs/design/2026-12-18-revisao-ux-por-publico.md`](../../../../docs/design/2026-12-18-revisao-ux-por-publico.md).

## O que mede

Cada página, em **desktop** (1366×768) e **celular** (390×844):

- a **altura em telas** (a altura da página dividida pela da janela);
- os títulos (h1 a h3), os links e os campos;
- se a página **transborda** na largura (rolagem horizontal da página);
- se ainda dizia "Carregando" ao medir.

O teste **falha** quando a página passa do **teto** de telas dela, transborda,
abre com erro da API ("Erro 504", "Não foi possível carregar…") ou não
termina de carregar. Página com `pendente` no `paginas.json` tem um problema
conhecido fora do layout (o motivo vai no campo): é medida e registrada, sem
reprovar, até o problema sair. O PNG de cada página fica em
`e2e-demo-output/auditoria-versionada/png/` para olhar.

## Como rodar

```bash
frontend/edumaps/e2e/auditoria/run.sh            # páginas públicas, com os dados do LXC
frontend/edumaps/e2e/auditoria/run.sh --conta    # painéis do gestor e da rede, banco de fixtures
AUD_SO=home,fontes frontend/edumaps/e2e/auditoria/run.sh   # só algumas páginas
```

- **Públicas** (`paginas.json`): o build local (`vite preview`) com o `/api`
  no LXC (`AUD_BACKEND`, padrão `http://ubatexu.lan:8080`). A base local não
  representa o produto em volume (AGENTS.md): uma tabela com 20 redes no
  Docker tem 140 no LXC, e a altura muda.
- **De conta** (`paginas-conta.json`): sobe o backend contra o banco de
  fixtures do CI, cria o seed `mural-rede` (dados fictícios: uma rede, uma
  escola), mede e apaga o seed, como o `e2e/demo/run.sh`. Nunca usa conta
  real. `EDUMAPS_PERL` aponta o Perl do backend, se não for o do `PATH`.
- Roda no contêiner oficial do Playwright (`AUD_IMAGEM`), com a rede do host.
  No `ubaxala`, por `sg docker -c '…'`.

## O teto

`teto` é o máximo de telas de cada página (desktop e celular), posto na
#1015 a partir da medição depois da revisão (#1008 a #1014), com folga de
cerca de 25%. Página sem `teto` só é conferida quanto ao transbordo e ao
carregamento.

**Passou do teto?** A pergunta não é "subir o teto", é "o que esta página
responde, e o que nela responde outra pergunta". Os caminhos da revisão:

- a frase-resposta no alto (`Resposta`), montada com o que a página já lê;
- as seções que não respondem a pergunta principal, recolhidas (`Secao
  recolhivel`) com o resumo numa linha;
- o formulário de editar numa página própria (ver e editar não moram juntos);
- lista longa com as primeiras N e "mostrar todas", ou com busca.

Subir um teto é decisão explícita, no PR, com o motivo.

## Arquivos

| Arquivo | O que é |
|---|---|
| `medir.spec.js` | a medição e as asserções |
| `playwright.config.js` | o build local e o proxy do `/api` |
| `paginas.json` | as páginas públicas, com o teto |
| `paginas-conta.json` | os painéis com conta (gestor e rede), com o teto |
| `run.sh` | a execução, com o resumo no fim |
