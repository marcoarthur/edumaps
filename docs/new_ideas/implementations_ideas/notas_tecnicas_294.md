# Nota técnica 294: os concorrentes certos e comparáveis (#636, #637)

Dois PRs: #638 (#636) e #639 (#637, empilhado sobre o #638 e retargetado
para o `main` antes do merge do pai). Achados QM-02 e QM-01 da quinta
avaliação da P3 (`docs/personas/publicos/avaliacoes/2026-11-29-p3-mercado-em-volta.md`),
logo depois da entrega do mercado em volta da escola (#429).

## O problema

- As unidades da mesma mantenedora apareciam como concorrentes (QM-02): na
  Escola Emilio Ribas, a unidade de ensino fundamental com o mesmo CNPJ.
- "Como os concorrentes se comparam?" pedia abrir o perfil de cada um; a
  lista só tinha as matrículas, e o total não fechava quando havia outras
  modalidades (QM-01).

## Decisões (as recomendadas)

- **#636:** o vínculo é o CNPJ da mantenedora declarado ao Censo
  (`nu_cnpj_mantenedora`); as privadas com o mesmo CNPJ saem de
  `concorrentes` e vão para `mesma_mantenedora`, com lista própria, frase e
  marcador vazado escuro no mapa (forma, não só cor). O CNPJ não sai na
  resposta. Unidades da mesma marca com outro CNPJ não são ligadas, e a tela
  diz isso.
- **#637:** os seis índices do EduMaps de cada concorrente e da escola do
  centro (`mv_escolas_scores`, última materialização) e a versão citável;
  a tela mostra quatro (infraestrutura, formação docente, gestão,
  atendimento) numa vista "Índices do EduMaps", com a escola numa linha de
  referência e ▲/▼/= (até 0,1) neutros, sem cor de bom ou ruim; ordenável
  por índice. A coluna "outras modalidades" (o total menos as etapas) faz o
  total da vista de matrículas fechar.

## Resultado

- Emilio Ribas (2 km): 7 concorrentes e 1 unidade da mesma mantenedora à
  parte; infraestrutura 7,9 da escola contra 7,7 do Colégio Pater Noster;
  o SENAI com 224 matrículas em outras modalidades.

## Testes

- `mercado.t` (a unidade irmã fora dos concorrentes, o CNPJ fora da
  resposta, as outras modalidades, a versão e as chaves dos índices); a
  matview dos índices não é alimentada no teste, que confere o formato.
- Vitest da lista, da referência, das marcas e da ordenação.
- A conferência visual do #639 ficou com o developer: a extensão do Chrome
  desconectou no meio da validação.

## Pendente

- LXC: `deploy_backend_dev` e `deploy_frontend_dev` (com o roteiro da #429).
- Fase 2 do mercado em volta (#634): um ponto livre no mapa.
