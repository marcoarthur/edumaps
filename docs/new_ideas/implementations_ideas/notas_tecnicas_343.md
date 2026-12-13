# Nota técnica 343: o IDEB das escolas e o esperado pelo contexto (#697)

Ciclo de 2026-12-12/13, depois da nota 342. A #697 é a fase 2 do épico #689 (RF-006), e a PR #884 a entregou. O developer decidiu a D5: primeiro só com login de rede.

## O que foi construído

- **O modelo `ideb-esperado-v1`:** MQO do IDEB observado pelo INSE da escola e pela localização rural.
  - O ajuste é por UF, etapa e tipo de rede, na última edição com IDEB.
  - Solução por Gauss-Jordan com pivô parcial, em Perl. Com só duas variáveis, não há serviço R.
- **A faixa:** acima, dentro ou abaixo do esperado, com ±1 erro padrão do modelo (RMSE).
- **A página `/rede/ideb-esperado`:** só para a conta de rede, com o link no painel da rede.

## Decisões

- **Só o INSE e a localização.** Medido na base: o território (renda, analfabetismo, esgoto do setor) não acrescenta ao INSE, porque anda junto com ele, como a CX-02 (#707) já mostrara. E tira escolas da amostra, porque o esgoto é suprimido em muitos setores.

  | SP, anos iniciais, municipal | Escolas no ajuste | R² |
  |---|---|---|
  | com o território | 2.473 | 0,34 |
  | INSE e rural | 4.528 | 0,35 |
- **Nunca uma ordem.** A lista é alfabética. A faixa usa o erro do próprio modelo, e o aviso diz que a diferença não é efeito da escola.
- **O R² baixo é dito.** Abaixo de 0,15, a tela avisa que a faixa diz pouco (BA, anos finais: R² 0,09).
- **Variável sem variação sai do ajuste.** Uma UF ou etapa sem escola rural deixaria a matriz singular. O caso apareceu no teste.
- **Cache com o mínimo de escolas na chave**, e um teste com uma UF fictícia própria (ZX), para não colidir com as linhas de outros testes em -j4.

## Validação

- **Taubaté, anos iniciais:** 26 escolas dentro do esperado, 1 acima e 19 abaixo (SP: R² 0,35, erro 0,5).
- **Feira de Santana, anos finais:** 13 escolas dentro e 8 abaixo, com o aviso de R² baixo.
- **Testes:** Perl com 275 arquivos e 2.564 testes; vitest com 219 arquivos e 1.883 testes. CI verde. A rota sem login devolve 401 na stack local.

## Pendências

- **A rodada da P1 e da P2 sobre a página**, antes de rever a publicação (D5).
- **O LXC (a partir de 18/12):** as imagens.
- **O épico #689:** sobra a #698 (os indicadores do INEP), que exige download.
