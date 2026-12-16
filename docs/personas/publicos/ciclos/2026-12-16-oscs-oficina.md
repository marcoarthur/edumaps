# Ciclo 2026-12-16 (ii): a oficina do Projeto de Formação e as associações do entorno

- **Período:** 2026-12-16.
- **Histórias:** #933 (PR #934) e #932 (PR #935).
- **Engenharia:** nota técnica 356.
- **Rodada de personas:** a rodada OS ([`avaliacoes/2026-12-16-oscs-parceiras.md`](../avaliacoes/2026-12-16-oscs-parceiras.md)), sobre a proposta do "Módulo de Parcerias com OSCs", originou o ciclo. Decisões do developer: a fonte é o CNPJ aberto da Receita, e a feature é um aponte do assessor. Embasamento: [`analises/assessor-oficinas-literatura.md`](../../../analises/assessor-oficinas-literatura.md).

## Resumo

A escola que recebeu o PDDE Escola e Comunidade passa a ver, no assessor, como montar e contratar as ações do Projeto de Formação:
- quem assina: a UEx contrata a oficina com três orçamentos, e a parceria com uma associação é da secretaria;
- o que pedir no orçamento e o que conferir antes de contratar;
- o que pode ter custo zero;
- as associações de cultura, esporte e educação a até 3 km, pela distância e sem nota.

A base das associações vem do CNPJ aberto da Receita (268 mil entidades), localizada pelo CNEFE 2022: 92% têm ponto, 45% pelo endereço e 47% pelo centro do CEP. A tela não recomenda ninguém e não promete efeito no IDEB.

## P1 — Gestor escolar (diretora de escola municipal)

**Veredito:** adotaria (mantido; a ressalva da rodada OS atendida). **Impacto alto:**
- a pergunta "recebi o Escola e Comunidade: quem perto da escola pode dar a oficina, e como contrato sem errar na prestação de contas?" se responde no próprio aponte, com a norma e quem assina;
- a lista de quem está perto, com a busca pelo nome ("capoeira"), serve para pedir os três orçamentos.

Fica para depois o PDDE Diversidades: falta conferir como o guia deixa pagar a oficina.

## P2 — Secretaria municipal (secretário de educação)

**Veredito:** adotaria em piloto (mantido). **Impacto baixo:**
- o aponte novo entra no resumo por sinal da rede ("A oficina do Projeto de Formação");
- a tela diz que a parceria com repasse ou o acordo de cooperação são da secretaria (MROSC).

A visão da rede sobre as associações do município não foi feita.

## P3 — Rede privada (mantenedor)

**Veredito:** adotaria em piloto (mantido). **Sem impacto:** a escola privada não recebe o PDDE.

## P4 — Academia (pesquisadora)

**Veredito:** adotaria (mantido). **Impacto baixo:**
- a base das associações é versionada (`associacoes-v1`), tem a cobertura medida e o método publicado em `/fontes`;
- não há acesso pela API.

## P5 — Órgãos de controle e conselhos

**Veredito:** adotaria em piloto (mantido). **Impacto médio:**
- a lista é neutra, pela distância, sem selo nem indicação;
- a tela lembra as vedações (servidor da ativa, sócio servidor, parentesco entre os cotados) que o TCE-SP achou nas cotações do PDDE.

## P6 — Terceiro setor e jornalismo de dados

**Veredito:** adotaria (mantido). **Impacto médio:**
- a associação de cultura, esporte ou educação aparece para a escola perto dela como possível parceira, sem cadastro;
- só o dado institucional é mostrado (OS-06).

A pauta "quantas associações há perto das escolas" ainda não tem tela pública.
