# Nota técnica 356: a oficina do Projeto de Formação e as associações do entorno (#933, #932)

Ciclo de 2026-12-16, depois da nota 355. O developer trouxe a proposta de um "Módulo de Parcerias com OSCs", com o Mapa das OSCs do Ipea e um caso de capoeira em Goiânia. A rodada OS ([`avaliacoes/2026-12-16-oscs-parceiras.md`](../../personas/publicos/avaliacoes/2026-12-16-oscs-parceiras.md)) a avaliou, com foco no P1, e reformulou a pergunta: **recebi o PDDE Escola e Comunidade e o Projeto de Formação pede oficinas: quem perto da escola pode dar, e como contrato sem errar na prestação de contas?**

**Decisões do developer:**
- **A fonte é o CNPJ aberto da Receita Federal** (OS-01): a licença do Mapa das OSCs proíbe o uso comercial.
- **A feature é um aponte do assessor** ligado ao PDDE, não um módulo à parte (OS-02: quem contrata é a UEx; a parceria pelo MROSC é do Município).
- **Literatura antes da issue** (OS-08), conforme a decisão de 10/12: [`analises/assessor-oficinas-literatura.md`](../../analises/assessor-oficinas-literatura.md).

| PR | Issue | O quê |
|---|---|---|
| #934 | #933 | `assessor-v9`: o aponte da oficina do Projeto de Formação |
| #935 | #932 | A base das associações (`associacoes-v1`) e `assessor-v10`: a lista no aponte |

## O que a literatura mudou no desenho

1. **O aponte parte da ação do projeto da escola, não da oferta do entorno.** No Mais Educação, a escola escolhia a atividade pelo que havia por perto (Almeida et al., 2015). Cavaliere (2007) alerta contra a pulverização.
2. **A lista mostra candidatos a orçamento, nunca uma recomendação.** A Res. CD/FNDE 15/2021 pede os 3 melhores orçamentos (Art. 23) e proíbe o favorecimento (Art. 20). O TCE-SP achou nas cotações do PDDE orçamentos sem objeto, parentesco e sócio servidor: por isso o cartão traz o modelo de orçamento e as vedações.
3. **O aponte não promete nada sobre o IDEB.** O Mais Educação teve efeito nulo ou negativo (Oliveira e Terra, 2016). O objetivo do Proec é a participação da família.
4. **A capoeira se apoia no Estatuto da Igualdade Racial**, art. 22, § 2º (o mestre reconhecido, sem exigir o CREF), e a lista traz vários grupos, nunca um representante (o caso do Piauí).

## O que foi construído

- **`assessor-v9` (#933): o sinal `oficina_proec`.**
  - Dispara quando a escola recebeu o Escola e Comunidade no exercício corrente ou no passado, pelo ano do pagamento.
  - Diz o valor e o valor por ação. Dois ciclos pagos no mesmo ano são dois projetos: o "por ação" é o do ciclo mais recente, e a frase diz os ciclos. Na escola 11000368, foram R$ 5.000 em 2025, nos ciclos 2024 e 2025.
  - O cartão `AponteOficina` mostra:
    - o caminho e quem assina: a UEx, com os 3 orçamentos; o conselheiro valida; a parceria é da secretaria;
    - o modelo de orçamento e as vedações;
    - o custo zero, com os equipamentos do OSM já levantados para a escola;
    - a nota da capoeira.
  - Uma change estende o CHECK de `clean.assessor_apontes`. No painel, o aponte fica entre os convites.
- **A base das associações (#932): o job `ReceitaAssociacoes`.**
  - **Quem entra:** natureza 399-9 ou 306-9, situação ativa e CNAE principal ou secundária numa das áreas curadas (`share/associacoes.yml`: cultura e arte, esporte, educação). Saem as caixas escolares e as UEx.
  - **A leitura:** os 20 ZIPs da Receita em fluxo, com o filtro barato por linha antes do parse. As Empresas levam cerca de 6 s por arquivo; o maior, 34 s.
  - **O município:** o código da Receita é o TOM/SIAFI, ligado ao IBGE pelo de-para SIAFI das próprias UEx do PDDE e, sem ele, pelo nome na UF.
  - **A localização:** o CNEFE 2022 é lido uma UF por vez, guardando só os CEPs pedidos. Vale o ponto do endereço (CEP e número, com o melhor `NV_GEO_COORD`) ou o centro do CEP; o IBGE não publica o centro do CEP, então ele é calculado do CNEFE.
  - **Os brutos (~11 GB)** ficam onde foram baixados, e o manifesto registra o caminho e o SHA-256, sem copiar.
  - **Só o institucional** (OS-06), sem GRANT ao `edumaps_leitor`. O cartão novo em `/fontes` é `receita_associacoes`.
- **`assessor-v10` (#932): a lista no aponte.**
  - A frase traz o total a até 3 km.
  - O cartão mostra as 10 mais perto, com a área, o ano de início e a marca "aproximada pelo CEP".
  - A busca pelo nome percorre as 30 mais perto.
  - Sem ninguém perto, o cartão diz isso e não completa a lista com quem está longe.

## Medido (base local, edição 2026-12 da Receita)

| | Valor |
|---|---|
| Associações e fundações privadas na Receita (todas as situações) | 1.455.485 |
| Na base (ativas, com área, sem as UEx) | 268.068 |
| UEx tiradas | 60.826 |
| Ponto pelo endereço / pelo centro do CEP / sem ponto | 121.532 (45%) / 124.965 (47%) / 21.571 (8%) |
| Por área | cultura e arte 211.215; esporte 62.365; educação 42.803 |
| Com "capoeira" na razão social | 1.330 |
| Municípios da Receita: pelo SIAFI / pelo nome / sem código | 5.475 / 42 / 2 |
| Escolas com o Escola e Comunidade 2025 (ciclo 2025) | 28.771 |
| Escola de Goiânia 52091627 | R$ 3.500 em 2025; 46 associações a até 3 km |

## Armadilhas

- **Um Censo em ano futuro num teste vira o `max(nu_ano_censo)` global** do `Rank::School` e quebra o `ranking_recorte.t` com `-j4`. O teste novo usa 2005. O `assessor_inclusao.t` (2093/2094) tem o mesmo risco e não foi corrigido.
- **O app do runner de ingestão não tem `home`.** A lista curada é achada pelo arquivo do módulo (`curfile`). Quem pegou o bug foi o dry-run no contêiner; os testes, que usam o app Mojolicious, não pegavam.
- **O `Text::CSV` com `allow_loose_escapes` quebra o `parse`** de uma linha com campo vazio entre aspas (`""`).
- **O `encode_json` entrega bytes UTF-8 ao DBD::Pg** e codifica duas vezes um texto lido em latin1. A saída é o `to_json`.
- **O `docker compose run --rm` continua rodando quando o cliente morre** (o crash do Claude Code no meio da carga). O log passa a vir só do `docker logs`, e o contêiner se remove sozinho ao terminar: quem acompanha precisa de `docker wait` e, para guardar o log, de capturá-lo antes do fim.

## Limitações

- **A área vem da CNAE declarada** (OS-03). Entidades de outros fins, como as religiosas com a 9493-6/00, aparecem na lista, e o cartão avisa.
- **Perto da escola, a distância costuma ser pelo centro do CEP:** na escola de Goiânia, as 10 mais perto.
- **O PDDE Diversidades fica de fora:** falta conferir se o guia da SECADI deixa pagar a oficina.
- **Os nomes do OSM no banco local têm mojibake** ("PraÃ§a"), um problema anterior a este ciclo, que aparece nos equipamentos do aponte.
- **Não há visão da rede** sobre as associações do município, **nem tela pública**.

## Pendências

- **LXC (depois de 18/12):**
  - `deploy_db_dev` com `assessor_oficina_proec` e `associacoes_entorno`;
  - o backend e o frontend;
  - a carga `ReceitaAssociacoes`, com os ZIPs no contêiner.
- **O developer acrescenta ao Zotero** os itens lidos da literatura (o Zotero é somente leitura para o agente).
