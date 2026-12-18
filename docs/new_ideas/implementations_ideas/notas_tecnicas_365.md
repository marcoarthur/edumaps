# Nota técnica 365: a gestão da escola no Censo, ao lado da rede (#992)

Ciclo de 2026-12-18, depois da nota 364. Primeira entrega da rodada PD ([`avaliacoes/2026-12-18-pdi-trilha-onboarding.md`](../../personas/publicos/avaliacoes/2026-12-18-pdi-trilha-onboarding.md)): PD-02 e PD-05. O PR foi mergeado com o OK do developer.

| PR | Issue | O quê |
|---|---|---|
| #995 | #992 | O cartão "A gestão da escola no Censo" no Painel do Gestor e o agregado na visão da rede |

## O que foi construído

- **O modelo `EduMaps::Model::GestaoCenso`**, sobre `clean.censo_gestor`, mede três itens e as vias de acesso.
  - Os itens:
    - a formação continuada em gestão de 80 h ou mais;
    - nenhum curso de 80 h;
    - a pós-graduação, contada como o total menos os "sem pós".
  - As vias de acesso, só na escola pública:
    - indicação;
    - processo seletivo;
    - seleção e eleição;
    - eleição;
    - concurso;
    - outra.
  - A escola aparece em contagem ("1 de 2"). A mesma dependência aparece em proporção, no município e na UF.
- **A rota da escola** (`/api/gestor/:inep/gestao-censo`) segue as mesmas verificações das outras rotas do painel. Só abre para o gestor da própria escola, e só com a conta confirmada pela rede (#897).
- **A rota da rede** (`/api/rede/gestao-censo`) devolve o agregado de cada vínculo ativo da conta, com a UF ao lado. Nunca devolve uma escola.
- **A tela**: o cartão `GestaoCensoCard` vem depois do IDEB esperado. Na página Rede, a seção `RedeGestaoCenso`.

## Decisões de design

- **A secretaria não vê a escola.** Em 95,1% das escolas municipais há um gestor só, e o dado da escola seria o de uma pessoa, com a via de acesso e a formação dela. A rede vê só a proporção. Com menos de 5 gestores no recorte, o número some, inclusive no cartão da escola.
- **Sem nota.** Não há faixa, nem cor de alerta, nem "abaixo da rede". A via de acesso vem com "nenhuma é melhor que outra nesta leitura".
  - O `indices-v6` continua dando peso à via, por decisão do developer. O cartão não repete esse julgamento.
- **O aviso de PD-05**: o dado é de maio (a data de referência do Censo), pode ser de quem dirigia a escola antes e, com mais de um gestor, é da equipe.
- **Cada recorte usa o próprio ano.** O ano é o mais recente da escola, ou o da rede, e não o `max` global. Assim os dados de teste num ano passado não puxam a leitura, e uma escola sem 2025 não some.
- **Sem promessa sobre os cursos.** O cartão diz só o que o Censo pergunta. Dizer que o curso do MEC "conta" fica para a trilha (#993), com a fonte.

## Números

- **Medido no LXC** (Censo 2025):
  - formação em gestão de 80 h ou mais: 27,0% dos gestores municipais;
  - nenhum curso: 34,1%.
- **Desempenho no LXC:** a pior agregação, a rede municipal na UF de SP, leva 193 ms a frio e 113 ms com o cache quente. Não precisou de MV.
- **Backend:** 306 arquivos e 3.056 testes. O teste novo é `t/04-api/gestor/gestao_censo.t`. Ele cobre:
  - o acesso;
  - a escola, a rede e a UF;
  - a escola sem registro;
  - a rede suprimida;
  - a escola privada;
  - que a rede só recebe o agregado.
- **Vitest:** 232 arquivos e 1.972 testes.
- **Vídeo `gestao-censo`:** 48 s, 7 falas, sem sobreposição.
- **LXC:** backend e frontend implantados, sem migração.

## Pendências

- **Uma corrida antiga entre testes.** O `ideb_decomposto.t` confere a tabela inteira de IDEB enquanto o `ideb_inse.t`, em paralelo, grava IDEB sem rendimento. O CI do PR falhou uma vez por isso e passou ao rodar de novo. A correção vai num PR à parte.
- **#993 (a trilha curta) e #994 (a literatura)** seguem abertas.
